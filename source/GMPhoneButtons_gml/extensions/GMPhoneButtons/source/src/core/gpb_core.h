// The rules for every platform: which presses count, merging, double clicks, what is held. A platform only passes on
// what the system says (Engine::feed, from any thread) and says what exists (Device).
#pragma once
#include <chrono>
#include <condition_variable>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <thread>

namespace gpb {

// The values of spec.gmidl
enum Code { Ok = 0, NotSupported = -1, InvalidArgument = -2, Failed = -3 };
enum Group { Media, Capture, Pen, kGroups };
enum Button {
    PlayPause, Play, Pause, Stop, Next, Previous, SeekForward, SeekBackward,
    CaptureFirst, CaptureSecond,
    PenButton, PenButton2, PenEraser, PenDoubleTap, PenSqueeze, PenHover,
    AirClick, AirDoubleClick, AirLeft, AirRight, AirUp, AirDown, AirCircleRight, AirCircleLeft,
    kButtons
};
enum Phase { Click, Down, Up, Cancelled };
enum Availability { Never, NotNow, Maybe, Yes };

inline Group group_of(int b) { return b <= SeekBackward ? Media : b <= CaptureSecond ? Capture : Pen; }

struct Event { int button, phase; double time; std::string source; };
struct Result { int code = Ok; std::string message; };
struct PenState { bool present = false, touching = false; double x = 0, y = 0, distance = 0, pressure = 0, tilt = 0, direction = 0, roll = 0; };

// What a platform has. Called on the game's thread, never with the engine locked
struct Device {
    virtual ~Device() = default;
    virtual std::string backend(Group) { return "none"; }
    virtual Availability available(int button) { (void)button; return Never; }
    virtual Result start(Group) { return {NotSupported, "there are no such buttons here"}; }
    virtual void stop(Group) {}
    virtual bool ready(Group) { return false; } // only asked while the group is started
    virtual bool headphones() { return false; }
    virtual int pen_action(int button) { (void)button; return 0; }
    virtual void media_info(const std::string& title, const std::string& artist) { (void)title; (void)artist; }
};
std::shared_ptr<Device> make_device(); // src/platform

class Engine {
public:
    static Engine& get();

    // the game
    std::string backend(Group g) { return device()->backend(g); }
    bool headphones() { return device()->headphones(); }
    int availability(int button);
    int start(int group);
    int stop(int group);
    bool started(int group);
    bool ready(int group);
    bool check(int button);
    void merge(bool on);
    void multi(bool on);
    int media_info(const std::string& title, const std::string& artist);
    PenState pen();
    int pen_action(int button);
    void listen(std::function<void(const Event&)> f);
    std::string last_error();
    void shutdown();
    double now() const { return std::chrono::duration<double, std::milli>(Clock::now() - zero).count(); }

    // the platform, from any thread. made_up: from the test device
    void feed(int button, int phase, const char* source, bool made_up = false);
    void feed_pen(const PenState& p, bool made_up = false);
    void left(bool made_up = false); // the player left the app: nothing is held any more

    int test_device(bool on);
    int test_event(int button, int phase);
    int test_availability(int button, int a);
    int test_pen(const PenState& p);
    int test_leave();

    void tick(); // browsers: every frame. Elsewhere a thread waits for what comes late

private:
    using Clock = std::chrono::steady_clock;
    struct TestDevice;
    std::mutex m;
    std::shared_ptr<Device> real;
    std::shared_ptr<TestDevice> test;
    bool on[kGroups] = {}, held[kButtons] = {}, seen[kButtons] = {};
    double last[kButtons] = {}; // when it was pressed
    bool merging = true, multiple = false;
    int clicks = 0;
    double deadline = 0, gone = 0; // when the clicks are counted; when the pen is really gone
    PenState where;
    std::string error, title, artist;
    std::function<void(const Event&)> listener;
    std::condition_variable cv;
    std::thread th;
    bool quit = false;
    const Clock::time_point zero = Clock::now();

    std::shared_ptr<Device> device();
    int fail(int code, const std::string& why);
    int done(const Result& r);
    void stop_work();
    // with m held
    void tell(int button, int phase, const std::string& source);
    void hover(bool present);
    void release(int group);
    void finish_clicks();
    void late();
    void work();
};

} // namespace gpb
