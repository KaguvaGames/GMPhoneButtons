/* GMPhoneButtons for HTML5: the C++ of the native platforms compiled to WebAssembly, plus this glue.
 * Made by tools/web/make_web.py: edit tools/web/bridge.js, tools/web/browser.js or the C++ sources, not GMPhoneButtons.js.
 *
 * GameMaker's functions pass numbers, strings, and ArrayBuffers (buffer_get_address). Numbers go straight in. Arguments
 * packed by extgen are copied into WebAssembly's memory, results out of it.
 */
var GMPhoneButtons_wasm = (function () {
    'use strict';
    var RET = 1024; // bytes copied back for a returned struct: more than the largest one
    var E = null, u8 = null, dv = null, error = '';
    var events = 0, eventsSize = 0;
    var args = 0, argsSize = 0, ret = 0, texts = [];
    var pool = [], queued = 0; // [address, capacity, ArrayBuffer, size] for each buffer of the coming call
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    function mem() {
        if (u8 === null || u8.buffer !== E.memory.buffer) { u8 = new Uint8Array(E.memory.buffer); dv = new DataView(E.memory.buffer); }
        return u8;
    }
    function string(p) {
        var m = mem(), e = p;
        while (m[e] !== 0) e++;
        return e === p ? '' : dec.decode(m.subarray(p, e));
    }
    // What the module needs from JavaScript
    function runtime(memory, hooks) {
        var dec = new TextDecoder('utf-8');
        function clock() { return typeof performance !== 'undefined' ? performance.now() : Date.now(); }
        var known = {
            emscripten_get_now: clock,
            clock_time_get: function (id, precision, out) { new DataView(memory()).setBigUint64(out, BigInt(Math.round(clock() * 1e6)), true); return 0; },
            fd_write: function (fd, iov, n, out) {
                var m = memory(), dv = new DataView(m), s = '', total = 0;
                for (var i = 0; i < n; i++) { var p = dv.getUint32(iov + i * 8, true), l = dv.getUint32(iov + i * 8 + 4, true); s += dec.decode(new Uint8Array(m, p, l)); total += l; }
                dv.setUint32(out, total, true); if (s.trim() !== '') console.log('GMPhoneButtons: ' + s); return 0;
            },
            proc_exit: function (c) { throw new Error('GMPhoneButtons: the WebAssembly module stopped with code ' + c); }
        };
        for (var k in hooks) known[k] = hooks[k];
        // Everything else the C library names (files, environment...) is never used: 52 is "not supported"
        return function (module) {
            var o = {};
            WebAssembly.Module.imports(module).forEach(function (i) {
                if (!o[i.module]) o[i.module] = {};
                if (i.kind === 'function') o[i.module][i.name] = known[i.name] || function () { return 52; };
            });
            return o;
        };
    }
    var imports = runtime(function () { return E.memory.buffer; }, {
        emscripten_notify_memory_growth: function () { u8 = null; },
        gpb_js_start: function (group, on) { GMPhoneButtons_browser.want(group, on); },
        gpb_js_info: function (title, artist) { GMPhoneButtons_browser.info(string(title), string(artist)); }
    });
    function start(instance) {
        E = instance.exports;
        if (E._initialize) E._initialize();
        ret = E.malloc(8192);
        if (typeof GMPhoneButtons_browser !== "undefined") GMPhoneButtons_browser.start(E);
    }
    function bytes(b64) {
        var s = atob(b64), b = new Uint8Array(s.length);
        for (var i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
        return b;
    }
    // Raw deflate (RFC 1951). The browser's own DecompressionStream can't be waited for, and the game starts right away
    function inflate(src, size) {
        var out = new Uint8Array(size), o = 0, i = 0, hold = 0, have = 0;
        function bits(n) {
            while (have < n) { hold |= src[i++] << have; have += 8; }
            var v = hold & ((1 << n) - 1);
            hold >>>= n; have -= n;
            return v;
        }
        function tree(lengths) {
            var count = new Uint16Array(16), next = new Uint16Array(16), symbols = new Uint16Array(lengths.length), k;
            for (k = 0; k < lengths.length; k++) count[lengths[k]]++;
            count[0] = 0;
            for (k = 1; k < 16; k++) next[k] = next[k - 1] + count[k - 1];
            for (k = 0; k < lengths.length; k++) if (lengths[k]) symbols[next[lengths[k]]++] = k;
            return { count: count, symbols: symbols };
        }
        function symbol(t) {
            var code = 0, first = 0, index = 0;
            for (var n = 1; n < 16; n++) {
                if (have === 0) { hold = src[i++]; have = 8; }
                code |= hold & 1; hold >>>= 1; have--;
                var c = t.count[n];
                if (code - c < first) return t.symbols[index + code - first];
                index += c; first = (first + c) << 1; code <<= 1;
            }
            throw new Error('damaged data');
        }
        var lenBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
        var lenBits = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
        var order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];
        var last, type, lit, dist, k;
        do {
            last = bits(1); type = bits(2);
            if (type === 0) {
                hold = have = 0;
                var n = src[i] | src[i + 1] << 8; i += 4;
                out.set(src.subarray(i, i + n), o); o += n; i += n;
                continue;
            }
            if (type === 1) {
                var f = new Uint8Array(288);
                f.fill(8, 0, 144); f.fill(9, 144, 256); f.fill(7, 256, 280); f.fill(8, 280, 288);
                lit = tree(f); dist = tree(new Uint8Array(30).fill(5));
            } else {
                var nl = bits(5) + 257, nd = bits(5) + 1, nc = bits(4) + 4, cl = new Uint8Array(19), all = new Uint8Array(nl + nd);
                for (k = 0; k < nc; k++) cl[order[k]] = bits(3);
                var ct = tree(cl);
                for (k = 0; k < nl + nd;) {
                    var s = symbol(ct);
                    if (s < 16) all[k++] = s;
                    else { var v = s === 16 ? all[k - 1] : 0, r = s === 16 ? 3 + bits(2) : s === 17 ? 3 + bits(3) : 11 + bits(7); while (r--) all[k++] = v; }
                }
                lit = tree(all.subarray(0, nl)); dist = tree(all.subarray(nl));
            }
            for (;;) {
                var y = symbol(lit);
                if (y < 256) { out[o++] = y; continue; }
                if (y === 256) break;
                var len = lenBase[y - 257] + bits(lenBits[y - 257]), d = symbol(dist);
                var eb = d < 4 ? 0 : (d >> 1) - 1, back = d < 4 ? d + 1 : ((2 + (d & 1)) << eb) + 1 + bits(eb);
                while (len--) { out[o] = out[o - back]; o++; }
            }
        } while (!last);
        if (o !== size) throw new Error('damaged data');
        return out;
    }
    function failed(e) { error = String(e); console.error('GMPhoneButtons: WebAssembly did not start (' + error + '). It needs a browser of 2023 or later.'); }
    function load(b64, size) {
        if (typeof WebAssembly === 'undefined') { failed('no WebAssembly'); return; }
        var code;
        try { code = inflate(bytes(b64), size); } catch (e) { failed(e); return; }
        try {
            var m = new WebAssembly.Module(code);
            start(new WebAssembly.Instance(m, imports(m)));
        } catch (e) {
            // Some browsers refuse to compile on the main thread: phone_buttons_is_ready() turns true a moment later
            WebAssembly.compile(code).then(function (m) { return WebAssembly.instantiate(m, imports(m)).then(start); }).catch(failed);
        }
    }

    return {
        load: load,
        // GameMaker's numbers; an instance id or another reference is an object here: { type, value }
        num: function (v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); },
        ready: function () { return E !== null; },
        exports: function () { return E; },
        queue: function (ab, size) {
            if (E === null) return 0;
            size = Math.min(size, ab.byteLength);
            var r = pool[queued];
            if (!r) r = pool[queued] = [0, 0, null, 0];
            if (r[1] < size || r[0] === 0) {
                if (r[0]) E.free(r[0]);
                r[1] = Math.max(size + (size >> 1), 4096);
                r[0] = E.malloc(r[1]);
            }
            r[2] = ab; r[3] = size;
            queued++;
            E.__EXT_NATIVE__GMPhoneButtons_queue_buffer(r[0], size);
            return 1;
        },
        // f(args, length[, result, length]): a packed call
        packed: function (f, ab, n, rab, rn) {
            if (argsSize < n || args === 0) { if (args) E.free(args); argsSize = Math.max(n * 2, 4096); args = E.malloc(argsSize); }
            mem().set(new Uint8Array(ab, 0, n), args);
            try {
                var v = rab ? f(args, n, ret, rn) : f(args, n);
                if (rab) this.result(rab, rn);
                return v;
            } finally {
                while (queued > 0) pool[--queued][2] = null;
            }
        },
        // the callbacks that wait: n bytes, or less than 0 when they need a larger buffer
        events: function (ab, size) {
            if (E === null) return 0;
            if (typeof GMPhoneButtons_browser !== "undefined") GMPhoneButtons_browser.frame(E);
            if (size > eventsSize) { if (events) E.free(events); eventsSize = size; events = E.malloc(size); }
            var n = E.__EXT_NATIVE__GMPhoneButtons_invocation_handler(events, size);
            if (n > 0) new Uint8Array(ab, 0, n).set(mem().subarray(events, events + n));
            return n;
        },
        ret: function () { return ret; },
        result: function (ab, n) { n = Math.min(n, RET, ab.byteLength); new Uint8Array(ab, 0, n).set(mem().subarray(ret, ret + n)); },
        string: string,
        // k: which argument it is. Each has memory of its own, so one call can take several texts
        text: function (s, k) {
            var b = enc.encode(s === undefined || s === null ? '' : String(s)), x = texts[k] || (texts[k] = { p: 0, size: 0 });
            if (x.size <= b.length) { if (x.p) E.free(x.p); x.size = b.length * 2 + 64; x.p = E.malloc(x.size); }
            var m = mem(); m.set(b, x.p); m[x.p + b.length] = 0;
            return x.p;
        }
    };
})();

