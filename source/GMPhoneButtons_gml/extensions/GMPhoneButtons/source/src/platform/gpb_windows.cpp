// Windows: the System Media Transport Controls (Windows 10 and later). They get the media keys of keyboards and the buttons
// of Bluetooth headphones. No pens or volume buttons here.
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <combaseapi.h>
#include <systemmediatransportcontrolsinterop.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Media.h>
#include "../core/gpb_core.h"

namespace wm = winrt::Windows::Media;

namespace gpb {
namespace {

HWND game_window() {
    struct Found { HWND w = nullptr; LONG size = 0; } f;
    EnumWindows([](HWND w, LPARAM p) -> BOOL {
        DWORD pid = 0;
        GetWindowThreadProcessId(w, &pid);
        RECT r{};
        if (pid != GetCurrentProcessId() || !IsWindowVisible(w) || GetWindow(w, GW_OWNER) || !GetClientRect(w, &r)) return TRUE;
        Found& f = *reinterpret_cast<Found*>(p);
        if (r.right * r.bottom > f.size) f = {w, r.right * r.bottom};
        return TRUE;
    }, reinterpret_cast<LPARAM>(&f));
    return f.w;
}

struct WindowsDevice : Device {
    wm::SystemMediaTransportControls controls{nullptr};
    winrt::event_token token{};
    bool on = false;
    std::wstring title, artist;

    std::string backend(Group g) override { return g == Media ? "Windows media controls" : "none"; }
    Availability available(int b) override { return group_of(b) == Media ? Maybe : Never; } // Windows doesn't tell what is connected
    bool ready(Group g) override { return g == Media && on; }

    static std::wstring wide(const std::string& s) {
        std::wstring w(static_cast<size_t>(MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), nullptr, 0)), L'\0');
        MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), w.data(), static_cast<int>(w.size()));
        return w;
    }
    void show() {
        std::wstring name = title;
        if (name.empty()) {
            wchar_t text[256] = L"";
            GetWindowTextW(game_window(), text, 256);
            name = *text ? text : L"Game";
        }
        auto d = controls.DisplayUpdater();
        d.Type(wm::MediaPlaybackType::Music);
        d.MusicProperties().Title(name);
        d.MusicProperties().Artist(artist);
        d.Update();
    }
    void media_info(const std::string& t, const std::string& a) override {
        title = wide(t);
        artist = wide(a);
        if (!on) return;
        try { show(); } catch (const winrt::hresult_error&) { /* only a picture of it */ }
    }
    Result start(Group g) override {
        if (g != Media) return {NotSupported, "Windows has no such buttons"};
        try {
            if (!controls) {
                HWND w = game_window();
                if (!w) return {Failed, "the game has no window yet"};
                CO_MTA_USAGE_COOKIE cookie;
                CoIncrementMTAUsage(&cookie);
                auto interop = winrt::get_activation_factory<wm::SystemMediaTransportControls, ISystemMediaTransportControlsInterop>();
                winrt::check_hresult(interop->GetForWindow(w, winrt::guid_of<wm::ISystemMediaTransportControls>(), winrt::put_abi(controls)));
            }
            token = controls.ButtonPressed([](const auto&, const wm::SystemMediaTransportControlsButtonPressedEventArgs& e) {
                using B = wm::SystemMediaTransportControlsButton;
                int b = -1;
                switch (e.Button()) {
                    case B::Play: b = Play; break;
                    case B::Pause: b = Pause; break;
                    case B::Stop: b = Stop; break;
                    case B::Next: b = Next; break;
                    case B::Previous: b = Previous; break;
                    case B::FastForward: b = SeekForward; break;
                    case B::Rewind: b = SeekBackward; break;
                    default: return;
                }
                Engine::get().feed(b, Click, "");
            });
            controls.IsPlayEnabled(true);
            controls.IsPauseEnabled(true);
            controls.IsStopEnabled(true);
            controls.IsNextEnabled(true);
            controls.IsPreviousEnabled(true);
            controls.IsFastForwardEnabled(true);
            controls.IsRewindEnabled(true);
            controls.IsEnabled(true);
            controls.PlaybackStatus(wm::MediaPlaybackStatus::Playing);
            on = true;
            show();
            return {};
        } catch (const winrt::hresult_error& e) {
            on = false;
            return {Failed, "Windows media controls: " + winrt::to_string(e.message())};
        }
    }
    void stop(Group g) override {
        if (g != Media || !on) return;
        on = false;
        try {
            controls.ButtonPressed(token);
            controls.PlaybackStatus(wm::MediaPlaybackStatus::Closed);
            controls.DisplayUpdater().ClearAll();
            controls.DisplayUpdater().Update();
            controls.IsEnabled(false);
        } catch (const winrt::hresult_error&) { /* Windows is closing down */ }
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<WindowsDevice>(); }
} // namespace gpb
