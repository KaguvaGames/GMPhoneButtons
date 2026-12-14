// The demo's pages: a tiny game for each group of buttons, and a list of all of them. obj_gpb_app shows one at a time.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the build scripts turn it on for phones, which have no environment variables
#macro Autotest:DEMO_AUTOTEST true
#macro DEMO_BACK #101821
#macro DEMO_TEXT #dce6f0
#macro DEMO_SOFT #8fa3b8
#macro DEMO_HOT #ffd166
#macro DEMO_GOOD #81c995
#macro DEMO_BAD #e07a5f

function demo_text(_x, _y, _text, _color = DEMO_TEXT, _scale = 1, _align = fa_left)
{
    draw_set_halign(_align);
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 14, 14, false);
    draw_set_color(c_white);
}
function demo_names()
{
    static _names = ["Play / pause", "Play", "Pause", "Stop", "Next", "Previous", "Seek forward", "Seek backward", "Capture", "Capture 2", "Pen button", "Pen button 2", "Pen eraser", "Pencil double tap",
        "Pencil squeeze", "Pen over screen", "Air: click", "Air: double click", "Air: left", "Air: right", "Air: up", "Air: down", "Air: circle right", "Air: circle left"];
    return _names;
}
/// Starts a group and says what the player can do: the text for the top of a game
function demo_start(_group, _button, _ready, _otherwise)
{
    if (phone_buttons_start(_group) != PhoneButtonsError.Ok) return _otherwise;
    return phone_buttons_get_availability(_button) >= PhoneButtonsAvailability.Maybe ? _ready : _otherwise;
}

// ------------------------------------------------------------------------------------------------ headphones: the night runner