function __EXT_NATIVE__GMPhoneButtons_invocation_handler(b, n) { return GMPhoneButtons_wasm.events(b, n); }
function __EXT_NATIVE__phone_buttons_get_version() { if (!GMPhoneButtons_wasm.ready()) return ''; return GMPhoneButtons_wasm.string(GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_get_version()); }
function __EXT_NATIVE__phone_buttons_last_error() { if (!GMPhoneButtons_wasm.ready()) return ''; return GMPhoneButtons_wasm.string(GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_last_error()); }
function __EXT_NATIVE__phone_buttons_get_info(a, b) { if (!GMPhoneButtons_wasm.ready()) return 0; var v = GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_get_info(GMPhoneButtons_wasm.ret(), b); GMPhoneButtons_wasm.result(a, b); return v; }
function __EXT_NATIVE__phone_buttons_is_available(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_is_available(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_get_availability(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_get_availability(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_set_callback(b, n) { var e = GMPhoneButtons_wasm.exports(); return e === null ? 0 : GMPhoneButtons_wasm.packed(e.__EXT_NATIVE__phone_buttons_set_callback, b, n); }
function __EXT_NATIVE__phone_buttons_clear_callback() { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_clear_callback(); }
function __EXT_NATIVE__phone_buttons_start(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_start(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_stop(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_stop(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_is_started(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_is_started(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_is_ready(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_is_ready(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_check(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_check(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_get_time() { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_get_time(); }
function __EXT_NATIVE__phone_buttons_set_merge_play(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_set_merge_play(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_set_multi_click(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_set_multi_click(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_set_media_info(a, b) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_set_media_info(GMPhoneButtons_wasm.text(a, 0), GMPhoneButtons_wasm.text(b, 1)); }
function __EXT_NATIVE__phone_buttons_get_pen(a, b) { if (!GMPhoneButtons_wasm.ready()) return 0; var v = GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_get_pen(GMPhoneButtons_wasm.ret(), b); GMPhoneButtons_wasm.result(a, b); return v; }
function __EXT_NATIVE__phone_buttons_get_pen_action(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_get_pen_action(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_shutdown() { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_shutdown(); }
function __EXT_NATIVE__phone_buttons_test_device(a) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_test_device(GMPhoneButtons_wasm.num(a)); }
function __EXT_NATIVE__phone_buttons_test_event(a, b) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_test_event(GMPhoneButtons_wasm.num(a), GMPhoneButtons_wasm.num(b)); }
function __EXT_NATIVE__phone_buttons_test_set_availability(a, b) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_test_set_availability(GMPhoneButtons_wasm.num(a), GMPhoneButtons_wasm.num(b)); }
function __EXT_NATIVE__phone_buttons_test_pen(a, b, c, d, e) { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_test_pen(GMPhoneButtons_wasm.num(a), GMPhoneButtons_wasm.num(b), GMPhoneButtons_wasm.num(c), GMPhoneButtons_wasm.num(d), GMPhoneButtons_wasm.num(e)); }
function __EXT_NATIVE__phone_buttons_test_leave() { if (!GMPhoneButtons_wasm.ready()) return 0; return GMPhoneButtons_wasm.exports().__EXT_NATIVE__phone_buttons_test_leave(); }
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



GMPhoneButtons_wasm.load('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', 38975);
