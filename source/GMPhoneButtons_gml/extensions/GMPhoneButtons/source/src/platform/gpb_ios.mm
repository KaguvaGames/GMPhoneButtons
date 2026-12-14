// iPhone and iPad: headphones (gpb_apple_media.mm), AVCaptureEventInteraction for the volume buttons and Camera Control, and
// Apple Pencil. Only Apple's public ways: nothing here reads the volume to guess a press, which the App Store refuses.
#include "gpb_apple.h"
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKit.h>
#import <UIKit/UIKit.h>
#import <UIKit/UIGestureRecognizerSubclass.h>
#include <atomic>
#include <cmath>

using gpb::Engine;

namespace {
std::atomic<int> g_cameras{0}; // camera sessions of this app that run, whoever opened them
NSHashTable* g_sessions;
UIView* game_view() {
    UIWindow* best = nil;
    for (UIScene* s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:UIWindowScene.class])
            for (UIWindow* w in ((UIWindowScene*)s).windows)
                if (w.rootViewController && (!best || w.isKeyWindow)) best = w;
    if (!best)
        for (UIWindow* w in UIApplication.sharedApplication.windows)
            if (w.rootViewController && (!best || w.isKeyWindow)) best = w;
    return best.rootViewController.view;
}
void on_main(dispatch_block_t b) {
    if (NSThread.isMainThread) b();
    else dispatch_sync(dispatch_get_main_queue(), b);
}
bool is_pad() { return UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad; }
double degrees(double r) { return r * 180 / M_PI; }
double turn(double d) { d = std::fmod(d, 360); return d < 0 ? d + 360 : d; }
void pen(UIView* v, CGPoint at, bool touching, double distance, double pressure, double altitude, double azimuth, double roll) {
    const double s = v.window.screen.scale > 0 ? v.window.screen.scale : 1;
    gpb::PenState p;
    p.present = true;
    p.touching = touching;
    p.x = at.x * s;
    p.y = at.y * s;
    p.distance = distance;
    p.pressure = pressure;
    p.tilt = 90 - degrees(altitude);
    p.direction = turn(-degrees(azimuth)); // Apple counts clockwise
    p.roll = degrees(roll);
    Engine::get().feed_pen(p);
}
} // namespace

// Watches the pencil's touches and never takes one away from the game
@interface GPBPencilTouches : UIGestureRecognizer
@end
@implementation GPBPencilTouches
- (void)tell:(UITouch*)t {
    UIView* v = self.view;
    double roll = 0;
    if (@available(iOS 17.5, *)) roll = t.rollAngle;
    pen(v, [t locationInView:v], true, 0, t.maximumPossibleForce > 0 ? t.force / t.maximumPossibleForce : 1, t.altitudeAngle, [t azimuthAngleInView:v], roll);
}
- (void)touchesBegan:(NSSet<UITouch*>*)ts withEvent:(UIEvent*)e { [self tell:ts.anyObject]; }
- (void)touchesMoved:(NSSet<UITouch*>*)ts withEvent:(UIEvent*)e { [self tell:ts.anyObject]; }
- (void)touchesEnded:(NSSet<UITouch*>*)ts withEvent:(UIEvent*)e { Engine::get().feed_pen({}); self.state = UIGestureRecognizerStateFailed; }
- (void)touchesCancelled:(NSSet<UITouch*>*)ts withEvent:(UIEvent*)e { Engine::get().feed_pen({}); self.state = UIGestureRecognizerStateFailed; }
@end

