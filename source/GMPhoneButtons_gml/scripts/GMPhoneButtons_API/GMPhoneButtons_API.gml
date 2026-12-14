// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum PhoneButtonsError
{
    Ok = 0,
    NotSupported = -1,
    InvalidArgument = -2,
    Failed = -3
}

enum PhoneButtonGroup
{
    Media = 0,
    Capture = 1,
    Pen = 2
}

enum PhoneButton
{
    PlayPause = 0,
    Play = 1,
    Pause = 2,
    Stop = 3,
    Next = 4,
    Previous = 5,
    SeekForward = 6,
    SeekBackward = 7,
    Capture = 8,
    CaptureSecond = 9,
    PenButton = 10,
    PenButton2 = 11,
    PenEraser = 12,
    PenDoubleTap = 13,
    PenSqueeze = 14,
    PenHover = 15,
    PenAirClick = 16,
    PenAirDoubleClick = 17,
    PenAirLeft = 18,
    PenAirRight = 19,
    PenAirUp = 20,
    PenAirDown = 21,
    PenAirCircleRight = 22,
    PenAirCircleLeft = 23
}

enum PhoneButtonPhase
{
    Click = 0,
    Down = 1,
    Up = 2,
    Cancelled = 3
}

enum PhoneButtonsAvailability
{
    NotSupported = 0,
    NotNow = 1,
    Maybe = 2,
    Yes = 3
}

enum PhoneButtonsPenAction
{
    Unknown = 0,
    Ignore = 1,
    SwitchEraser = 2,
    SwitchPrevious = 3,
    ShowColors = 4,
    ShowInk = 5,
    ShowPalette = 6,
    RunShortcut = 7
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.PhoneButtonsEvent}
 */
function PhoneButtonsEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3926187516;

    self.button = undefined;
    self.phase = undefined;
    self.pressed = undefined;
    self.time = undefined;
    self.source = undefined;

}

/**
 * @returns {Struct.PhoneButtonsInfo}
 */
function PhoneButtonsInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 827587096;

    self.media_backend = undefined;
    self.capture_backend = undefined;
    self.pen_backend = undefined;
    self.headphones = undefined;

}

/**
 * @returns {Struct.PhoneButtonsPen}
 */
function PhoneButtonsPen() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2099856207;

    self.present = undefined;
    self.touching = undefined;
    self.x = undefined;
    self.y = undefined;
    self.distance = undefined;
    self.pressure = undefined;
    self.tilt = undefined;
    self.direction = undefined;
    self.roll = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __PhoneButtonsEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PhoneButtonsEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PhoneButtonsEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: button, type: enum PhoneButton

        if (!is_numeric(self.button)) show_error($"{_where} :: self.button expected number", true);
        buffer_write(_buffer, buffer_s32, self.button);

        // field: phase, type: enum PhoneButtonPhase

        if (!is_numeric(self.phase)) show_error($"{_where} :: self.phase expected number", true);
        buffer_write(_buffer, buffer_s32, self.phase);

        // field: pressed, type: Bool
        if (!is_bool(self.pressed)) show_error($"{_where} :: self.pressed expected bool", true);
        buffer_write(_buffer, buffer_bool, self.pressed);

        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

        // field: source, type: String
        if (!is_string(self.source)) show_error($"{_where} :: self.source expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.source));
        buffer_write(_buffer, buffer_string, self.source);

    }
}

/**
 * @func __PhoneButtonsEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PhoneButtonsEvent}
 * @ignore
 */
