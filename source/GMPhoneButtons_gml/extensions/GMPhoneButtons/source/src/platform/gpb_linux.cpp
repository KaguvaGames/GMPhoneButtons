// Linux: MPRIS on the session D-Bus (org.mpris.MediaPlayer2). GNOME, KDE and others send the media keys and the buttons of Bluetooth
// headphones to the player that was active last. GIO (part of GLib) is loaded while the game runs: nothing to link.
#include "../core/gpb_core.h"
#include <atomic>
#include <cctype>
#include <cstring>
#include <dlfcn.h>
#include <unistd.h>

namespace gpb {
namespace {

typedef struct { unsigned domain; int code; char* message; } GError;
typedef void GDBusConnection, GVariant, GVariantBuilder, GMainContext, GDBusMethodInvocation, GDBusInterfaceInfo;
typedef struct { int refs; char* path; GDBusInterfaceInfo** interfaces; void** nodes; void** annotations; } GDBusNodeInfo;
typedef struct {
    void (*method_call)(GDBusConnection*, const char*, const char*, const char*, const char*, GVariant*, GDBusMethodInvocation*, void*);
    GVariant* (*get_property)(GDBusConnection*, const char*, const char*, const char*, const char*, GError**, void*);
    int (*set_property)(GDBusConnection*, const char*, const char*, const char*, const char*, GVariant*, GError**, void*);
    void* padding[8];
} GDBusInterfaceVTable;
typedef void (*NameCb)(GDBusConnection*, const char*, void*);

#define GPB_GIO(X) \
    X(GDBusConnection*, g_bus_get_sync, (int, void*, GError**)) \
    X(GDBusNodeInfo*, g_dbus_node_info_new_for_xml, (const char*, GError**)) \
    X(unsigned, g_dbus_connection_register_object, (GDBusConnection*, const char*, GDBusInterfaceInfo*, const GDBusInterfaceVTable*, void*, void*, GError**)) \
    X(int, g_dbus_connection_unregister_object, (GDBusConnection*, unsigned)) \
    X(int, g_dbus_connection_emit_signal, (GDBusConnection*, const char*, const char*, const char*, const char*, GVariant*, GError**)) \
    X(unsigned, g_bus_own_name_on_connection, (GDBusConnection*, const char*, int, NameCb, NameCb, void*, void*)) \
    X(void, g_bus_unown_name, (unsigned)) \
    X(void, g_dbus_method_invocation_return_value, (GDBusMethodInvocation*, GVariant*)) \
    X(GVariant*, g_variant_new, (const char*, ...)) \
    X(GVariant*, g_variant_new_string, (const char*)) \
    X(GVariant*, g_variant_new_boolean, (int)) \
    X(GVariant*, g_variant_new_strv, (const char* const*, long)) \
    X(GVariantBuilder*, g_variant_builder_new, (const void*)) \
    X(void, g_variant_builder_add, (GVariantBuilder*, const char*, ...)) \
    X(GVariant*, g_variant_builder_end, (GVariantBuilder*)) \
    X(void, g_variant_builder_unref, (GVariantBuilder*)) \
    X(GMainContext*, g_main_context_new, ()) \
    X(void, g_main_context_push_thread_default, (GMainContext*)) \
    X(void, g_main_context_pop_thread_default, (GMainContext*)) \
    X(int, g_main_context_iteration, (GMainContext*, int)) \
    X(void, g_main_context_wakeup, (GMainContext*)) \
    X(void, g_main_context_unref, (GMainContext*)) \
    X(void, g_error_free, (GError*))

struct Gio {
#define X(ret, name, args) ret (*name) args = nullptr;
    GPB_GIO(X)
#undef X
    bool ok = false;
    Gio() {
        void* lib = dlopen("libgio-2.0.so.0", RTLD_NOW | RTLD_LOCAL);
        if (!lib) return;
        ok = true;
#define X(ret, name, args) name = reinterpret_cast<ret(*) args>(dlsym(lib, #name)); ok = ok && name;
        GPB_GIO(X)
#undef X
    }
};
Gio& gio() { static Gio g; return g; }

const char kXml[] =
    "<node><interface name='org.mpris.MediaPlayer2'><method name='Raise'/><method name='Quit'/>"
    "<property name='CanQuit' type='b' access='read'/><property name='CanRaise' type='b' access='read'/><property name='HasTrackList' type='b' access='read'/>"
    "<property name='Identity' type='s' access='read'/><property name='SupportedUriSchemes' type='as' access='read'/><property name='SupportedMimeTypes' type='as' access='read'/></interface>"
    "<interface name='org.mpris.MediaPlayer2.Player'><method name='Next'/><method name='Previous'/><method name='Pause'/><method name='PlayPause'/><method name='Stop'/><method name='Play'/>"
    "<method name='Seek'><arg direction='in' name='Offset' type='x'/></method>"
    "<property name='PlaybackStatus' type='s' access='read'/><property name='Metadata' type='a{sv}' access='read'/>"
    "<property name='CanGoNext' type='b' access='read'/><property name='CanGoPrevious' type='b' access='read'/><property name='CanPlay' type='b' access='read'/>"
    "<property name='CanPause' type='b' access='read'/><property name='CanSeek' type='b' access='read'/><property name='CanControl' type='b' access='read'/>"
    "<property name='Rate' type='d' access='read'/><property name='MinimumRate' type='d' access='read'/><property name='MaximumRate' type='d' access='read'/>"
    "<property name='Volume' type='d' access='read'/><property name='Position' type='x' access='read'/></interface></node>";
const char kPath[] = "/org/mpris/MediaPlayer2";

std::mutex g_lock; // the two names
std::string g_title, g_artist;
std::atomic<bool> g_named{false};

std::string game_name() {
    char buf[4096];
    const ssize_t n = readlink("/proc/self/exe", buf, sizeof buf);
    const std::string p(buf, n > 0 ? static_cast<size_t>(n) : 0);
    const std::string s = p.substr(p.find_last_of('/') + 1);
    return s.empty() ? "Game" : s;
}
std::string title() {
    std::lock_guard<std::mutex> g(g_lock);
    return g_title.empty() ? game_name() : g_title;
}
GVariant* metadata() {
    Gio& g = gio();
    GVariantBuilder* b = g.g_variant_builder_new("a{sv}");
    g.g_variant_builder_add(b, "{sv}", "mpris:trackid", g.g_variant_new("o", "/org/mpris/MediaPlayer2/game"));
    g.g_variant_builder_add(b, "{sv}", "xesam:title", g.g_variant_new_string(title().c_str()));
    std::string artist;
    {
        std::lock_guard<std::mutex> l(g_lock);
        artist = g_artist;
    }
    const char* list[] = {artist.c_str(), nullptr};
    g.g_variant_builder_add(b, "{sv}", "xesam:artist", g.g_variant_new_strv(list, -1));
    GVariant* v = g.g_variant_builder_end(b);
    g.g_variant_builder_unref(b);
    return v;
}
void on_method(GDBusConnection*, const char*, const char*, const char*, const char* name, GVariant*, GDBusMethodInvocation* call, void*) {
    static const struct { const char* name; int button; } all[] = {{"PlayPause", PlayPause}, {"Play", Play}, {"Pause", Pause}, {"Stop", Stop}, {"Next", Next}, {"Previous", Previous}};
    for (const auto& a : all)
        if (!std::strcmp(name, a.name)) Engine::get().feed(a.button, Click, "");
    gio().g_dbus_method_invocation_return_value(call, nullptr);
}
GVariant* on_get(GDBusConnection*, const char*, const char*, const char*, const char* name, GError**, void*) {
    Gio& g = gio();
    const std::string n = name;
    if (n == "Identity") return g.g_variant_new_string(title().c_str());
    if (n == "PlaybackStatus") return g.g_variant_new_string("Playing");
    if (n == "Metadata") return metadata();
    if (n == "SupportedUriSchemes" || n == "SupportedMimeTypes") { const char* none[] = {nullptr}; return g.g_variant_new_strv(none, -1); }
    if (n == "Rate" || n == "MinimumRate" || n == "MaximumRate" || n == "Volume") return g.g_variant_new("d", 1.0);
    if (n == "Position") return g.g_variant_new("x", 0LL);
    return g.g_variant_new_boolean(n == "CanGoNext" || n == "CanGoPrevious" || n == "CanPlay" || n == "CanPause" || n == "CanControl");
}

struct LinuxDevice : Device {
    GDBusConnection* bus = nullptr;
    GMainContext* context = nullptr;
    std::thread th;
    std::atomic<bool> quit{false}, news{false};

