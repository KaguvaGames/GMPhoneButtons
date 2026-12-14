// GMPhoneButtons extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMPhoneButtons_native.h"
#include "gpb_core.h"

using gpb::Engine;

std::string phone_buttons_get_version() { return "1.0.0"; }
std::string phone_buttons_last_error() { return Engine::get().last_error(); }
gm_structs::PhoneButtonsInfo phone_buttons_get_info() {
    Engine& e = Engine::get();
    gm_structs::PhoneButtonsInfo i{};
    i.media_backend = e.backend(gpb::Media);
    i.capture_backend = e.backend(gpb::Capture);
    i.pen_backend = e.backend(gpb::Pen);
    i.headphones = e.headphones();
    return i;
}
bool phone_buttons_is_available(std::int32_t button) { return Engine::get().availability(button) == gpb::Yes; }
std::int32_t phone_buttons_get_availability(std::int32_t button) { return Engine::get().availability(button); }

void phone_buttons_set_callback(const gm::wire::GMFunction& callback) {
    Engine::get().listen([cb = callback](const gpb::Event& e) {
        gm_structs::PhoneButtonsEvent g{};
        g.button = static_cast<gm_enums::PhoneButton>(e.button);
        g.phase = static_cast<gm_enums::PhoneButtonPhase>(e.phase);
        g.pressed = e.phase == gpb::Click || e.phase == gpb::Down;
        g.time = e.time;
        g.source = e.source;
        cb.call(g);
    });
}
void phone_buttons_clear_callback() { Engine::get().listen(nullptr); }

std::int32_t phone_buttons_start(std::int32_t group) { return Engine::get().start(group); }
std::int32_t phone_buttons_stop(std::int32_t group) { return Engine::get().stop(group); }
bool phone_buttons_is_started(std::int32_t group) { return Engine::get().started(group); }
bool phone_buttons_is_ready(std::int32_t group) { return Engine::get().ready(group); }
bool phone_buttons_check(std::int32_t button) { return Engine::get().check(button); }
double phone_buttons_get_time() { return Engine::get().now(); }
void phone_buttons_set_merge_play(bool merge) { Engine::get().merge(merge); }
void phone_buttons_set_multi_click(bool multi) { Engine::get().multi(multi); }
std::int32_t phone_buttons_set_media_info(std::string_view title, std::string_view artist) {
    return Engine::get().media_info(std::string(title), std::string(artist));
}
gm_structs::PhoneButtonsPen phone_buttons_get_pen() {
    const gpb::PenState p = Engine::get().pen();
    gm_structs::PhoneButtonsPen g{};
    g.present = p.present;
    g.touching = p.touching;
    g.x = p.x;
    g.y = p.y;
    g.distance = p.distance;
    g.pressure = p.pressure;
    g.tilt = p.tilt;
    g.direction = p.direction;
    g.roll = p.roll;
    return g;
}
std::int32_t phone_buttons_get_pen_action(std::int32_t button) { return Engine::get().pen_action(button); }
void phone_buttons_shutdown() { Engine::get().shutdown(); }

std::int32_t phone_buttons_test_device(bool on) { return Engine::get().test_device(on); }
std::int32_t phone_buttons_test_event(std::int32_t button, std::int32_t phase) { return Engine::get().test_event(button, phase); }
std::int32_t phone_buttons_test_set_availability(std::int32_t button, std::int32_t availability) { return Engine::get().test_availability(button, availability); }
std::int32_t phone_buttons_test_pen(bool present, double x, double y, double distance, double pressure) {
    gpb::PenState p;
    p.present = present;
    p.x = x;
    p.y = y;
    p.distance = distance;
    p.pressure = pressure;
    p.touching = present && distance <= 0 && pressure > 0;
    return Engine::get().test_pen(p);
}
std::int32_t phone_buttons_test_leave() { return Engine::get().test_leave(); }