@interface GPBWatcher : NSObject <UIPencilInteractionDelegate, UIGestureRecognizerDelegate>
@end
@implementation GPBWatcher
+ (void)load { // before the game: a camera may be started before this extension is used
    g_sessions = [NSHashTable weakObjectsHashTable];
    NSNotificationCenter* n = NSNotificationCenter.defaultCenter;
    void (^look)(NSNotification*) = ^(NSNotification* what) {
        int run = 0;
        @synchronized(g_sessions) {
            [g_sessions addObject:what.object];
            for (AVCaptureSession* s in g_sessions) run += s.isRunning;
        }
        g_cameras = run;
        dispatch_async(dispatch_get_main_queue(), ^{ [NSNotificationCenter.defaultCenter postNotificationName:@"GPBCameras" object:nil]; });
    };
    [n addObserverForName:AVCaptureSessionDidStartRunningNotification object:nil queue:nil usingBlock:look];
    [n addObserverForName:AVCaptureSessionDidStopRunningNotification object:nil queue:nil usingBlock:look];
}
- (void)pencilInteractionDidTap:(UIPencilInteraction*)i { Engine::get().feed(gpb::PenDoubleTap, gpb::Click, ""); }
- (void)pencilInteraction:(UIPencilInteraction*)i didReceiveTap:(UIPencilInteractionTap*)tap API_AVAILABLE(ios(17.5)) { Engine::get().feed(gpb::PenDoubleTap, gpb::Click, ""); }
- (void)pencilInteraction:(UIPencilInteraction*)i didReceiveSqueeze:(UIPencilInteractionSqueeze*)s API_AVAILABLE(ios(17.5)) {
    switch (s.phase) {
        case UIPencilInteractionPhaseBegan: Engine::get().feed(gpb::PenSqueeze, gpb::Down, ""); break;
        case UIPencilInteractionPhaseEnded: Engine::get().feed(gpb::PenSqueeze, gpb::Up, ""); break;
        case UIPencilInteractionPhaseCancelled: Engine::get().feed(gpb::PenSqueeze, gpb::Cancelled, ""); break;
        default: break;
    }
}
- (void)hover:(UIHoverGestureRecognizer*)h {
    if (h.state != UIGestureRecognizerStateBegan && h.state != UIGestureRecognizerStateChanged) { Engine::get().feed_pen({}); return; }
    double z = 0, altitude = M_PI / 2, azimuth = 0, roll = 0;
    if (@available(iOS 16.1, *)) z = h.zOffset;
    if (@available(iOS 16.4, *)) { altitude = h.altitudeAngle; azimuth = [h azimuthAngleInView:h.view]; }
    if (@available(iOS 17.5, *)) roll = h.rollAngle;
    pen(h.view, [h locationInView:h.view], false, z, 0, altitude, azimuth, roll);
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer*)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer*)b { return YES; }
@end

namespace gpb {
namespace {

struct PhoneDevice : Device {
    GPBWatcher* watcher = [GPBWatcher new];
    id capture = nil, cameras = nil; // AVCaptureEventInteraction
    UIPencilInteraction* pencil = nil;
    UIHoverGestureRecognizer* hover = nil;
    GPBPencilTouches* touches = nil;