function __PhoneButtonsEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PhoneButtonsEvent();
    with (_inst)
    {
        // field: button, type: enum PhoneButton
        self.button = buffer_read(_buffer, buffer_s32);

        // field: phase, type: enum PhoneButtonPhase
        self.phase = buffer_read(_buffer, buffer_s32);

        // field: pressed, type: Bool
        self.pressed = bool(buffer_read(_buffer, buffer_bool));

        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

        // field: source, type: String
        buffer_read(_buffer, buffer_u32);
        self.source = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __PhoneButtonsInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PhoneButtonsInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PhoneButtonsInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: media_backend, type: String
        if (!is_string(self.media_backend)) show_error($"{_where} :: self.media_backend expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.media_backend));
        buffer_write(_buffer, buffer_string, self.media_backend);

        // field: capture_backend, type: String
        if (!is_string(self.capture_backend)) show_error($"{_where} :: self.capture_backend expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.capture_backend));
        buffer_write(_buffer, buffer_string, self.capture_backend);

        // field: pen_backend, type: String
        if (!is_string(self.pen_backend)) show_error($"{_where} :: self.pen_backend expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.pen_backend));
        buffer_write(_buffer, buffer_string, self.pen_backend);

        // field: headphones, type: Bool
        if (!is_bool(self.headphones)) show_error($"{_where} :: self.headphones expected bool", true);
        buffer_write(_buffer, buffer_bool, self.headphones);

    }
}

/**
 * @func __PhoneButtonsInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PhoneButtonsInfo}
 * @ignore
 */
function __PhoneButtonsInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PhoneButtonsInfo();
    with (_inst)
    {
        // field: media_backend, type: String
        buffer_read(_buffer, buffer_u32);
        self.media_backend = buffer_read(_buffer, buffer_string);

        // field: capture_backend, type: String
        buffer_read(_buffer, buffer_u32);
        self.capture_backend = buffer_read(_buffer, buffer_string);

        // field: pen_backend, type: String
        buffer_read(_buffer, buffer_u32);
        self.pen_backend = buffer_read(_buffer, buffer_string);

        // field: headphones, type: Bool
        self.headphones = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __PhoneButtonsPen_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PhoneButtonsPen} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PhoneButtonsPen_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: present, type: Bool
        if (!is_bool(self.present)) show_error($"{_where} :: self.present expected bool", true);
        buffer_write(_buffer, buffer_bool, self.present);

        // field: touching, type: Bool
        if (!is_bool(self.touching)) show_error($"{_where} :: self.touching expected bool", true);
        buffer_write(_buffer, buffer_bool, self.touching);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: pressure, type: Float64
        if (!is_numeric(self.pressure)) show_error($"{_where} :: self.pressure expected number", true);
        buffer_write(_buffer, buffer_f64, self.pressure);

        // field: tilt, type: Float64
        if (!is_numeric(self.tilt)) show_error($"{_where} :: self.tilt expected number", true);
        buffer_write(_buffer, buffer_f64, self.tilt);

        // field: direction, type: Float64
        if (!is_numeric(self.direction)) show_error($"{_where} :: self.direction expected number", true);
        buffer_write(_buffer, buffer_f64, self.direction);

        // field: roll, type: Float64
        if (!is_numeric(self.roll)) show_error($"{_where} :: self.roll expected number", true);
        buffer_write(_buffer, buffer_f64, self.roll);

    }
}

/**
 * @func __PhoneButtonsPen_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PhoneButtonsPen}
 * @ignore
 */
function __PhoneButtonsPen_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PhoneButtonsPen();
    with (_inst)
    {
        // field: present, type: Bool
        self.present = bool(buffer_read(_buffer, buffer_bool));

        // field: touching, type: Bool
        self.touching = bool(buffer_read(_buffer, buffer_bool));

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: pressure, type: Float64
        self.pressure = buffer_read(_buffer, buffer_f64);

        // field: tilt, type: Float64
        self.tilt = buffer_read(_buffer, buffer_f64);

        // field: direction, type: Float64
        self.direction = buffer_read(_buffer, buffer_f64);

        // field: roll, type: Float64
        self.roll = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function phone_buttons_get_version (no wrapper is required)


// Skipping function phone_buttons_last_error (no wrapper is required)


/**
 * @returns {Struct.PhoneButtonsInfo}
 */
function phone_buttons_get_info()
{
    var __available__ = __GMPhoneButtons_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __phone_buttons_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __PhoneButtonsInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function phone_buttons_is_available (no wrapper is required)


// Skipping function phone_buttons_get_availability (no wrapper is required)


/**
 * @param {Function} _callback
 */
function phone_buttons_set_callback(_callback)
{
    var __available__ = __GMPhoneButtons_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMPhoneButtons_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __phone_buttons_set_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function phone_buttons_clear_callback (no wrapper is required)


// Skipping function phone_buttons_start (no wrapper is required)


// Skipping function phone_buttons_stop (no wrapper is required)


// Skipping function phone_buttons_is_started (no wrapper is required)


// Skipping function phone_buttons_is_ready (no wrapper is required)


// Skipping function phone_buttons_check (no wrapper is required)


// Skipping function phone_buttons_get_time (no wrapper is required)


// Skipping function phone_buttons_set_merge_play (no wrapper is required)


// Skipping function phone_buttons_set_multi_click (no wrapper is required)


// Skipping function phone_buttons_set_media_info (no wrapper is required)


/**
 * @returns {Struct.PhoneButtonsPen}
 */
function phone_buttons_get_pen()
{
    var __available__ = __GMPhoneButtons_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __phone_buttons_get_pen(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __PhoneButtonsPen_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function phone_buttons_get_pen_action (no wrapper is required)


// Skipping function phone_buttons_shutdown (no wrapper is required)


// Skipping function phone_buttons_test_device (no wrapper is required)


// Skipping function phone_buttons_test_event (no wrapper is required)


// Skipping function phone_buttons_test_set_availability (no wrapper is required)


// Skipping function phone_buttons_test_pen (no wrapper is required)


// Skipping function phone_buttons_test_leave (no wrapper is required)


/// @ignore
function __GMPhoneButtons_get_decoders()
{
    static __decoders__ = [
        __PhoneButtonsEvent_decode,
        __PhoneButtonsInfo_decode,
        __PhoneButtonsPen_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMPhoneButtons_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMPhoneButtons_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMPhoneButtons_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMPhoneButtons_is_available()
{
    static __available__ = extension_exists("GMPhoneButtons");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export PhoneButtonsError, PhoneButtonGroup, PhoneButton, PhoneButtonPhase, PhoneButtonsAvailability, PhoneButtonsPenAction, PhoneButtonsEvent, PhoneButtonsInfo, PhoneButtonsPen, phone_buttons_get_info, phone_buttons_set_callback, phone_buttons_get_pen
