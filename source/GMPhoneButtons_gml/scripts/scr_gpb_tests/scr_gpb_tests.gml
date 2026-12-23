// The autotest. A made-up device (phone_buttons_test_device) presses every button, so the rules are checked on every platform.
// The real buttons are only asked what they can do; with the argument "realbuttons" a script outside the game presses them.

function gt_start()
{
    global.gt_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, wait: undefined, parts: [], s: {}, events: [], limit: 60000 };
    array_push(global.gt_state.parts, ["the real device", gt_real], ["start and stop", gt_groups], ["wrong arguments", gt_arguments], ["every button", gt_every], ["not started", gt_silent],
        ["holding", gt_hold], ["echo", gt_echo], ["play and pause are one", gt_merge], ["double and triple click", gt_multi], ["clicks far apart", gt_multi_slow], ["multi click off", gt_multi_off],
        ["leaving the app", gt_leave], ["stopping while held", gt_stop_held], ["availability", gt_availability], ["pen", gt_pen], ["pen lands", gt_pen_lands], ["pen button and the pen goes", gt_pen_button],
        ["times", gt_times], ["callback", gt_callback], ["real groups", gt_real_groups], ["shutdown", gt_shutdown]);
    if (gt_wants("realbuttons")) array_push(global.gt_state.parts, ["real presses", gt_real_presses]);
    if (gt_wants("byhand")) array_push(global.gt_state.parts, ["pressed by a person", gt_by_hand]);
}
function gt_wants(_word)
{
    if (os_browser == browser_not_a_browser && environment_get_variable("GMPHONEBUTTONS_" + string_upper(_word)) != "") return true;
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos(_word, parameter_string(_i)) > 0) return true;
    return false;
}

/// Call every frame until global.gt_state.done
function gt_step()
{
    var _t = global.gt_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (get_timer() - _t.time < _t.limit * 1000) return;
            gt_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) gt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.limit = 60000; // ms; a part may give itself longer
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.s = {};
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}

