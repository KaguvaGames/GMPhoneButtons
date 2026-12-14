/* Buttons in a browser: the Media Session API (headphones, media keys) and the pen's Pointer Events. The C++ side is
 * src/platform/gpb_web.cpp. Browsers send the media buttons to the page that plays sound, so a silent sound runs while the
 * group is on; it can only start after the player's first click.
 */
var GMPhoneButtons_browser = (function () {
    'use strict';
    var MEDIA = 0, PEN = 2, CLICK = 0, DOWN = 1, UP = 2;
    var ACTIONS = { play: 1, pause: 2, stop: 3, nexttrack: 4, previoustrack: 5, seekforward: 6, seekbackward: 7 };
    var E = null, on = {}, sound = null, title = '', artist = '', buttons = 0;

    function hasMedia() { return typeof navigator !== 'undefined' && 'mediaSession' in navigator && typeof Audio !== 'undefined'; }
    function hasPen() { return typeof window !== 'undefined' && 'PointerEvent' in window; }

    // ------------------------------------------------------------------------------------------------ media
    // Ten seconds: Chrome gives shorter sounds no buttons
    function silence() {
        var rate = 8000, n = rate * 10, b = new Uint8Array(44 + n), v = new DataView(b.buffer);
        function text(at, s) { for (var i = 0; i < s.length; i++) b[at + i] = s.charCodeAt(i); }
        text(0, 'RIFF'); v.setUint32(4, 36 + n, true); text(8, 'WAVEfmt '); v.setUint32(16, 16, true); v.setUint16(20, 1, true); v.setUint16(22, 1, true);
        v.setUint32(24, rate, true); v.setUint32(28, rate, true); v.setUint16(32, 1, true); v.setUint16(34, 8, true); text(36, 'data'); v.setUint32(40, n, true);
        b.fill(128, 44);
        return URL.createObjectURL(new Blob([b], { type: 'audio/wav' }));
    }
    function show() {
        if (!on[MEDIA] || !hasMedia() || typeof MediaMetadata === 'undefined') return;
        navigator.mediaSession.metadata = new MediaMetadata({ title: title || document.title || 'Game', artist: artist });
    }
    function play() {
        if (!on[MEDIA] || !sound || !sound.paused || document.hidden) return;
        var p = sound.play();
        if (p && p.then) p.then(function () {
            if (!on[MEDIA]) return;
            navigator.mediaSession.playbackState = 'playing';
            E.gpb_web_playing(1);
        }, function () { /* the player has not clicked yet */ });
    }
    function startMedia() {
        if (!sound) { sound = new Audio(silence()); sound.loop = true; }
        Object.keys(ACTIONS).forEach(function (a) {
            try { navigator.mediaSession.setActionHandler(a, function () { E.gpb_web_button(ACTIONS[a], CLICK); play(); }); } catch (e) { /* this browser doesn't know it */ }
        });
        show();
        play();
    }
    function stopMedia() {
        E.gpb_web_playing(0);
        if (sound) sound.pause();
        Object.keys(ACTIONS).forEach(function (a) { try { navigator.mediaSession.setActionHandler(a, null); } catch (e) { /* as above */ } });
        navigator.mediaSession.playbackState = 'none';
        navigator.mediaSession.metadata = null;
    }

    // ------------------------------------------------------------------------------------------------ pen
    function pen(e) {
        if (!on[PEN] || e.pointerType !== 'pen') return;
        var gone = e.type === 'pointerleave' || e.type === 'pointerout' || e.type === 'pointercancel';
        if (gone) { E.gpb_web_pen(0, 0, 0, 0, 0, 0, 0, 0); return; }
        var canvas = document.getElementById('canvas') || document.querySelector('canvas'), r = canvas.getBoundingClientRect();
        var x = (e.clientX - r.left) * canvas.width / r.width, y = (e.clientY - r.top) * canvas.height / r.height;
        var tilt, top;
        if (typeof e.altitudeAngle === 'number') { tilt = 90 - e.altitudeAngle * 180 / Math.PI; top = -e.azimuthAngle * 180 / Math.PI; }
        else {
            var tx = Math.tan((e.tiltX || 0) * Math.PI / 180), ty = Math.tan((e.tiltY || 0) * Math.PI / 180);
            tilt = Math.atan(Math.sqrt(tx * tx + ty * ty)) * 180 / Math.PI; top = -Math.atan2(ty, tx) * 180 / Math.PI;
        }
        var touching = (e.buttons & (1 | 32)) !== 0 && e.pressure > 0;
        E.gpb_web_pen(1, touching ? 1 : 0, x, y, touching ? e.pressure : 0, tilt, (top % 360 + 360) % 360, e.twist || 0);
        // the barrel button is the second mouse button, the eraser end has a number of its own
        [[2, 10], [32, 12]].forEach(function (b) {
            if (e.buttons & b[0]) E.gpb_web_button(b[1], DOWN); // C++ counts it once
            else if (buttons & b[0]) E.gpb_web_button(b[1], UP);
        });
        buttons = e.buttons;
    }

    function listen() {
        if (typeof document === 'undefined') return;
        ['pointerdown', 'pointerup', 'touchend', 'keydown', 'click'].forEach(function (t) { document.addEventListener(t, play, true); });
        ['pointerdown', 'pointermove', 'pointerup', 'pointercancel', 'pointerout'].forEach(function (t) { document.addEventListener(t, pen, true); });
        document.addEventListener('visibilitychange', function () {
            if (!document.hidden) { play(); return; }
            E.gpb_web_left();
            if (sound && on[MEDIA]) { sound.pause(); E.gpb_web_playing(0); }
        });
    }
    return {
        start: function (exports) {
            E = exports;
            E.gpb_web_has(hasMedia() ? 1 : 0, hasPen() ? 1 : 0);
            listen();
        },
        frame: function () { E.gpb_web_frame(); },
        // called from C++
        want: function (group, yes) {
            on[group] = yes !== 0;
            if (group === MEDIA) { if (yes) startMedia(); else stopMedia(); }
        },
        info: function (t, a) { title = t; artist = a; show(); }
    };
})();

