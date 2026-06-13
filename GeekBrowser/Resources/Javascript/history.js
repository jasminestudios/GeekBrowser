window.addEventListener('popstate', function(event) {
                        window.webkit.messageHandlers.history.postMessage("historyChanged");
                        });

var _wr = function(type) {
    var orig = history[type];
    return function() {
        var rv = orig.apply(this, arguments);
        window.webkit.messageHandlers.history.postMessage("historyChanged");

        return rv;
    };
};
history.pushState = _wr('pushState'), history.replaceState = _wr('replaceState');
