// macOS: media keys and headphones
#include "gpb_apple.h"
namespace gpb {
namespace {
struct MacDevice : Device {
    std::string backend(Group g) override { return g == Media ? "MPRemoteCommandCenter" : "none"; }
   
    Availability available(int b) override { return group_of(b) == Media ? Maybe : Never; }
    Result start(Group g) override { return g == Media ? apple_media_start() : Result{NotSupported, "macOS has no such buttons"}; }
    void stop(Group g) override { if (g == Media) apple_media_stop(); }
    bool ready(Group g) override { return g == Media && apple_media_ready(); }
    void media_info(const std::string& t, const std::string& a) override { apple_media_info(t, a); }
};
} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<MacDevice>(); }
} // namespace gpb
