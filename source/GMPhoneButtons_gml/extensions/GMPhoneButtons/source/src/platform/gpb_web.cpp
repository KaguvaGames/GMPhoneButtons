// Browsers: tools/web/browser.js has the Media Session API and the Pointer Events
#include "../core/gpb_core.h"
#include <emscripten/emscripten.h>

extern "C" {
__attribute__((import_module("env"), import_name("gpb_js_start"))) void gpb_js_start(int group, int on);
__attribute__((import_module("env"), import_name("gpb_js_info"))) void gpb_js_info(const char* title, const char* artist);
}

namespace gpb {
namespace {
bool g_media = false, g_pen = false, g_playing = false;
struct WebDevice : Device {
    std::string backend(Group g) override { return g == Media && g_media ? "Media Session" : g == Pen && g_pen ? "Pointer Events" : "none"; }
    Availability available(int b) override {
        if (group_of(b) == Media) return g_media ? Maybe : Never;
        return g_pen && (b == PenButton || b == PenEraser || b == PenHover) ? Maybe : Never;
    }
    Result start(Group g) override {
        if (g == Capture) return {NotSupported, "browsers keep the volume buttons"};
        if (g == Media ? !g_media : !g_pen) return {NotSupported, "this browser has no such buttons"};
        gpb_js_start(g, 1);
        return {};
    }
    void stop(Group g) override { gpb_js_start(g, 0); }
    bool ready(Group g) override { return g == Media ? g_playing : true; }
    void media_info(const std::string& t, const std::string& a) override { gpb_js_info(t.c_str(), a.c_str()); }
};
} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<WebDevice>(); }
} // namespace gpb

using gpb::Engine;
extern "C" {
EMSCRIPTEN_KEEPALIVE void gpb_web_has(int media, int pen) { gpb::g_media = media != 0; gpb::g_pen = pen != 0; }
EMSCRIPTEN_KEEPALIVE void gpb_web_playing(int yes) { gpb::g_playing = yes != 0; }
EMSCRIPTEN_KEEPALIVE void gpb_web_button(int button, int phase) { Engine::get().feed(button, phase, ""); }
EMSCRIPTEN_KEEPALIVE void gpb_web_pen(int present, int touching, double x, double y, double pressure, double tilt, double direction, double roll) {
    gpb::PenState p;
    p.present = present != 0;
    p.touching = touching != 0;
    p.x = x;
    p.y = y;
    p.pressure = pressure;
    p.tilt = tilt;
    p.direction = direction;
    p.roll = roll;
    Engine::get().feed_pen(p);
}
EMSCRIPTEN_KEEPALIVE void gpb_web_left() { Engine::get().left(); }
EMSCRIPTEN_KEEPALIVE void gpb_web_frame() { Engine::get().tick(); }
}
