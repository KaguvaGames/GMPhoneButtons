// iOS and macOS: MPRemoteCommandCenter. The system sends the presses to the app that plays sound, so on iOS a silent sound runs
// while the group is on, and other apps' music stops.
#include "gpb_apple.h"
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>
#import <TargetConditionals.h>
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#endif

namespace gpb {
namespace {

NSMutableArray* g_targets; // pairs of command and target
NSString* g_title = @"";
NSString* g_artist = @"";
bool g_on = false;
#if TARGET_OS_IPHONE
AVAudioPlayer* g_silence;
AVAudioSessionCategory g_category;
AVAudioSessionCategoryOptions g_options;
id g_interruption;

NSData* silence() {
    const uint32_t rate = 8000, bytes = rate * 2;
    struct { char riff[4]; uint32_t size; char wave[8]; uint32_t fmt; uint16_t pcm, channels; uint32_t rate, per_second; uint16_t block, bits; char data[4]; uint32_t length; } h =
        {{'R', 'I', 'F', 'F'}, 36 + bytes, {'W', 'A', 'V', 'E', 'f', 'm', 't', ' '}, 16, 1, 1, rate, rate * 2, 2, 16, {'d', 'a', 't', 'a'}, bytes};
    NSMutableData* d = [NSMutableData dataWithBytes:&h length:44];
    [d increaseLengthBy:bytes];
    // not exact zeros: +-1 of 32767 (-90 dB, nobody hears it), so iOS sees a sound that really plays
    int16_t* pcm = (int16_t*)((uint8_t*)d.mutableBytes + 44);
    for (uint32_t i = 0; i < rate; i++) pcm[i] = (i & 1) ? 1 : -1;
    return d;
}
#endif

void on_main(dispatch_block_t b) {
    if (NSThread.isMainThread) b();
    else dispatch_sync(dispatch_get_main_queue(), b);
}
NSString* app_name() {
    NSString* n = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleDisplayName"];
    if (!n) n = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleName"];
    return n ? n : @"Game";
}
void show() {
    NSString* t = g_title.length ? g_title : app_name();
    MPNowPlayingInfoCenter* c = MPNowPlayingInfoCenter.defaultCenter;
    c.nowPlayingInfo = @{MPMediaItemPropertyTitle: t, MPMediaItemPropertyArtist: g_artist, MPNowPlayingInfoPropertyPlaybackRate: @1.0,
        // an item with a length: Control Center then shows play/pause (for a live stream it shows stop)
        MPMediaItemPropertyPlaybackDuration: @3600.0, MPNowPlayingInfoPropertyElapsedPlaybackTime: @0.0, MPNowPlayingInfoPropertyIsLiveStream: @NO};
    if (@available(macOS 10.12.2, iOS 13.0, *)) c.playbackState = MPNowPlayingPlaybackStatePlaying;
}
#if TARGET_OS_IPHONE
// The game's runner sets Playback + MixWithOthers at launch, and may set it again: then iOS gives Now Playing (Control Center,
// headphones) to no one. While the group is on, the session is put back to Playback without mixing.
bool own_session(const char* why) {
    AVAudioSession* s = AVAudioSession.sharedInstance;
    const bool right = [s.category isEqualToString:AVAudioSessionCategoryPlayback] && (s.categoryOptions & AVAudioSessionCategoryOptionMixWithOthers) == 0;
    if (!right) {
        NSLog(@"GMPhoneButtons: sound session was %@ options %lu (%s): set to Playback, no mixing", s.category, (unsigned long)s.categoryOptions, why);
        [s setCategory:AVAudioSessionCategoryPlayback withOptions:0 error:nil];
    }
    [s setActive:YES error:nil];
    return right;
}
void report(int left) {
    if (!g_on || left <= 0) return;
    AVAudioSession* s = AVAudioSession.sharedInstance;
    own_session("check");
    NSLog(@"GMPhoneButtons: media check: %@ options %lu, silence playing %d at %.1f s, other audio %d, now playing \"%@\"",
          s.category, (unsigned long)s.categoryOptions, g_silence.playing ? 1 : 0, g_silence.currentTime, s.isOtherAudioPlaying ? 1 : 0,
          MPNowPlayingInfoCenter.defaultCenter.nowPlayingInfo[MPMediaItemPropertyTitle]);
    if (!g_silence.playing) [g_silence play];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ report(left - 1); });
}
#endif
void listen(MPRemoteCommand* c, int button) {
    c.enabled = YES;
    id target = [c addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent* e) {
        int phase = Click;
        if ([e isKindOfClass:MPSeekCommandEvent.class]) phase = ((MPSeekCommandEvent*)e).type == MPSeekCommandEventTypeBeginSeeking ? Down : Up;
        Engine::get().feed(button, phase, "");
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    [g_targets addObject:@[ c, target ]];
}

} // namespace