    PhoneDevice() {
        NSNotificationCenter* n = NSNotificationCenter.defaultCenter;
        [n addObserverForName:UIApplicationDidEnterBackgroundNotification object:nil queue:nil usingBlock:^(NSNotification*) {
            Engine::get().left();
            apple_media_pause(true);
        }];
        [n addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:nil usingBlock:^(NSNotification*) { apple_media_pause(false); }];
    }
    static bool has_capture() {
#if TARGET_OS_SIMULATOR
        return false;
#else
        if (@available(iOS 17.2, *)) return true;
        return false;
#endif
    }
    std::string backend(Group g) override {
        if (g == Media) return "MPRemoteCommandCenter";
        if (g == Capture) return has_capture() ? "AVCaptureEventInteraction" : "none";
        return is_pad() ? "UIPencilInteraction" : "none";
    }
    bool headphones() override {
        for (AVAudioSessionPortDescription* p in AVAudioSession.sharedInstance.currentRoute.outputs)
            for (AVAudioSessionPort t in @[ AVAudioSessionPortHeadphones, AVAudioSessionPortBluetoothA2DP, AVAudioSessionPortBluetoothHFP, AVAudioSessionPortBluetoothLE ])
                if ([p.portType isEqualToString:t]) return true;
        return false;
    }
    Availability available(int b) override {
        switch (group_of(b)) {
            case Media: return headphones() ? (b == PlayPause || b == Next || b == Previous ? Yes : Maybe) : NotNow;
            case Capture: return !has_capture() ? Never : g_cameras > 0 ? Yes : NotNow;
            default: break;
        }
        if (!is_pad()) return Never;
        if (b == PenDoubleTap) return Maybe;
        if (b == PenSqueeze) { if (@available(iOS 17.5, *)) return Maybe; }
        if (b == PenHover) { if (@available(iOS 16.1, *)) return Maybe; }
        return Never;
    }
    bool ready(Group g) override { return g == Media ? apple_media_ready() : g == Capture ? g_cameras > 0 : true; }
    void media_info(const std::string& t, const std::string& a) override { apple_media_info(t, a); }
    int pen_action(int b) override {
        if (!is_pad()) return 0;
        UIPencilPreferredAction a = UIPencilInteraction.preferredTapAction;
        if (b == PenSqueeze) {
            if (@available(iOS 17.5, *)) a = UIPencilInteraction.preferredSqueezeAction;
            else return 0;
        }
        return a >= 0 && a <= 6 ? (int)a + 1 : 0; // PhoneButtonsPenAction follows Apple's order
    }
    Result start(Group g) override {
        if (g == Media) return apple_media_start();
        if (g == Capture && !has_capture()) return {NotSupported, "the volume buttons need iOS 17.2 and a real device"};
        if (g == Pen && !is_pad()) return {NotSupported, "only an iPad has a pen"};
        __block Result r;
        on_main(^{
            UIView* v = game_view();
            if (!v) { r = {Failed, "the game has no view yet"}; return; }
            if (g == Capture) start_capture(v);
            else start_pen(v);
        });
        return r;
    }
    void start_capture(UIView* v) {
        if (@available(iOS 17.2, *)) {
            void (^tell)(int, AVCaptureEvent*) = ^(int b, AVCaptureEvent* e) {
                Engine::get().feed(b, e.phase == AVCaptureEventPhaseBegan ? Down : e.phase == AVCaptureEventPhaseEnded ? Up : Cancelled, "");
            };
            AVCaptureEventInteraction* i = [[AVCaptureEventInteraction alloc] initWithPrimaryEventHandler:^(AVCaptureEvent* e) { tell(CaptureFirst, e); }
                                                                                  secondaryEventHandler:^(AVCaptureEvent* e) { tell(CaptureSecond, e); }];
            i.enabled = g_cameras > 0; // without a camera the buttons change the volume as always
            [v addInteraction:i];
            capture = i;
            cameras = [NSNotificationCenter.defaultCenter addObserverForName:@"GPBCameras" object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification*) {
                i.enabled = g_cameras > 0;
            }];
        }
    }
    void start_pen(UIView* v) {
        pencil = [UIPencilInteraction new];
        pencil.delegate = watcher;
        [v addInteraction:pencil];
        hover = [[UIHoverGestureRecognizer alloc] initWithTarget:watcher action:@selector(hover:)];
        touches = [[GPBPencilTouches alloc] initWithTarget:nil action:nil];
        for (UIGestureRecognizer* r in @[ hover, touches ]) {
            r.allowedTouchTypes = @[ @(UITouchTypePencil) ];
            r.cancelsTouchesInView = NO;
            r.delaysTouchesBegan = NO;
            r.delaysTouchesEnded = NO;
            r.delegate = watcher;
            [v addGestureRecognizer:r];
        }
    }
    void stop(Group g) override {
        if (g == Media) { apple_media_stop(); return; }
        on_main(^{
            if (g == Capture && capture) {
                [NSNotificationCenter.defaultCenter removeObserver:cameras];
                cameras = nil;
                if (@available(iOS 17.2, *)) {
                    AVCaptureEventInteraction* i = capture;
                    [i.view removeInteraction:i];
                }
                capture = nil;
            }
            if (g == Pen && pencil) {
                [pencil.view removeInteraction:pencil];
                [hover.view removeGestureRecognizer:hover];
                [touches.view removeGestureRecognizer:touches];
                pencil = nil;
                hover = nil;
                touches = nil;
            }
        });
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<PhoneDevice>(); } // once: the engine keeps it
} // namespace gpb
