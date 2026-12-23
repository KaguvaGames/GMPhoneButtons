draw_clear(DEMO_BACK);
if (scene != undefined) scene.draw();
var _w = DEMO_W / array_length(names);
for (var _i = 0; _i < array_length(names); _i++)
{
    demo_box(_i * _w + 3, 4, _w - 6, 50, _i == page ? #2f6f8f : #26313d);
    demo_text((_i + 0.5) * _w, 15, names[_i], c_white, 1.6, fa_center);
}
if (page == 4)
{
    var _t = global.gt_state, _n = array_length(_t.lines), _from = max(0, _n - 26);
    demo_text(24, 70, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? DEMO_GOOD : DEMO_BAD, 1.6);
    for (var _i = _from; _i < _n; _i++) demo_text(24, 110 + (_i - _from) * 22, _t.lines[_i]);
    // a person's turn: the steps, big, over the log
    if (_t.part == "pressed by a person" && variable_struct_exists(_t.s, "steps"))
    {
        demo_box(90, 150, DEMO_W - 180, 440, #18324a);
        demo_text(DEMO_W / 2, 175, $"Your turn: {max(0, 300 - (get_timer() - _t.s.since) div 1000000)} s left", DEMO_GOOD, 3, fa_center);
        for (var _i = 0; _i < array_length(_t.s.steps); _i++) demo_text(DEMO_W / 2, 270 + _i * 60, _t.s.steps[_i], c_white, 2.2, fa_center);
        // each needed button: grey until it came, then green with a tick
        var _g = _t.s.got, _gw = (DEMO_W - 240) / max(1, array_length(_g)), _gy = 270 + array_length(_t.s.steps) * 60 + 10;
        for (var _i = 0; _i < array_length(_g); _i++)
            demo_text(120 + (_i + 0.5) * _gw, _gy, (_g[_i][1] ? "[OK] " : "[  ] ") + _g[_i][0], _g[_i][1] ? DEMO_GOOD : DEMO_SOFT, 2.2, fa_center);
        // the last press, big, for 2 s: the person sees at once that it arrived
        if (_t.s.flash_at >= 0 && get_timer() - _t.s.flash_at < 2000000)
        {
            var _k = 1 - (get_timer() - _t.s.flash_at) / 2000000;
            demo_box(DEMO_W / 2 - 330, 600, 660, 90, merge_color(#18324a, #2e8b57, _k));
            demo_text(DEMO_W / 2, 618, "Got it: " + _t.s.flash, c_white, 3, fa_center);
        }
    }
}
else for (var _i = 0; _i < array_length(news); _i++) demo_text(24, 690 - _i * 22, news[_i], merge_color(DEMO_SOFT, DEMO_BACK, _i * 0.25), 1.2);