/// Next and previous change the lane, play / pause dashes through a cracked wall. Nobody loses: a wall only slows down
function DemoRunner() constructor
{
    help = demo_start(PhoneButtonGroup.Media, PhoneButton.PlayPause, "Headphones or media keys: next and previous change the lane, play / pause dashes", "Connect headphones with buttons. Keyboard: up, down, space");
    lane = 1;
    y_now = 360;
    dash = 0;
    stun = 0;
    far = 0;
    walls = [];
    timer = 30;
    static event = function(_e)
    {
        if (!_e.pressed) return;
        if (_e.button == PhoneButton.Next) lane = min(2, lane + 1);
        if (_e.button == PhoneButton.Previous) lane = max(0, lane - 1);
        if (_e.button == PhoneButton.PlayPause) dash = 28;
    };
    static step = function()
    {
        if (keyboard_check_pressed(vk_down)) event({ pressed: true, button: PhoneButton.Next });
        if (keyboard_check_pressed(vk_up)) event({ pressed: true, button: PhoneButton.Previous });
        if (keyboard_check_pressed(vk_space)) event({ pressed: true, button: PhoneButton.PlayPause });
        y_now = lerp(y_now, 220 + lane * 140, 0.25);
        dash = max(0, dash - 1);
        stun = max(0, stun - 1);
        var _speed = stun > 0 ? 2 : (dash > 0 ? 17 : 8);
        far += _speed / 40;
        timer -= _speed / 8;
        if (timer <= 0)
        {
            var _free = irandom(2);
            for (var _i = 0; _i < 3; _i++) if (_i != _free) array_push(walls, { x: DEMO_W + 40, lane: _i, cracked: random(1) < 0.4, gone: 0 });
            timer = 75;
        }
        for (var _i = array_length(walls) - 1; _i >= 0; _i--)
        {
            var _w = walls[_i];
            _w.x -= _speed;
            if (_w.gone > 0) _w.gone++;
            else if (abs(_w.x - 220) < 34 && abs(y_now - 220 - _w.lane * 140) < 60)
            {
                if (_w.cracked && dash > 0) far += 5;
                else stun = 40;
                _w.gone = 1;
            }
            if (_w.x < -60 || _w.gone > 20) array_delete(walls, _i, 1);
        }
    };
    static draw = function()
    {
        demo_text(DEMO_W / 2, 80, help, DEMO_SOFT, 1.4, fa_center);
        for (var _i = 0; _i < 3; _i++) demo_box(0, 285 + _i * 140, DEMO_W, 6, #26313d);
        for (var _i = 0; _i < array_length(walls); _i++)
        {
            var _w = walls[_i], _y = 225 + _w.lane * 140;
            draw_set_alpha(1 - min(1, _w.gone / 20));
            demo_box(_w.x - 18, _y - 60, 36, 120, _w.cracked ? #8a6d4b : #4a5b70);
            if (_w.cracked) for (var _k = 0; _k < 4; _k++) draw_line_width_color(_w.x - 14 + (_k mod 2) * 24, _y - 50 + _k * 26, _w.x + 10 - (_k mod 2) * 22, _y - 24 + _k * 26, 3, DEMO_BACK, DEMO_BACK);
            draw_set_alpha(1);
        }
        if (dash > 0) for (var _i = 1; _i < 5; _i++) draw_circle_color(220 - _i * 26, y_now + 22, 24 - _i * 4, merge_color(DEMO_HOT, DEMO_BACK, _i * 0.2), DEMO_BACK, false);
        draw_circle_color(220, y_now + 22, 28, stun > 0 ? DEMO_BAD : DEMO_HOT, stun > 0 ? #a04a3a : #f0a030, false);
        draw_circle_color(230, y_now + 14, 5, DEMO_BACK, DEMO_BACK, false);
        demo_text(DEMO_W - 40, 620, $"{floor(far)} m", DEMO_TEXT, 2.4, fa_right);
    };
    static clean = function() { phone_buttons_stop(PhoneButtonGroup.Media); };
}

// ------------------------------------------------------------------------------------------------ capture buttons: bird photographer

/// A button takes a picture: catch as many birds in the frame as possible. On iOS the buttons come only while a camera runs
function DemoPhoto() constructor
{
    help = demo_start(PhoneButtonGroup.Capture, PhoneButton.Capture, "Volume or camera button: take a picture when many birds are in the frame", "No capture buttons here now (iPhone: only while a camera runs). Space or a click on the frame");
    birds = [];
    repeat (9) array_push(birds, { x: random(DEMO_W), y: random_range(190, 560), v: random_range(3, 8) * choose(-1, 1), t: random(99) });
    flash = 0;
    last = -1;
    best = 0;
    static inside = function(_b) { return point_in_rectangle(_b.x, _b.y, 440, 200, 840, 520); };
    static take = function()
    {
        last = 0;
        for (var _i = 0; _i < array_length(birds); _i++) last += inside(birds[_i]);
        best = max(best, last);
        flash = 1;
    };
    static event = function(_e) { if (_e.phase == PhoneButtonPhase.Up && (_e.button == PhoneButton.Capture || _e.button == PhoneButton.CaptureSecond)) take(); }; // on letting go, as cameras do
    static step = function()
    {
        if (keyboard_check_pressed(vk_space) || (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), 440, 200, 840, 520))) take();
        flash = max(0, flash - 0.06);
        for (var _i = 0; _i < array_length(birds); _i++)
        {
            var _b = birds[_i];
            _b.x += _b.v;
            _b.t += 0.25;
            _b.y = clamp(_b.y + sin(_b.t * 0.3) * 1.5, 180, 580);
            if (_b.x < -40) _b.x = DEMO_W + 40;
            if (_b.x > DEMO_W + 40) _b.x = -40;
        }
    };
    static draw = function()
    {
        // with_camera: draw
        demo_text(DEMO_W / 2, 80, help, DEMO_SOFT, 1.4, fa_center);
        for (var _i = 0; _i < array_length(birds); _i++)
        {
            var _b = birds[_i], _c = inside(_b) ? DEMO_HOT : #7fa8c9, _f = sin(_b.t) * 16;
            draw_line_width_color(_b.x - 24, _b.y - _f, _b.x, _b.y, 5, _c, _c);
            draw_line_width_color(_b.x, _b.y, _b.x + 24, _b.y - _f, 5, _c, _c);
        }
        for (var _i = 0; _i < 4; _i++)
        {
            var _x = _i mod 2 == 0 ? 440 : 840, _y = _i < 2 ? 200 : 520, _sx = _i mod 2 == 0 ? 60 : -60, _sy = _i < 2 ? 60 : -60;
            draw_line_width_color(_x, _y, _x + _sx, _y, 5, c_white, c_white);
            draw_line_width_color(_x, _y, _x, _y + _sy, 5, c_white, c_white);
        }
        if (flash > 0)
        {
            draw_set_alpha(flash);
            draw_rectangle_color(440, 200, 840, 520, c_white, c_white, c_white, c_white, false);
            draw_set_alpha(1);
        }
        demo_text(DEMO_W / 2, 580, last < 0 ? "" : $"{last} birds in the picture. Best: {best}", DEMO_TEXT, 2, fa_center);
    };
    static clean = function()
    {
        // with_camera: close
        phone_buttons_stop(PhoneButtonGroup.Capture);
    };
    // with_camera: open
}

// ------------------------------------------------------------------------------------------------ pen: fireflies

/// Fireflies follow a pen that hovers; its button, a squeeze or a double tap gives them another colour
function DemoPen() constructor
{
    help = demo_start(PhoneButtonGroup.Pen, PhoneButton.PenHover, "Hold a pen over the screen. Its button, a squeeze or a double tap: another colour", "No pen here: move the mouse, press its right button");
    colors = [DEMO_HOT, #7fd1ff, #f28fb1, DEMO_GOOD];
    color = 0;
    to_x = DEMO_W / 2;
    to_y = DEMO_H / 2;
    pen = phone_buttons_get_pen();
    flies = [];
    repeat (40) array_push(flies, { x: random(DEMO_W), y: random_range(100, DEMO_H), vx: 0, vy: 0, a: random(360) });
    static event = function(_e) { if (_e.pressed && _e.button >= PhoneButton.PenButton && _e.button != PhoneButton.PenHover) color = (color + 1) mod 4; };
    static step = function()
    {
        pen = phone_buttons_get_pen();
        if (!pen.present && mouse_check_button_pressed(mb_right)) color = (color + 1) mod 4;
        if (pen.present)
        {
            // the pen comes in pixels of the window; the picture keeps its proportions and is in the middle
            var _s = max(0.01, min(window_get_width() / DEMO_W, window_get_height() / DEMO_H));
            to_x = (pen.x - (window_get_width() - DEMO_W * _s) / 2) / _s;
            to_y = (pen.y - (window_get_height() - DEMO_H * _s) / 2) / _s;
        }
        else
        {
            to_x = device_mouse_x_to_gui(0);
            to_y = device_mouse_y_to_gui(0);
        }
        for (var _i = 0; _i < array_length(flies); _i++)
        {
            var _f = flies[_i], _d = max(40, point_distance(_f.x, _f.y, to_x, to_y));
            _f.a += random_range(-20, 20);
            _f.vx = (_f.vx + (to_x - _f.x) / _d * 0.6 + lengthdir_x(0.5, _f.a)) * 0.96;
            _f.vy = (_f.vy + (to_y - _f.y) / _d * 0.6 + lengthdir_y(0.5, _f.a)) * 0.96;
            _f.x += _f.vx;
            _f.y += _f.vy;
        }
    };
    static draw = function()
    {
        demo_text(DEMO_W / 2, 80, help, DEMO_SOFT, 1.4, fa_center);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < array_length(flies); _i++) draw_circle_color(flies[_i].x, flies[_i].y, 22, colors[color], c_black, false);
        gpu_set_blendmode(bm_normal);
        if (pen.present)
        {
            draw_circle_color(to_x, to_y, 10 + pen.distance * 40, c_white, c_white, true);
            draw_line_width_color(to_x, to_y, to_x + lengthdir_x(90 * dsin(pen.tilt), pen.direction), to_y + lengthdir_y(90 * dsin(pen.tilt), pen.direction), 4, c_white, DEMO_SOFT);
            demo_text(24, 600, $"distance {pen.distance}  pressure {pen.pressure}  tilt {round(pen.tilt)}  direction {round(pen.direction)}", DEMO_SOFT, 1.2);
        }
    };
    static clean = function() { phone_buttons_stop(PhoneButtonGroup.Pen); };
}

// ------------------------------------------------------------------------------------------------ every button

function DemoList() constructor
{
    for (var _i = 0; _i < 3; _i++) phone_buttons_start(_i);
    glow = array_create(24, 0);
    have = array_create(24, 0);
    info = phone_buttons_get_info();
    frame = 0;
    static event = function(_e) { glow[_e.button] = 1; };
    static step = function()
    {
        if (frame++ mod 30 == 0) for (var _i = 0; _i < 24; _i++) have[_i] = phone_buttons_get_availability(_i);
        for (var _i = 0; _i < 24; _i++) glow[_i] = phone_buttons_check(_i) ? 1 : max(0, glow[_i] - 0.03);
    };
    static draw = function()
    {
        static _words = ["none", "not now", "maybe", "yes"];
        static _colors = [ #566577, #b08a4a, DEMO_SOFT, DEMO_GOOD];
        demo_text(24, 70, $"Media: {info.media_backend}   Capture: {info.capture_backend}   Pen: {info.pen_backend}", DEMO_SOFT, 1.3);
        var _names = demo_names();
        for (var _i = 0; _i < 24; _i++)
        {
            var _x = 24 + (_i div 8) * 412, _y = 108 + (_i mod 8) * 62;
            demo_box(_x, _y, 396, 54, merge_color(#1f2833, DEMO_HOT, glow[_i] * 0.7));
            demo_text(_x + 16, _y + 14, _names[_i], have[_i] == 0 ? #566577 : DEMO_TEXT, 1.4);
            demo_text(_x + 380, _y + 18, _words[have[_i]], _colors[have[_i]], 1.1, fa_right);
        }
    };
    static clean = function() { for (var _i = 0; _i < 3; _i++) phone_buttons_stop(_i); };
}
