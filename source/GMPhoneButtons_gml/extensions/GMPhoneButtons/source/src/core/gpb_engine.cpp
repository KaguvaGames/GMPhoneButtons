#include "gpb_core.h"
#include <cmath>

namespace gpb {

namespace {
constexpr double kEcho = 30;       // ms: the same press told twice (Bluetooth and cable, window and media session)
constexpr double kMultiClick = 350;
constexpr double kPenGone = 120;
const char* const kNames[kButtons] = {"play/pause", "play", "pause", "stop", "next", "previous", "seek forward", "seek backward", "capture", "capture second",
                                      "pen button", "pen button 2", "pen eraser", "pen double tap", "pen squeeze", "pen hover", "air click", "air double click",
                                      "air left", "air right", "air up", "air down", "air circle right", "air circle left"};
bool is_button(int b) { return b >= 0 && b < kButtons; }
bool is_group(int g) { return g >= 0 && g < kGroups; }
}

struct Engine::TestDevice : Device {
    Availability what[kButtons];
    TestDevice() { for (Availability& a : what) a = Yes; }
    std::string backend(Group) override { return "test"; }
    Availability available(int b) override { return what[b]; }
    Result start(Group) override { return {}; }
    bool ready(Group) override { return true; }
    bool headphones() override { return what[PlayPause] == Yes; }
};

Engine& Engine::get() {
    static Engine* e = new Engine; // never destroyed: the system may still call while the game ends
    return *e;
}

std::shared_ptr<Device> Engine::device() {
    std::lock_guard<std::mutex> g(m);
    if (test) return test;
    if (!real) real = make_device();
    return real;
}
int Engine::fail(int code, const std::string& why) {
    std::lock_guard<std::mutex> g(m);
    error = why;
    return code;
}
int Engine::done(const Result& r) { return fail(r.code, r.code == Ok ? "" : r.message); }
std::string Engine::last_error() {
    std::lock_guard<std::mutex> g(m);
    return error;
}

int Engine::availability(int button) {
    if (!is_button(button)) { fail(InvalidArgument, "button is a PhoneButton"); return Never; }
    const Availability a = device()->available(button);
    std::lock_guard<std::mutex> g(m);
    if (!seen[button]) return a;
    // no headphones, but something else has the button: a keyboard, a remote control
    return a == Maybe ? Yes : a == NotNow && group_of(button) == Media ? Maybe : a;
}
int Engine::start(int group) {
    if (!is_group(group)) return fail(InvalidArgument, "group is a PhoneButtonGroup");
    if (started(group)) return done({});
    std::string t, a;
    {
        // before the system is asked: its first news may come at once
        std::lock_guard<std::mutex> g(m);
        on[group] = true;
        if (group == Pen) work();
        t = title; a = artist;
    }
    std::shared_ptr<Device> d = device();
    if (group == Media) d->media_info(t, a);
    const Result r = d->start(static_cast<Group>(group));
    if (r.code != Ok) {
        std::lock_guard<std::mutex> g(m);
        on[group] = false;
    }
    return done(r);
}
int Engine::stop(int group) {
    if (!is_group(group)) return fail(InvalidArgument, "group is a PhoneButtonGroup");
    {
        std::lock_guard<std::mutex> g(m);
        error.clear();
        if (!on[group]) return Ok;
        release(group);
        on[group] = false;
    }
    device()->stop(static_cast<Group>(group));
    return Ok;
}
bool Engine::started(int group) {
    std::lock_guard<std::mutex> g(m);
    return is_group(group) && on[group];
}
bool Engine::ready(int group) { return started(group) && device()->ready(static_cast<Group>(group)); }
bool Engine::check(int button) {
    std::lock_guard<std::mutex> g(m);
    return is_button(button) && held[button];
}
int Engine::media_info(const std::string& t, const std::string& a) {
    {
        std::lock_guard<std::mutex> g(m);
        title = t; artist = a;
    }
    device()->media_info(t, a);
    return done({});
}
PenState Engine::pen() {
    std::lock_guard<std::mutex> g(m);
    return on[Pen] ? where : PenState{};
}
int Engine::pen_action(int button) { return button == PenDoubleTap || button == PenSqueeze ? device()->pen_action(button) : 0; }
void Engine::listen(std::function<void(const Event&)> f) {
    std::lock_guard<std::mutex> g(m);
    listener = std::move(f);
}

void Engine::tell(int button, int phase, const std::string& source) {
    if (listener) listener({button, phase, now(), source});
}
void Engine::finish_clicks() {
    if (clicks == 0) return;
    const int n = clicks;
    clicks = 0;
    tell(n == 1 ? PlayPause : n == 2 ? Next : Previous, Click, n == 1 ? kNames[PlayPause] : "multi click");
}
void Engine::merge(bool yes) {
    std::lock_guard<std::mutex> g(m);
    merging = yes;
    if (!yes) finish_clicks();
}
void Engine::multi(bool yes) {
    std::lock_guard<std::mutex> g(m);
    multiple = yes;
    if (yes) work();
    else finish_clicks();
}
void Engine::late() {
    const double t = now();
    if (clicks > 0 && t >= deadline) finish_clicks();
    if (gone == 0 || t < gone) return;
    gone = 0;
    // a pen that is gone can't let its buttons go any more
    for (int b = PenButton; b <= PenEraser; ++b)
        if (held[b]) { held[b] = false; tell(b, Cancelled, kNames[b]); }
    hover(false);
}
void Engine::work() {
#ifndef __EMSCRIPTEN__
    if (th.joinable()) return;
    quit = false;
    th = std::thread([this] {
        std::unique_lock<std::mutex> k(m);
        while (!quit) {
            late();
            double next = clicks > 0 ? deadline : 0;
            if (gone > 0 && (next == 0 || gone < next)) next = gone;
            if (next == 0) cv.wait(k);
            else cv.wait_for(k, std::chrono::duration<double, std::milli>(next - now() > 0 ? next - now() : 0));
        }
    });
#endif
}
void Engine::stop_work() {
    std::thread t;
    {
        std::lock_guard<std::mutex> g(m);
        quit = true;
        t = std::move(th);
    }
    cv.notify_all();
    if (t.joinable()) t.join();
}
void Engine::tick() {
    std::lock_guard<std::mutex> g(m);
    late();
}

void Engine::feed(int button, int phase, const char* source, bool made_up) {
    if (!is_button(button)) return;
    std::lock_guard<std::mutex> g(m);
    if (made_up != !!test || !on[group_of(button)]) return;
    seen[button] = true;
    const std::string name = source && *source ? source : kNames[button];
    if (merging && (button == Play || button == Pause)) button = PlayPause;
    seen[button] = true;
    const double t = now();
    const bool echo = last[button] > 0 && t - last[button] < kEcho;

    if (phase == Up || phase == Cancelled) {
        if (!held[button]) return; // pressed before the group was started, or while the app was away
        held[button] = false;
        tell(button, phase, name);
        return;
    }
    if (held[button] || echo) return; // key repeat, or one press on two ways
    last[button] = t;
    if (button == PlayPause && multiple && merging) {
        ++clicks;
        deadline = t + kMultiClick;
        if (clicks == 3) finish_clicks(); // nothing can follow
        cv.notify_all();
        return;
    }
    held[button] = phase == Down;
    tell(button, phase == Down ? Down : Click, name);
}
void Engine::hover(bool present) {
    if (present == held[PenHover]) return;
    held[PenHover] = present;
    if (present) seen[PenHover] = true;
    tell(PenHover, present ? Down : Up, kNames[PenHover]);
}
void Engine::feed_pen(const PenState& p, bool made_up) {
    std::lock_guard<std::mutex> g(m);
    if (made_up != !!test || !on[Pen]) return;
    if (p.present) {
        where = p;
        gone = 0;
        hover(true);
        return;
    }
    where = {};
    // between hovering and touching the system says "gone" for a moment
    if (held[PenHover] && gone == 0) {
        gone = now() + kPenGone;
        cv.notify_all();
    }
}
void Engine::release(int group) {
    if (group == Media) clicks = 0;
    for (int b = 0; b < kButtons; ++b)
        if (held[b] && group_of(b) == group) {
            held[b] = false;
            tell(b, Cancelled, kNames[b]);
        }
    if (group == Pen) { where = {}; gone = 0; }
}
void Engine::left(bool made_up) {
    std::lock_guard<std::mutex> g(m);
    if (made_up != !!test) return;
    for (int i = 0; i < kGroups; ++i) release(i);
}
void Engine::shutdown() {
    listen(nullptr);
    for (int i = 0; i < kGroups; ++i) stop(i);
    multi(false);
    stop_work();
    std::lock_guard<std::mutex> g(m);
    test.reset();
    merging = true;
    error.clear();
}

int Engine::test_device(bool yes) {
    for (int i = 0; i < kGroups; ++i) stop(i);
    std::lock_guard<std::mutex> g(m);
    test = yes ? std::make_shared<TestDevice>() : nullptr;
    for (int b = 0; b < kButtons; ++b) { seen[b] = false; last[b] = 0; }
    error.clear();
    return Ok;
}
int Engine::test_event(int button, int phase) {
    if (!is_button(button)) return fail(InvalidArgument, "button is a PhoneButton");
    if (phase < Click || phase > Cancelled) return fail(InvalidArgument, "phase is a PhoneButtonPhase");
    {
        std::lock_guard<std::mutex> g(m);
        error = test ? "" : "phone_buttons_test_device(true) first";
        if (!test) return InvalidArgument;
    }
    feed(button, phase, "", true);
    return Ok;
}
int Engine::test_availability(int button, int a) {
    if (!is_button(button)) return fail(InvalidArgument, "button is a PhoneButton");
    if (a < Never || a > Yes) return fail(InvalidArgument, "availability is a PhoneButtonsAvailability");
    std::lock_guard<std::mutex> g(m);
    error = test ? "" : "phone_buttons_test_device(true) first";
    if (!test) return InvalidArgument;
    test->what[button] = static_cast<Availability>(a);
    return Ok;
}
int Engine::test_pen(const PenState& p) {
    for (double v : {p.x, p.y, p.distance, p.pressure})
        if (!std::isfinite(v)) return fail(InvalidArgument, "that is not a number");
    {
        std::lock_guard<std::mutex> g(m);
        error = test ? "" : "phone_buttons_test_device(true) first";
        if (!test) return InvalidArgument;
    }
    feed_pen(p, true);
    return Ok;
}
int Engine::test_leave() {
    {
        std::lock_guard<std::mutex> g(m);
        error = test ? "" : "phone_buttons_test_device(true) first";
        if (!test) return InvalidArgument;
    }
    left(true);
    return Ok;
}

} // namespace gpb
