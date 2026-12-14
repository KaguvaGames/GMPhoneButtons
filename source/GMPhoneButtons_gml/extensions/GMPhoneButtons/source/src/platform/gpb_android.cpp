// Android: AndroidSource/Java/GMPhoneButtonsInput.java hears the keys, the media session and the pen
#include "../core/gpb_core.h"
#include <jni.h>

namespace gpb {
namespace {

JavaVM* g_vm = nullptr;
jclass g_class = nullptr;

JNIEnv* env() {
    if (!g_vm) return nullptr;
    JNIEnv* e = nullptr;
    if (g_vm->GetEnv(reinterpret_cast<void**>(&e), JNI_VERSION_1_6) == JNI_OK) return e;
    struct Detach { bool on = false; ~Detach() { if (on) g_vm->DetachCurrentThread(); } };
    thread_local Detach d;
    if (g_vm->AttachCurrentThread(&e, nullptr) != JNI_OK) return nullptr;
    d.on = true;
    return e;
}
template <class... A> int call(const char* name, const char* sig, int otherwise, A... a) {
    JNIEnv* e = env();
    if (!e || !g_class) return otherwise;
    jmethodID m = e->GetStaticMethodID(g_class, name, sig);
    const int r = m ? e->CallStaticIntMethod(g_class, m, a...) : otherwise;
    if (!e->ExceptionCheck()) return r;
    e->ExceptionDescribe();
    e->ExceptionClear();
    return otherwise;
}

struct PhoneDevice : Device {
    std::string backend(Group g) override { return g == Media ? "Android MediaSession" : g == Capture ? "Android keys" : available(PenHover) != Never ? "Android pen events" : "none"; }
    Availability available(int b) override { return static_cast<Availability>(call("available", "(I)I", 0, static_cast<jint>(b))); }
    Result start(Group g) override {
        const int r = call("start", "(I)I", Failed, static_cast<jint>(g));
        if (r == NotSupported) return {r, "this device has no pen"};
        return {r, r == Ok ? "" : "Java error, see logcat"};
    }
    void stop(Group g) override { call("stop", "(I)I", 0, static_cast<jint>(g)); }
    bool ready(Group) override { return true; }
    bool headphones() override { return call("headphones", "()I", 0) != 0; }
    void media_info(const std::string& t, const std::string& a) override {
        JNIEnv* e = env();
        if (!e) return;
        // bytes: JNI's own strings can't hold emoji
        auto bytes = [e](const std::string& s) {
            jbyteArray b = e->NewByteArray(static_cast<jsize>(s.size()));
            if (b) e->SetByteArrayRegion(b, 0, static_cast<jsize>(s.size()), reinterpret_cast<const jbyte*>(s.data()));
            return b;
        };
        jbyteArray x = bytes(t), y = bytes(a);
        call("info", "([B[B)I", 0, x, y);
        e->DeleteLocalRef(x);
        e->DeleteLocalRef(y);
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<PhoneDevice>(); }
} // namespace gpb

#define GPB_JNI(name) extern "C" JNIEXPORT void JNICALL Java_com_gamemaker_GMPhoneButtons_GMPhoneButtonsInput_##name
GPB_JNI(nativeInit)(JNIEnv* e, jclass c) {
    if (gpb::g_class) return;
    e->GetJavaVM(&gpb::g_vm);
    gpb::g_class = static_cast<jclass>(e->NewGlobalRef(c));
}
GPB_JNI(nativeButton)(JNIEnv* e, jclass, jint button, jint phase, jstring source) {
    const char* s = source ? e->GetStringUTFChars(source, nullptr) : nullptr;
    gpb::Engine::get().feed(button, phase, s);
    if (s) e->ReleaseStringUTFChars(source, s);
}
GPB_JNI(nativePen)(JNIEnv*, jclass, jboolean present, jboolean touching, jdouble x, jdouble y, jdouble distance, jdouble pressure, jdouble tilt, jdouble direction) {
    gpb::PenState p;
    p.present = present;
    p.touching = touching;
    p.x = x;
    p.y = y;
    p.distance = distance;
    p.pressure = pressure;
    p.tilt = tilt;
    p.direction = direction;
    gpb::Engine::get().feed_pen(p);
}
GPB_JNI(nativeLeft)(JNIEnv*, jclass) { gpb::Engine::get().left(); }