    std::string backend(Group g) override { return g == Media ? "MPRIS" : "none"; }
    Availability available(int b) override {
        if (group_of(b) != Media || !gio().ok) return Never;
        return b == SeekForward || b == SeekBackward ? Never : Maybe; // MPRIS has no such buttons
    }
    bool ready(Group g) override { return g == Media && g_named; }
    void media_info(const std::string& t, const std::string& a) override {
        {
            std::lock_guard<std::mutex> g(g_lock);
            g_title = t;
            g_artist = a;
        }
        news = true;
        if (context) gio().g_main_context_wakeup(context);
    }
    Result start(Group g) override {
        if (g != Media) return {NotSupported, "Linux has no such buttons"};
        Gio& f = gio();
        if (!f.ok) return {NotSupported, "GLib (libgio-2.0.so.0) is not installed"};
        if (!bus) {
            GError* e = nullptr;
            bus = f.g_bus_get_sync(2, nullptr, &e); // the session bus
            if (!bus) {
                const std::string why = e && e->message ? e->message : "no session bus";
                if (e) f.g_error_free(e);
                return {Failed, "D-Bus: " + why};
            }
        }
        context = f.g_main_context_new();
        quit = false;
        th = std::thread([this] { run(); });
        return {};
    }
    void run() {
        Gio& f = gio();
        f.g_main_context_push_thread_default(context);
        static const GDBusInterfaceVTable table = {on_method, on_get, nullptr, {}};
        GDBusNodeInfo* info = f.g_dbus_node_info_new_for_xml(kXml, nullptr);
        unsigned ids[2] = {};
        for (int i = 0; i < 2; ++i) ids[i] = f.g_dbus_connection_register_object(bus, kPath, info->interfaces[i], &table, nullptr, nullptr, nullptr);
        std::string name = "org.mpris.MediaPlayer2.";
        for (char c : game_name()) name += std::isalnum(static_cast<unsigned char>(c)) ? c : '_';
        name += ".instance" + std::to_string(getpid());
        const unsigned own = f.g_bus_own_name_on_connection(bus, name.c_str(), 0, [](GDBusConnection*, const char*, void*) { g_named = true; },
                                                            [](GDBusConnection*, const char*, void*) { g_named = false; }, nullptr, nullptr);
        news = true; // desktops look at the player that changed last
        while (!quit) {
            if (g_named && news.exchange(false)) {
                GVariantBuilder* b = f.g_variant_builder_new("a{sv}");
                f.g_variant_builder_add(b, "{sv}", "PlaybackStatus", f.g_variant_new_string("Playing"));
                f.g_variant_builder_add(b, "{sv}", "Metadata", metadata());
                GVariant* changed = f.g_variant_builder_end(b);
                f.g_variant_builder_unref(b);
                const char* none[] = {nullptr};
                f.g_dbus_connection_emit_signal(bus, nullptr, kPath, "org.freedesktop.DBus.Properties", "PropertiesChanged",
                                                f.g_variant_new("(s@a{sv}@as)", "org.mpris.MediaPlayer2.Player", changed, f.g_variant_new_strv(none, -1)), nullptr);
            }
            f.g_main_context_iteration(context, 1);
        }
        f.g_bus_unown_name(own);
        for (unsigned id : ids) if (id) f.g_dbus_connection_unregister_object(bus, id);
        while (f.g_main_context_iteration(context, 0)) {}
        f.g_main_context_pop_thread_default(context);
        g_named = false;
    }
    void stop(Group g) override {
        if (g != Media || !th.joinable()) return;
        quit = true;
        gio().g_main_context_wakeup(context);
        th.join();
        gio().g_main_context_unref(context);
        context = nullptr;
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<LinuxDevice>(); }
} // namespace gpb