Result apple_media_start() {
    __block Result r;
    on_main(^{
        if (g_on) return;
#if TARGET_OS_IPHONE
        AVAudioSession* s = AVAudioSession.sharedInstance;
        g_category = s.category;
        g_options = s.categoryOptions;
        NSError* e = nil;
        if (![s setCategory:AVAudioSessionCategoryPlayback withOptions:0 error:&e] || ![s setActive:YES error:&e]) {
            [s setCategory:g_category withOptions:g_options error:nil];
            r = {Failed, e.localizedDescription ? std::string(e.localizedDescription.UTF8String) : "iOS refused the sound"};
            return;
        }
        g_silence = [[AVAudioPlayer alloc] initWithData:silence() error:&e];
        g_silence.numberOfLoops = -1;
        [g_silence play];
        g_interruption = [NSNotificationCenter.defaultCenter addObserverForName:AVAudioSessionInterruptionNotification object:nil queue:NSOperationQueue.mainQueue
                                                                     usingBlock:^(NSNotification* n) { // a phone call ended
            if ([n.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] == AVAudioSessionInterruptionTypeEnded) apple_media_pause(false);
        }];
#endif
        g_on = true;
        g_targets = [NSMutableArray new];
        MPRemoteCommandCenter* c = MPRemoteCommandCenter.sharedCommandCenter;
        listen(c.togglePlayPauseCommand, PlayPause);
        listen(c.playCommand, Play);
        listen(c.pauseCommand, Pause);
        listen(c.stopCommand, Stop);
        listen(c.nextTrackCommand, Next);
        listen(c.previousTrackCommand, Previous);
        listen(c.seekForwardCommand, SeekForward);
        listen(c.seekBackwardCommand, SeekBackward);
        show();
#if TARGET_OS_IPHONE
        [UIApplication.sharedApplication beginReceivingRemoteControlEvents];
        report(8); // the state for the next 16 s, and the session put back if something changed it
#endif
    });
    return r;
}
void apple_media_stop() {
    on_main(^{
        if (!g_on) return;
        g_on = false;
        for (NSArray* p in g_targets) {
            [(MPRemoteCommand*)p[0] removeTarget:p[1]];
            ((MPRemoteCommand*)p[0]).enabled = NO;
        }
        g_targets = nil;
        MPNowPlayingInfoCenter* c = MPNowPlayingInfoCenter.defaultCenter;
        if (@available(macOS 10.12.2, iOS 13.0, *)) c.playbackState = MPNowPlayingPlaybackStateStopped;
        c.nowPlayingInfo = nil;
#if TARGET_OS_IPHONE
        if (g_interruption) [NSNotificationCenter.defaultCenter removeObserver:g_interruption];
        g_interruption = nil;
        [g_silence stop];
        g_silence = nil;
        [UIApplication.sharedApplication endReceivingRemoteControlEvents];
        // the game's own sound goes on as it was
        [AVAudioSession.sharedInstance setCategory:g_category withOptions:g_options error:nil];
#endif
    });
}
bool apple_media_ready() {
#if TARGET_OS_IPHONE
    return g_on && g_silence.playing;
#else
    return g_on;
#endif
}
void apple_media_info(const std::string& title, const std::string& artist) {
    NSString* t = [NSString stringWithUTF8String:title.c_str()];
    NSString* a = [NSString stringWithUTF8String:artist.c_str()]; // nil when it isn't UTF-8
    on_main(^{
        g_title = t;
        g_artist = a ? a : @"";
        if (g_on) show();
    });
}
void apple_media_pause(bool away) {
#if TARGET_OS_IPHONE
    if (!g_on) return;
    if (away) { [g_silence pause]; return; }
    own_session("back in front");
    [g_silence play];
    show();
#else
    (void)away;
#endif
}

} // namespace gpb