function gt_log(_line)
{
    array_push(global.gt_state.lines, _line);
    show_debug_message("GPB: " + _line);
}
function gt_ok(_good, _what)
{
    if (_good)
    {
        global.gt_state.passed++;
        return true;
    }
    global.gt_state.failed++;
    if (global.gt_state.failed - global.gt_state.bad <= 12) gt_log($"  FAILED {global.gt_state.part}: {_what}   [{phone_buttons_last_error()}]");
    return false;
}
function gt_same(_value, _expected, _what) { return gt_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
/// A PhoneButtonsError, with words in phone_buttons_last_error when it isn't Ok
function gt_code(_code, _expected, _what) { return gt_ok(_code == _expected && (phone_buttons_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }

/// A new made-up device with these groups on, and the events into global.gt_state.events
function gt_device(_groups = [PhoneButtonGroup.Media, PhoneButtonGroup.Capture, PhoneButtonGroup.Pen])
{
    phone_buttons_set_merge_play(true);
    phone_buttons_set_multi_click(false);
    gt_code(phone_buttons_test_device(true), PhoneButtonsError.Ok, "test_device");
    gt_listen();
    for (var _i = 0; _i < array_length(_groups); _i++) gt_code(phone_buttons_start(_groups[_i]), PhoneButtonsError.Ok, "start");
}
/// The events go into a new list: late ones of the part before don't get in
function gt_listen()
{
    global.gt_state.events = [];
    phone_buttons_set_callback(method({ list: global.gt_state.events }, function(_e) { array_push(list, _e); }));
}
function gt_press(_button, _phase = PhoneButtonPhase.Click) { gt_code(phone_buttons_test_event(_button, _phase), PhoneButtonsError.Ok, "test_event"); }
/// How many ms ago this part started
function gt_ms() { return (get_timer() - global.gt_state.time) / 1000; }
/// The events so far are exactly these: [[button, phase], ...]
function gt_heard(_expected, _what)
{
    var _e = global.gt_state.events, _good = array_length(_e) == array_length(_expected), _text = "";
    for (var _i = 0; _i < array_length(_e); _i++)
    {
        _text += $"[{_e[_i].button},{_e[_i].phase}] ";
        if (_good && (_e[_i].button != _expected[_i][0] || _e[_i].phase != _expected[_i][1])) _good = false;
    }
    return gt_ok(_good, $"{_what}: events {_text}, expected {_expected}");
}
/// Runs each function after the one before, with at least _gap ms between, and then is done
function gt_steps(_gap, _list)
{
    var _s = global.gt_state.s;
    _s.gap = _gap;
    _s.list = _list;
    _s.at = 0;
    _s.next = get_timer();
    return function()
    {
        var _s = global.gt_state.s;
        if (get_timer() < _s.next) return false;
        var _f = _s.list[_s.at];
        _s.at++;
        _f();
        _s.next = get_timer() + _s.gap * 1000;
        return _s.at >= array_length(_s.list);
    };
}

// ------------------------------------------------------------------------------------------------ the parts

function gt_real()
{
    var _i = phone_buttons_get_info(), _web = os_browser != browser_not_a_browser, _phone = !_web && (os_type == os_ios || os_type == os_android), _text = "";
    gt_log($"  GMPhoneButtons {phone_buttons_get_version()}: media {_i.media_backend}, capture {_i.capture_backend}, pen {_i.pen_backend}, headphones {_i.headphones}");
    gt_ok(_i.media_backend != "" && _i.capture_backend != "" && _i.pen_backend != "", "backends have names");
    var _first = [PhoneButton.PlayPause, PhoneButton.Capture, PhoneButton.PenButton], _last = [PhoneButton.SeekBackward, PhoneButton.CaptureSecond, PhoneButton.PenAirCircleLeft];
    var _backends = [_i.media_backend, _i.capture_backend, _i.pen_backend];
    for (var _g = 0; _g < 3; _g++) for (var _b = _first[_g]; _b <= _last[_g]; _b++)
    {
        var _a = phone_buttons_get_availability(_b);
        _text += string(_a);
        gt_ok(_a >= 0 && _a <= 3, $"availability of {_b}: {_a}");
        gt_same(phone_buttons_is_available(_b), _a == PhoneButtonsAvailability.Yes, $"is_available of {_b}");
        if (_backends[_g] == "none") gt_same(_a, PhoneButtonsAvailability.NotSupported, $"button {_b} without a backend");
    }
    gt_log($"  availability {_text}");
    if (!_phone) gt_same(_i.capture_backend, "none", "only phones have capture buttons");
    if (!_phone && !_web) gt_same(_i.pen_backend, "none", "no pens on a computer");
    for (var _g = 0; _g < 3; _g++) gt_ok(!phone_buttons_is_started(_g) && !phone_buttons_is_ready(_g), "nothing is started at first");
    gt_ok(!phone_buttons_get_pen().present, "no pen before the start");
    gt_same(phone_buttons_get_pen_action(PhoneButton.PlayPause), PhoneButtonsPenAction.Unknown, "pen action of another button");
}
function gt_groups()
{
    gt_device([]);
    for (var _g = 0; _g < 3; _g++)
    {
        gt_code(phone_buttons_stop(_g), PhoneButtonsError.Ok, "stop before start");
        gt_code(phone_buttons_start(_g), PhoneButtonsError.Ok, "start");
        gt_code(phone_buttons_start(_g), PhoneButtonsError.Ok, "start again");
        gt_ok(phone_buttons_is_started(_g) && phone_buttons_is_ready(_g), "started and ready");
        gt_ok(!phone_buttons_is_started((_g + 1) mod 3), "only this group");
        gt_code(phone_buttons_stop(_g), PhoneButtonsError.Ok, "stop");
        gt_ok(!phone_buttons_is_started(_g) && !phone_buttons_is_ready(_g), "stopped");
    }
    gt_same(phone_buttons_get_info().media_backend, "test", "the made-up device");
    gt_code(phone_buttons_set_media_info("A game 😀", "Señor Ñ"), PhoneButtonsError.Ok, "media info");
}
function gt_arguments()
{
    gt_device([]);
    var _bad = PhoneButtonsError.InvalidArgument;
    gt_code(phone_buttons_start(-1), _bad, "start -1");
    gt_code(phone_buttons_start(3), _bad, "start 3");
    gt_code(phone_buttons_stop(99), _bad, "stop 99");
    gt_ok(!phone_buttons_is_started(99) && !phone_buttons_is_ready(-5), "wrong groups are not on");
    gt_ok(!phone_buttons_check(-1) && !phone_buttons_check(24), "wrong buttons are not held");
    gt_same(phone_buttons_get_availability(24), PhoneButtonsAvailability.NotSupported, "availability of a wrong button");
    gt_code(phone_buttons_test_event(24, 0), _bad, "test_event button");
    gt_code(phone_buttons_test_event(0, 4), _bad, "test_event phase");
    gt_code(phone_buttons_test_set_availability(0, 4), _bad, "test_set_availability");
    gt_code(phone_buttons_test_pen(true, NaN, 0, 0, 0), _bad, "test_pen not a number");
    phone_buttons_test_device(false);
    gt_code(phone_buttons_test_event(0, 0), _bad, "test_event without a test device");
    gt_code(phone_buttons_test_set_availability(0, 0), _bad, "test_set_availability without a test device");
    gt_code(phone_buttons_test_pen(true, 0, 0, 0, 0), _bad, "test_pen without a test device");
    gt_code(phone_buttons_test_leave(), _bad, "test_leave without a test device");
}
function gt_every()
{
    gt_device();
    phone_buttons_set_merge_play(false);
    var _wanted = [];
    for (var _b = 0; _b < 24; _b++)
    {
        gt_press(_b);
        array_push(_wanted, [_b, PhoneButtonPhase.Click]);
    }
    global.gt_state.s.wanted = _wanted;
    return function()
    {
        if (gt_ms() < 200) return false;
        gt_heard(global.gt_state.s.wanted, "each button once, in order");
        var _e = global.gt_state.events, _good = true;
        for (var _i = 0; _i < array_length(_e); _i++) if (!_e[_i].pressed || _e[_i].source == "" || (_i > 0 && _e[_i].time < _e[_i - 1].time)) _good = false;
        gt_ok(_good, "pressed, source and time");
        return true;
    };
}
/// No group is on: nothing arrives
function gt_silent()
{
    gt_device([PhoneButtonGroup.Capture]);
    gt_press(PhoneButton.PlayPause);
    gt_press(PhoneButton.PenButton, PhoneButtonPhase.Down);
    phone_buttons_test_pen(true, 5, 5, 0.5, 0);
    gt_ok(!phone_buttons_check(PhoneButton.PenButton), "a button of a stopped group is not held");
    gt_ok(!phone_buttons_get_pen().present, "no pen while its group is off");
    return function()
    {
        if (gt_ms() < 200) return false;
        gt_heard([], "stopped groups are silent");
        return true;
    };
}
function gt_hold()
{
    gt_device();
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Up); // it was pressed before the game listened
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Down);
    repeat (5) gt_press(PhoneButton.Capture, PhoneButtonPhase.Down); // key repeat
    gt_ok(phone_buttons_check(PhoneButton.Capture), "held");
    gt_press(PhoneButton.CaptureSecond, PhoneButtonPhase.Down); // both at once
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Up);
    gt_ok(!phone_buttons_check(PhoneButton.Capture) && phone_buttons_check(PhoneButton.CaptureSecond), "only the second is held");
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Up);
    gt_press(PhoneButton.CaptureSecond, PhoneButtonPhase.Cancelled);
    gt_ok(!phone_buttons_check(PhoneButton.CaptureSecond), "nothing is held");
    return function()
    {
        if (gt_ms() < 200) return false;
        gt_heard([[8, 1], [9, 1], [8, 2], [9, 3]], "down and up once each");
        var _e = global.gt_state.events;
        if (array_length(_e) == 4) gt_ok(_e[0].pressed && _e[1].pressed && !_e[2].pressed && !_e[3].pressed, "pressed only when it goes down");
        return true;
    };
}
/// The same press told twice by the system counts once
function gt_echo()
{
    gt_device();
    gt_press(PhoneButton.Next);
    gt_press(PhoneButton.Next);
    gt_press(PhoneButton.Previous);
    gt_press(PhoneButton.Next); // another button came between, but it is still the same moment
    return gt_steps(120, [function() {}, function() { gt_press(PhoneButton.Next); },
        function() { gt_heard([[4, 0], [5, 0], [4, 0]], "an echo doesn't count, a second press does"); }]);
}
function gt_merge()
{
    gt_device();
    return gt_steps(120, [function() { gt_press(PhoneButton.Play); }, function() { gt_press(PhoneButton.Pause); }, function()
    {
        gt_press(PhoneButton.Pause, PhoneButtonPhase.Down);
        gt_ok(phone_buttons_check(PhoneButton.PlayPause), "pause is held as play / pause");
        gt_press(PhoneButton.Pause, PhoneButtonPhase.Up);
    }, function()
    {
        gt_heard([[0, 0], [0, 0], [0, 1], [0, 2]], "merged");
        var _e = global.gt_state.events;
        if (array_length(_e) == 4) gt_ok(_e[0].source != _e[1].source, $"the source still says which: {_e[0].source}, {_e[1].source}");
        phone_buttons_set_merge_play(false);
        gt_listen();
        gt_press(PhoneButton.Play);
    }, function() { gt_press(PhoneButton.Pause); }, function() { gt_heard([[1, 0], [2, 0]], "not merged"); }]);
}
function gt_multi()
{
    gt_device();
    phone_buttons_set_multi_click(true);
    gt_press(PhoneButton.PlayPause);
    return gt_steps(100, [function() {}, function()
    {
        gt_heard([], "a first click waits");
        gt_press(PhoneButton.PlayPause);
    }, function() {}, function() {}, function() {}, function() {}, function() {}, function()
    {
        gt_heard([[4, 0]], "two clicks are next");
        gt_press(PhoneButton.Play);
    }, function() { gt_press(PhoneButton.Pause); }, function()
    {
        gt_press(PhoneButton.PlayPause, PhoneButtonPhase.Down);
        gt_press(PhoneButton.PlayPause, PhoneButtonPhase.Up);
    }, function()
    {
        gt_heard([[4, 0], [5, 0]], "three clicks are previous, at once");
        gt_press(PhoneButton.Next); // the headphones' own button doesn't wait
    }, function()
    {
        gt_heard([[4, 0], [5, 0], [4, 0]], "other buttons don't wait");
        phone_buttons_set_multi_click(false);
    }]);
}
/// Two separate presses are not a double click
function gt_multi_slow()
{
    gt_device();
    phone_buttons_set_multi_click(true);
    gt_press(PhoneButton.PlayPause);
    return gt_steps(550, [function() {}, function() { gt_press(PhoneButton.PlayPause); }, function()
    {
        gt_heard([[0, 0], [0, 0]], "two single clicks");
        phone_buttons_set_multi_click(false);
    }]);
}
function gt_multi_off()
{
    gt_device();
    phone_buttons_set_multi_click(true);
    gt_press(PhoneButton.PlayPause);
    phone_buttons_set_multi_click(false); // the click that waits isn't lost
    return gt_steps(600, [function() {}, function()
    {
        gt_heard([[0, 0]], "exactly one click");
        phone_buttons_set_multi_click(true);
        gt_press(PhoneButton.PlayPause);
        phone_buttons_stop(PhoneButtonGroup.Media);
    }, function()
    {
        gt_heard([[0, 0]], "a stopped group drops it");
        phone_buttons_set_multi_click(false);
    }]);
}
function gt_leave()
{
    gt_device();
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Down);
    gt_press(PhoneButton.PenSqueeze, PhoneButtonPhase.Down);
    gt_code(phone_buttons_test_pen(true, 10, 10, 0.2, 0), PhoneButtonsError.Ok, "test_pen");
    gt_code(phone_buttons_test_leave(), PhoneButtonsError.Ok, "leave");
    gt_ok(!phone_buttons_check(PhoneButton.Capture) && !phone_buttons_check(PhoneButton.PenSqueeze) && !phone_buttons_get_pen().present, "nothing is held after leaving");
    gt_ok(phone_buttons_is_started(PhoneButtonGroup.Capture), "the group stays on");
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Up); // let go outside the game
    return gt_steps(200, [function() {}, function()
    {
        var _e = global.gt_state.events, _ends = 0;
        for (var _i = 3; _i < array_length(_e); _i++) _ends += _e[_i].phase == PhoneButtonPhase.Cancelled || (_e[_i].button == PhoneButton.PenHover && _e[_i].phase == PhoneButtonPhase.Up);
        gt_ok(array_length(_e) == 6 && _ends == 3, $"three went down, three were cancelled: {_e}");
        gt_press(PhoneButton.Capture, PhoneButtonPhase.Down);
    }, function() { gt_same(array_length(global.gt_state.events), 7, "works again afterwards"); }]);
}
function gt_stop_held()
{
    gt_device();
    gt_press(PhoneButton.SeekForward, PhoneButtonPhase.Down);
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Down);
    phone_buttons_stop(PhoneButtonGroup.Media);
    gt_ok(!phone_buttons_check(PhoneButton.SeekForward) && phone_buttons_check(PhoneButton.Capture), "only the stopped group lets go");
    return gt_steps(200, [function() {}, function() { gt_heard([[6, 1], [8, 1], [6, 3]], "cancelled by stop"); }]);
}
function gt_availability()
{
    gt_device();
    for (var _a = 0; _a < 4; _a++)
    {
        gt_code(phone_buttons_test_set_availability(PhoneButton.PenSqueeze, _a), PhoneButtonsError.Ok, "set");
        gt_same(phone_buttons_get_availability(PhoneButton.PenSqueeze), _a, "get");
        gt_same(phone_buttons_is_available(PhoneButton.PenSqueeze), _a == 3, "is_available");
    }
    phone_buttons_test_set_availability(PhoneButton.PenSqueeze, PhoneButtonsAvailability.Maybe);
    phone_buttons_test_set_availability(PhoneButton.PenDoubleTap, PhoneButtonsAvailability.Maybe);
    gt_press(PhoneButton.PenSqueeze);
    gt_same(phone_buttons_get_availability(PhoneButton.PenSqueeze), PhoneButtonsAvailability.Yes, "a press shows that it is there");
    gt_same(phone_buttons_get_availability(PhoneButton.PenDoubleTap), PhoneButtonsAvailability.Maybe, "but not the other one");
    for (var _b = 0; _b < 3; _b++) phone_buttons_test_set_availability(_b, PhoneButtonsAvailability.Maybe);
    gt_press(PhoneButton.Pause);
    gt_ok(phone_buttons_is_available(PhoneButton.Pause) && phone_buttons_is_available(PhoneButton.PlayPause) && !phone_buttons_is_available(PhoneButton.Play), "a pause counts as play / pause too");
    phone_buttons_test_set_availability(PhoneButton.PenSqueeze, PhoneButtonsAvailability.NotNow);
    gt_same(phone_buttons_get_availability(PhoneButton.PenSqueeze), PhoneButtonsAvailability.NotNow, "missing now counts more than seen before");
}
function gt_pen()
{
    gt_device();
    phone_buttons_test_pen(true, 120, 340, 0.5, 0);
    var _p = phone_buttons_get_pen();
    gt_ok(_p.present && !_p.touching && _p.x == 120 && _p.y == 340 && _p.distance == 0.5 && _p.pressure == 0, $"hovering: {_p}");
    gt_ok(phone_buttons_check(PhoneButton.PenHover), "hover is held");
    phone_buttons_test_pen(true, 121, 341, 0, 0.7);
    _p = phone_buttons_get_pen();
    gt_ok(_p.present && _p.touching && _p.x == 121 && abs(_p.pressure - 0.7) < 0.0001, $"touching: {_p}");
    repeat (20) phone_buttons_test_pen(true, random(100), 5, 0.1, 0);
    phone_buttons_test_pen(false, 7, 7, 0.3, 0);
    return gt_steps(300, [function() {}, function()
    {
        gt_ok(!phone_buttons_get_pen().present, "gone");
        gt_heard([[15, 1], [15, 2]], "over the screen once");
    }]);
}
/// Between hovering and touching the system says "gone" for a moment: that is no up and down
function gt_pen_lands()
{
    gt_device();
    phone_buttons_test_pen(true, 10, 10, 0.1, 0);
    gt_press(PhoneButton.PenButton, PhoneButtonPhase.Down);
    phone_buttons_test_pen(false, 0, 0, 0, 0);
    phone_buttons_test_pen(true, 10, 10, 0, 0.5);
    gt_ok(phone_buttons_check(PhoneButton.PenButton) && phone_buttons_check(PhoneButton.PenHover), "still held while it lands");
    return gt_steps(300, [function() {}, function() { gt_heard([[15, 1], [10, 1]], "landing is no event"); }]);
}
function gt_pen_button()
{
    gt_device();
    phone_buttons_test_pen(true, 10, 10, 0.1, 0);
    gt_press(PhoneButton.PenButton, PhoneButtonPhase.Down);
    gt_press(PhoneButton.PenEraser, PhoneButtonPhase.Down);
    phone_buttons_test_pen(false, 0, 0, 0, 0);
    return gt_steps(300, [function() {}, function()
    {
        gt_heard([[15, 1], [10, 1], [12, 1], [10, 3], [12, 3], [15, 2]], "a pen that goes lets its buttons go");
        gt_ok(!phone_buttons_check(PhoneButton.PenButton) && !phone_buttons_check(PhoneButton.PenHover), "nothing is held");
    }]);
}
function gt_times()
{
    gt_device();
    global.gt_state.s.from = phone_buttons_get_time();
    gt_press(PhoneButton.Next);
    return function()
    {
        if (gt_ms() < 250) return false;
        var _from = global.gt_state.s.from, _e = global.gt_state.events, _now = phone_buttons_get_time();
        gt_ok(_now - _from > 200 && _now - _from < 5000, $"the clock runs in ms: {_now - _from}");
        if (gt_same(array_length(_e), 1, "one event")) gt_ok(_e[0].time >= _from && _e[0].time - _from < 100, $"the time of the press, not of the frame: {_e[0].time - _from}");
        return true;
    };
}
function gt_callback()
{
    gt_device();
    global.gt_state.s.second = -1;
    phone_buttons_set_callback(function(_e) { global.gt_state.s.second = _e.button; });
    gt_press(PhoneButton.Previous);
    return gt_steps(200, [function() {}, function()
    {
        gt_same(global.gt_state.s.second, PhoneButton.Previous, "a new callback gets the next press");
        gt_same(array_length(global.gt_state.events), 0, "the old one doesn't");
        phone_buttons_clear_callback();
        global.gt_state.s.second = -1;
        gt_press(PhoneButton.Next);
    }, function() { gt_same(global.gt_state.s.second, -1, "no callback, no event"); }]);
}
/// The real device: every group can be started and stopped, or says why not
function gt_real_groups()
{
    phone_buttons_test_device(false);
    gt_listen();
    var _i = phone_buttons_get_info(), _backends = [_i.media_backend, _i.capture_backend, _i.pen_backend];
    for (var _g = 0; _g < 3; _g++) repeat (2)
    {
        var _code = phone_buttons_start(_g);
        gt_code(_code, _backends[_g] == "none" ? PhoneButtonsError.NotSupported : PhoneButtonsError.Ok, $"group {_g}");
        gt_same(phone_buttons_is_started(_g), _code == PhoneButtonsError.Ok, $"group {_g} is started");
        if (_g == PhoneButtonGroup.Media) gt_code(phone_buttons_set_media_info("GMPhoneButtons 😀", "Test"), PhoneButtonsError.Ok, "media info");
        gt_ok(phone_buttons_stop(_g) == PhoneButtonsError.Ok && !phone_buttons_is_started(_g), $"group {_g} stops");
    }
    gt_same(phone_buttons_start(PhoneButtonGroup.Media), _i.media_backend == "none" ? PhoneButtonsError.NotSupported : PhoneButtonsError.Ok, "media once more");
    return function()
    {
        if (gt_ms() < 1500) return false;
        // browsers wait for a click
        if (phone_buttons_get_info().media_backend != "none" && os_browser == browser_not_a_browser) gt_ok(phone_buttons_is_ready(PhoneButtonGroup.Media), "media is ready");
        gt_heard([], "nobody pressed anything");
        phone_buttons_stop(PhoneButtonGroup.Media);
        return true;
    };
}
function gt_shutdown()
{
    gt_device();
    gt_press(PhoneButton.Capture, PhoneButtonPhase.Down);
    phone_buttons_shutdown();
    for (var _g = 0; _g < 3; _g++) gt_ok(!phone_buttons_is_started(_g), "off after shutdown");
    gt_ok(!phone_buttons_check(PhoneButton.Capture), "nothing is held after shutdown");
    gt_ok(phone_buttons_get_info().media_backend != "test", "the made-up device is gone");
    gt_device();
    gt_press(PhoneButton.Next);
    return gt_steps(200, [function() {}, function()
    {
        gt_heard([[4, 0]], "works again after shutdown");
        phone_buttons_test_device(false);
    }]);
}
/// A script outside the game presses play / pause, next and previous (docs/TESTING.md)
function gt_real_presses()
{
    phone_buttons_test_device(false);
    gt_listen();
    gt_code(phone_buttons_start(PhoneButtonGroup.Media), PhoneButtonsError.Ok, "start");
    phone_buttons_start(PhoneButtonGroup.Capture); // Android has them
    phone_buttons_start(PhoneButtonGroup.Pen);
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmphonebuttons_autotest_ready.txt");
        file_text_write_string(_f, "ready");
        file_text_close(_f);
    }
    gt_log("  press now .");
    global.gt_state.s.since = get_timer();
    return function()
    {
        var _e = global.gt_state.events, _seen = array_create(24, 0), _text = "";
        for (var _i = 0; _i < array_length(_e); _i++)
        {
            if (_e[_i].pressed) _seen[_e[_i].button]++;
            _text += $"{demo_names()[_e[_i].button]}/{_e[_i].phase}({_e[_i].source}) ";
        }
        if (gt_ms() < 30000 && (_seen[PhoneButton.PlayPause] == 0 || _seen[PhoneButton.Next] == 0 || _seen[PhoneButton.Previous] == 0))
        {
            global.gt_state.s.since = get_timer();
            return false;
        }
        if (get_timer() - global.gt_state.s.since < 3000000) return false; // and what comes after them
        gt_log("  heard: " + _text);
        gt_same(_seen[PhoneButton.PlayPause], 1, "play / pause");
        gt_same(_seen[PhoneButton.Next], 1, "next");
        gt_same(_seen[PhoneButton.Previous], 1, "previous");
        gt_ok(phone_buttons_is_ready(PhoneButtonGroup.Media), "media is ready");
        for (var _b = 0; _b < 8; _b++) if (_seen[_b] > 0) gt_ok(phone_buttons_get_availability(_b) >= PhoneButtonsAvailability.Maybe, $"button {_b} was pressed, so it is there");
        if (gt_wants("pen")) gt_ok(_seen[PhoneButton.PenHover] == 1 && _seen[PhoneButton.PenButton] == 1, "a pen came, and its button");
        for (var _g = 0; _g < 3; _g++) phone_buttons_stop(_g);
        return true;
    };
}

