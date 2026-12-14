// plan_real.json: keeps the functions the page gives to the Media Session, so that the plan can call them as the browser does
window.__media = {};
(function () {
    var real = navigator.mediaSession.setActionHandler.bind(navigator.mediaSession);
    navigator.mediaSession.setActionHandler = function (a, f) { real(a, f); window.__media[a] = f; };
})();
