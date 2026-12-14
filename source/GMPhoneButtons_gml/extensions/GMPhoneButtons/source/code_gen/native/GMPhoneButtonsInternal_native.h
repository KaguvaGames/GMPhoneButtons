// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class PhoneButtonsError : std::int32_t
    {
        Ok = 0,
        NotSupported = -1,
        InvalidArgument = -2,
        Failed = -3
    };

    enum class PhoneButtonGroup : std::int32_t
    {
        Media = 0,
        Capture = 1,
        Pen = 2
    };

    enum class PhoneButton : std::int32_t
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
    };

    enum class PhoneButtonPhase : std::int32_t
    {
        Click = 0,
        Down = 1,
        Up = 2,
        Cancelled = 3
    };

    enum class PhoneButtonsAvailability : std::int32_t
    {
        NotSupported = 0,
        NotNow = 1,
        Maybe = 2,
        Yes = 3
    };

    enum class PhoneButtonsPenAction : std::int32_t
    {
        Unknown = 0,
        Ignore = 1,
        SwitchEraser = 2,
        SwitchPrevious = 3,
        ShowColors = 4,
        ShowInk = 5,
        ShowPalette = 6,
        RunShortcut = 7
    };

}


namespace gm_structs
{
    struct PhoneButtonsEvent;
    struct PhoneButtonsInfo;
    struct PhoneButtonsPen;

    struct PhoneButtonsEvent
    {
        gm_enums::PhoneButton button;
        gm_enums::PhoneButtonPhase phase;
        bool pressed;
        double time;
        std::string source;
    };

    struct PhoneButtonsInfo
    {
        std::string media_backend;
        std::string capture_backend;
        std::string pen_backend;
        bool headphones;
    };

    struct PhoneButtonsPen
    {
        bool present;
        bool touching;
        double x;
        double y;
        double distance;
        double pressure;
        double tilt;
        double direction;
        double roll;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::PhoneButtonsEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::PhoneButtonsEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.button);
        gm::wire::codec::writeValue(_buf, obj.phase);
        gm::wire::codec::writeValue(_buf, obj.pressed);
        gm::wire::codec::writeValue(_buf, obj.time);
        gm::wire::codec::writeValue(_buf, obj.source);
    }

    template<>
    inline gm_structs::PhoneButtonsEvent readValue<gm_structs::PhoneButtonsEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PhoneButtonsEvent obj;
        obj.button = gm::wire::codec::readValue<gm_enums::PhoneButton>(_buf);
        obj.phase = gm::wire::codec::readValue<gm_enums::PhoneButtonPhase>(_buf);
        obj.pressed = gm::wire::codec::readValue<bool>(_buf);
        obj.time = gm::wire::codec::readValue<double>(_buf);
        obj.source = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::PhoneButtonsInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::PhoneButtonsInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.media_backend);
        gm::wire::codec::writeValue(_buf, obj.capture_backend);
        gm::wire::codec::writeValue(_buf, obj.pen_backend);
        gm::wire::codec::writeValue(_buf, obj.headphones);
    }

    template<>
    inline gm_structs::PhoneButtonsInfo readValue<gm_structs::PhoneButtonsInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PhoneButtonsInfo obj;
        obj.media_backend = gm::wire::codec::readValue<std::string>(_buf);
        obj.capture_backend = gm::wire::codec::readValue<std::string>(_buf);
        obj.pen_backend = gm::wire::codec::readValue<std::string>(_buf);
        obj.headphones = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::PhoneButtonsPen>(gm::byteio::IByteWriter& _buf, const gm_structs::PhoneButtonsPen& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.present);
        gm::wire::codec::writeValue(_buf, obj.touching);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.pressure);
        gm::wire::codec::writeValue(_buf, obj.tilt);
        gm::wire::codec::writeValue(_buf, obj.direction);
        gm::wire::codec::writeValue(_buf, obj.roll);
    }

    template<>
    inline gm_structs::PhoneButtonsPen readValue<gm_structs::PhoneButtonsPen>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PhoneButtonsPen obj;
        obj.present = gm::wire::codec::readValue<bool>(_buf);
        obj.touching = gm::wire::codec::readValue<bool>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.pressure = gm::wire::codec::readValue<double>(_buf);
        obj.tilt = gm::wire::codec::readValue<double>(_buf);
        obj.direction = gm::wire::codec::readValue<double>(_buf);
        obj.roll = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::PhoneButtonsEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::PhoneButtonsInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::PhoneButtonsPen>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

}

std::string phone_buttons_get_version();
std::string phone_buttons_last_error();
gm_structs::PhoneButtonsInfo phone_buttons_get_info();
bool phone_buttons_is_available(std::int32_t button);
std::int32_t phone_buttons_get_availability(std::int32_t button);
void phone_buttons_set_callback(const gm::wire::GMFunction& callback);
void phone_buttons_clear_callback();
std::int32_t phone_buttons_start(std::int32_t group);
std::int32_t phone_buttons_stop(std::int32_t group);
bool phone_buttons_is_started(std::int32_t group);
bool phone_buttons_is_ready(std::int32_t group);
bool phone_buttons_check(std::int32_t button);
double phone_buttons_get_time();
void phone_buttons_set_merge_play(bool merge);
void phone_buttons_set_multi_click(bool multi);
std::int32_t phone_buttons_set_media_info(std::string_view title, std::string_view artist);
gm_structs::PhoneButtonsPen phone_buttons_get_pen();
std::int32_t phone_buttons_get_pen_action(std::int32_t button);
void phone_buttons_shutdown();
std::int32_t phone_buttons_test_device(bool on);
std::int32_t phone_buttons_test_event(std::int32_t button, std::int32_t phase);
std::int32_t phone_buttons_test_set_availability(std::int32_t button, std::int32_t availability);
std::int32_t phone_buttons_test_pen(bool present, double x, double y, double distance, double pressure);
std::int32_t phone_buttons_test_leave();