/// A person presses real buttons (phones). Android: volume down, then volume up. iPhone: play / pause, next and previous in Control
/// Center, then volume down once, which must NOT arrive (no camera runs). Headphones may be pressed too: whatever comes is logged.
function gt_by_hand()
{
    var _s = global.gt_state.s;
    phone_buttons_test_device(false);
    gt_listen();
    gt_code(phone_buttons_start(PhoneButtonGroup.Media), PhoneButtonsError.Ok, "start media");
    phone_buttons_start(PhoneButtonGroup.Capture);
    phone_buttons_start(PhoneButtonGroup.Pen);
    _s.ios = os_type == os_ios;
    _s.need = _s.ios ? [PhoneButton.PlayPause, PhoneButton.Next, PhoneButton.Previous] : [PhoneButton.Capture, PhoneButton.CaptureSecond];
    _s.since = get_timer();
    _s.done_at = -1;
    _s.told = 0;
    global.gt_state.limit = 330000; // 5 minutes for the person, and what comes after
    gt_log(_s.ios ? "  press now: open Control Center, press play, next, previous; close it; then volume down once"
                  : "  press now: volume down, then volume up (headphone buttons too, if any)");
    // big on the screen (obj_gpb_app's Draw GUI): the steps, and what came so far
    _s.steps = _s.ios ? ["1. Open Control Center (swipe down from the top right)", "2. In its GMPhoneButtons player: play, next, previous", "3. Close Control Center", "4. Press volume DOWN once (it must not count)"]
                      : ["1. Press volume DOWN once", "2. Press volume UP once", "(headphones? press their middle button too)"];
    _s.got = [];
    _s.flash = "";
    _s.flash_at = -1;
    return function()
    {
        var _s = global.gt_state.s, _e = global.gt_state.events, _seen = array_create(24, 0), _all = true;
        // each press in the log the moment it comes, so a cut-off run still says what arrived
        for (; _s.told < array_length(_e); _s.told++)
        {
            gt_log($"  came: {demo_names()[_e[_s.told].button]}/{_e[_s.told].phase}({_e[_s.told].source}) after {round((get_timer() - _s.since) / 1000)} ms");
            if (_e[_s.told].pressed) { _s.flash = _e[_s.told].source != "" ? _e[_s.told].source : demo_names()[_e[_s.told].button]; _s.flash_at = get_timer(); } // big on the screen at once
        }
        for (var _i = 0; _i < array_length(_e); _i++) if (_e[_i].pressed) _seen[_e[_i].button]++;
        // Control Center's middle button is play/pause, play, pause or stop: iOS picks one by what the player looks like (stop for an item with no length)
        var _middle = _seen[PhoneButton.PlayPause] + _seen[PhoneButton.Play] + _seen[PhoneButton.Pause] + _seen[PhoneButton.Stop];
        for (var _i = 0; _i < array_length(_s.need); _i++) if ((_s.need[_i] == PhoneButton.PlayPause ? _middle : _seen[_s.need[_i]]) == 0) _all = false;
        if (_all && _s.done_at < 0) _s.done_at = get_timer();
        _s.got = [];
        for (var _i = 0; _i < array_length(_s.need); _i++) array_push(_s.got, [_s.ios ? demo_names()[_s.need[_i]] : (_i == 0 ? "volume down" : "volume up"), (_s.need[_i] == PhoneButton.PlayPause ? _middle : _seen[_s.need[_i]]) > 0]);
        // up to 5 minutes for the person; the end 10 s after the last needed press (on the iPhone: room for the volume press that must not count)
        if (get_timer() - _s.since < 300000000 && (_s.done_at < 0 || get_timer() - _s.done_at < 10000000)) return false;
        var _text = "";
        for (var _i = 0; _i < array_length(_e); _i++) _text += $"{demo_names()[_e[_i].button]}/{_e[_i].phase}({_e[_i].source}) ";
        gt_log("  heard: " + (_text == "" ? "nothing" : _text));
        for (var _i = 0; _i < array_length(_s.need); _i++) gt_ok((_s.need[_i] == PhoneButton.PlayPause ? _middle : _seen[_s.need[_i]]) > 0, $"never heard {demo_names()[_s.need[_i]]}");
        for (var _b = 0; _b < 16; _b++) if (_seen[_b] > 0) gt_ok(phone_buttons_get_availability(_b) >= PhoneButtonsAvailability.Maybe, $"{demo_names()[_b]} was pressed, so it is there: {phone_buttons_get_availability(_b)}");
        if (_s.ios)
        {
            gt_same(_seen[PhoneButton.Capture] + _seen[PhoneButton.CaptureSecond], 0, "volume without a camera (must not come)");
            gt_same(phone_buttons_get_availability(PhoneButton.Capture), PhoneButtonsAvailability.NotNow, "volume down without a camera");
        }
        for (var _g = 0; _g < 3; _g++) phone_buttons_stop(_g);
        return true;
    };
}
