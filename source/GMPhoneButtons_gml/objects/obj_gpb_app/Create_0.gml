/// The demo's controller: shows one page at a time, and runs the autotest
names = ["Night runner", "Birds", "Fireflies", "Buttons", "Tests"];
page = -1;
scene = undefined;
news = []; // the last events, for the lower left corner
draw_set_font(-1);
draw_set_circle_precision(48);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMPHONEBUTTONS_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every page,
// then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMPHONEBUTTONS_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [4, 0, 1, 2, 3];
turn = -1;
frames = 0;
shot = "";

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    news = [];
    if (_page != 4)
    {
        phone_buttons_test_device(false);
        phone_buttons_set_callback(function(_event)
        {
            static _phases = ["click", "down", "up", "cancelled"];
            array_insert(news, 0, $"{demo_names()[_event.button]}: {_phases[_event.phase]} ({_event.source})");
            if (array_length(news) > 3) array_pop(news);
            if (scene != undefined) scene.event(_event);
        });
    }
    switch (_page)
    {
        case 0: scene = new DemoRunner(); break;
        case 1: scene = new DemoPhoto(); break;
        case 2: scene = new DemoPen(); break;
        case 3: scene = new DemoList(); break;
        case 4: gt_start(); break;
    }
};

write_log = function(_text)
{
    if (os_browser != browser_not_a_browser) return;
    var _f = file_text_open_write("gmphonebuttons_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
};
if (autotest)
{
    exception_unhandled_handler(function(_e)
    {
        show_debug_message($"GPB: exception {_e.longMessage}");
        var _text = "";
        if (variable_global_exists("gt_state")) for (var _i = 0; _i < array_length(global.gt_state.lines); _i++) _text += global.gt_state.lines[_i] + "\n";
        write_log($"{_text}{_e.longMessage}\nRESULT=FAIL\n");
        return 1;
    });
}
else open_page(0);
