if (autotest && turn < 0) // let the window appear
{
    if (++frames > 30)
    {
        turn = 0;
        frames = 0;
        open_page(order[0]);
    }
    exit;
}
if (page == 4) gt_step();
else if (scene != undefined) scene.step();

if (!autotest)
{
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 60) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / array_length(names)), 0, array_length(names) - 1));
    exit;
}

// the autotest: each page for a while, and a picture of it
if (page == 4 && !global.gt_state.done) exit;
frames++;
if (page == 0 && frames mod 40 == 10) scene.event({ pressed: true, button: choose(PhoneButton.Next, PhoneButton.Previous, PhoneButton.PlayPause) });
if (page == 1 && frames == 60) scene.take();
if (frames == 75) shot = ["runner", "birds", "fireflies", "buttons", "tests"][page];
if (frames < 78 + (os_browser == browser_not_a_browser ? 0 : 90)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
if (++turn < array_length(order))
{
    open_page(order[turn]);
    exit;
}
var _t = global.gt_state, _text = $"GMPhoneButtons {phone_buttons_get_version()}, on os {os_type}, browser {os_browser}\n", _result = _t.failed == 0 && _t.passed > 100 ? "PASS" : "FAIL";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
write_log(_text + $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n");
show_debug_message($"GPB: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
autotest = false;
open_page(3);
if (os_browser == browser_not_a_browser) game_end();
