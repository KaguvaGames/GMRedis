// Phone builds (the Autotest configuration) start the phone self-test by themselves
#macro GMREDIS_PHONE_TEST false
#macro Autotest:GMREDIS_PHONE_TEST true

// Redis demo: settings, a small immediate-mode UI (Draw GUI only) and the step runner that the autotest uses.
//
// Server: GMREDIS_HOST / GMREDIS_PORT / GMREDIS_PASSWORD environment variables, else 127.0.0.1:6379 with no password.
// Every key the demo writes starts with "gmext:" and is deleted when its page closes.

#macro RD_COL_PANEL   make_colour_rgb(36, 40, 50)
#macro RD_COL_BTN     make_colour_rgb(52, 58, 72)
#macro RD_COL_BTN_HOT make_colour_rgb(70, 80, 100)
#macro RD_COL_ACCENT  make_colour_rgb(220, 56, 44)
#macro RD_COL_TEXT    make_colour_rgb(230, 232, 238)
#macro RD_COL_DIM     make_colour_rgb(140, 146, 160)
#macro RD_COL_OK      make_colour_rgb(90, 210, 120)
#macro RD_COL_BAD     make_colour_rgb(255, 90, 80)

function rd_settings_load()
{
    var _h = environment_get_variable("GMREDIS_HOST");
    var _p = environment_get_variable("GMREDIS_PORT");
    global.rd_host = (_h != "") ? _h : "127.0.0.1";
    global.rd_port = (_p != "") ? real(_p) : 6379;
    global.rd_password = environment_get_variable("GMREDIS_PASSWORD");
}

/// RedisOptions for the demo server (its password, if any), plus the fields in `_extra`
function rd_options(_extra = undefined)
{
    var _o = new RedisOptions();
    if (global.rd_password != "") _o.password = global.rd_password;
    if (is_struct(_extra))
    {
        var _names = variable_struct_get_names(_extra);
        for (var _i = 0; _i < array_length(_names); _i++) variable_struct_set(_o, _names[_i], variable_struct_get(_extra, _names[_i]));
    }
    return _o;
}

/// Connects to the demo server with its password; 0 on failure (the reason: redis_connect_last_error())
function rd_connect(_extra = undefined)
{
    return redis_connect_ex(global.rd_host, global.rd_port, rd_options(_extra));
}

/// Short text for a reply value (arrays on one line)
function rd_show(_v)
{
    if (is_undefined(_v)) return "(nil)";
    if (is_array(_v))
    {
        var _s = "[";
        for (var _i = 0; _i < array_length(_v); _i++) _s += (_i ? ", " : "") + rd_show(_v[_i]);
        return _s + "]";
    }
    if (is_string(_v)) return "\"" + (string_length(_v) > 60 ? string_copy(_v, 1, 60) + "..." : _v) + "\"";
    return string(_v);
}

function rd_show_result(_r)
{
    return _r.ok ? rd_show(_r.value) : "ERROR " + _r.err;
}

// ---------------------------------------------------------------------------------------------------------------------
// Log and checks
// ---------------------------------------------------------------------------------------------------------------------

/// Appends a line to the page's log (shown on screen) and, in the autotest, to <save folder>/autotest_log.txt
function rd_log(_line, _col = RD_COL_TEXT)
{
    array_push(global.rd_page_log, { text: _line, col: _col });
    if (array_length(global.rd_page_log) > 22) array_delete(global.rd_page_log, 0, 1);
    show_debug_message("[Redis demo] " + _line);
    if (global.rd_autotest)
    {
        var _f = file_text_open_append(game_save_id + "redis_autotest_log.txt");
        file_text_write_string(_f, _line);
        file_text_writeln(_f);
        file_text_close(_f);
    }
}

/// A check: logs PASS / FAIL and counts it. Returns the condition.
function rd_check(_name, _cond, _detail = "")
{
    _cond = bool(_cond);
    if (_cond) global.rd_pass++; else global.rd_fail++;
    rd_log((_cond ? "PASS " : "FAIL ") + room_get_name(room) + ": " + _name + (_detail != "" ? "  (" + _detail + ")" : ""), _cond ? RD_COL_OK : RD_COL_BAD);
    return _cond;
}

// ---------------------------------------------------------------------------------------------------------------------
// Step runner: each demo page lists its scenario as steps. A step is a function(frames) that returns true when it
// is finished (frames: how many frames the step has been running). The autotest plays every step by itself; the
// "Run all" button does the same by hand. A step that returns nothing is finished at once.
// ---------------------------------------------------------------------------------------------------------------------

function RdSteps(_owner, _steps) constructor
{
    steps = [];
    for (var _i = 0; _i < array_length(_steps); _i++) steps[_i] = method(_owner, _steps[_i]);
    index = -1;
    frames = 0;
    finished = false;

    static start = function() { index = 0; frames = 0; finished = false; };
    static running = function() { return index >= 0 && !finished; };
    static update = function()
    {
        if (!running()) return;
        if (index >= array_length(steps)) { finished = true; return; }
        var _done = steps[index](frames);
        frames++;
        if (is_undefined(_done) || _done) { index++; frames = 0; }
        if (frames > 60 * 60) { rd_check("step " + string(index) + " finished in 60 s", false); index++; frames = 0; }
        if (index >= array_length(steps)) finished = true;
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// UI
// ---------------------------------------------------------------------------------------------------------------------

function rd_ui_text(_x, _y, _text, _col = RD_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function rd_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(RD_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted.
function rd_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? RD_COL_ACCENT : (_hot ? RD_COL_BTN_HOT : RD_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    rd_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, RD_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A column of buttons from [label, function] pairs, at (x, y). Returns the bottom y.
function rd_ui_buttons(_x, _y, _w, _list)
{
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        if (rd_ui_button(_x, _y, _w, 36, _list[_i][0])) _list[_i][1]();
        _y += 44;
    }
    return _y;
}

/// Title, help line and the page log (right panel)
function rd_draw_page(_title, _help)
{
    var _w = display_get_gui_width();
    rd_ui_text(24, 14, _title, RD_COL_ACCENT);
    rd_ui_text(24, 38, _help, RD_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = _w - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        rd_ui_text(_bx + 91, 14, "Back to menu", RD_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_rd_menu);
    }
    else rd_ui_text(_w - 24, 14, "ESC: back to the menu", RD_COL_DIM, fa_right);

    var _px = 400, _py = 80;
    rd_ui_panel(_px, _py, _w - _px - 24, 560);
    var _y = _py + 10;
    for (var _i = 0; _i < array_length(global.rd_page_log); _i++)
    {
        var _l = global.rd_page_log[_i];
        rd_ui_text(_px + 12, _y, string_copy(_l.text, 1, 100), _l.col);
        _y += 24;
    }
}

/// Subscribers the server counts on a channel (PUBSUB NUMSUB), -1 on error
function rd_numsub(_client, _channel)
{
    var _r = redis_command(_client, ["PUBSUB", "NUMSUB", _channel]);
    return (_r.ok && is_array(_r.value) && array_length(_r.value) == 2) ? _r.value[1] : -1;
}

/// Key cleanup for a page: deletes the keys (array of names) on a fresh connection
function rd_cleanup_keys(_keys)
{
    var _c = rd_connect();
    if (_c == 0) return;
    var _args = ["DEL"];
    for (var _i = 0; _i < array_length(_keys); _i++) array_push(_args, _keys[_i]);
    if (array_length(_args) > 1) redis_command(_c, _args);
    redis_disconnect(_c);
}
