/**
 * @function_partial phone_buttons_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial phone_buttons_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial phone_buttons_get_info
 * @returns {Struct.PhoneButtonsInfo}
 * @function_end
 */

/**
 * @function_partial phone_buttons_is_available
 * @param {Real} button
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial phone_buttons_get_availability
 * @param {Real} button
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_set_callback
 * @param {Function} callback
 * @function_end
 */

/**
 * @function_partial phone_buttons_clear_callback
 * @function_end
 */

/**
 * @function_partial phone_buttons_start
 * @param {Real} group
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_stop
 * @param {Real} group
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_is_started
 * @param {Real} group
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial phone_buttons_is_ready
 * @param {Real} group
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial phone_buttons_check
 * @param {Real} button
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial phone_buttons_get_time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_set_merge_play
 * @param {Bool} merge
 * @function_end
 */

/**
 * @function_partial phone_buttons_set_multi_click
 * @param {Bool} multi
 * @function_end
 */

/**
 * @function_partial phone_buttons_set_media_info
 * @param {String} title
 * @param {String} artist
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_get_pen
 * @returns {Struct.PhoneButtonsPen}
 * @function_end
 */

/**
 * @function_partial phone_buttons_get_pen_action
 * @param {Real} button
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_shutdown
 * @function_end
 */

/**
 * @function_partial phone_buttons_test_device
 * @param {Bool} on
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_test_event
 * @param {Real} button
 * @param {Real} phase
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_test_set_availability
 * @param {Real} button
 * @param {Real} availability
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_test_pen
 * @param {Bool} present
 * @param {Real} x
 * @param {Real} y
 * @param {Real} distance
 * @param {Real} pressure
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial phone_buttons_test_leave
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial PhoneButtonsEvent
 * @member {Enum.PhoneButton} button
 * @member {Enum.PhoneButtonPhase} phase
 * @member {Bool} pressed
 * @member {Real} time
 * @member {String} source
 * @struct_end
 */

/**
 * @struct_partial PhoneButtonsInfo
 * @member {String} media_backend
 * @member {String} capture_backend
 * @member {String} pen_backend
 * @member {Bool} headphones
 * @struct_end
 */

/**
 * @struct_partial PhoneButtonsPen
 * @member {Bool} present
 * @member {Bool} touching
 * @member {Real} x
 * @member {Real} y
 * @member {Real} distance
 * @member {Real} pressure
 * @member {Real} tilt
 * @member {Real} direction
 * @member {Real} roll
 * @struct_end
 */

/**
 * @enum_partial PhoneButtonsError
 * @member Ok
 * @member NotSupported
 * @member InvalidArgument
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial PhoneButtonGroup
 * @member Media
 * @member Capture
 * @member Pen
 * @enum_end
 */

/**
 * @enum_partial PhoneButton
 * @member PlayPause
 * @member Play
 * @member Pause
 * @member Stop
 * @member Next
 * @member Previous
 * @member SeekForward
 * @member SeekBackward
 * @member Capture
 * @member CaptureSecond
 * @member PenButton
 * @member PenButton2
 * @member PenEraser
 * @member PenDoubleTap
 * @member PenSqueeze
 * @member PenHover
 * @member PenAirClick
 * @member PenAirDoubleClick
 * @member PenAirLeft
 * @member PenAirRight
 * @member PenAirUp
 * @member PenAirDown
 * @member PenAirCircleRight
 * @member PenAirCircleLeft
 * @enum_end
 */

/**
 * @enum_partial PhoneButtonPhase
 * @member Click
 * @member Down
 * @member Up
 * @member Cancelled
 * @enum_end
 */

/**
 * @enum_partial PhoneButtonsAvailability
 * @member NotSupported
 * @member NotNow
 * @member Maybe
 * @member Yes
 * @enum_end
 */

/**
 * @enum_partial PhoneButtonsPenAction
 * @member Unknown
 * @member Ignore
 * @member SwitchEraser
 * @member SwitchPrevious
 * @member ShowColors
 * @member ShowInk
 * @member ShowPalette
 * @member RunShortcut
 * @enum_end
 */

