/**
 * Persist selected UI state in the URL query string so refresh and
 * silent SSO returnTo keep the same tab / filter.
 */
(function (global) {
    "use strict";

    function currentUrl() {
        return new URL(global.location.href);
    }

    function get(key) {
        if (!key) {
            return null;
        }
        return currentUrl().searchParams.get(key);
    }

    function set(key, value) {
        if (!key) {
            return;
        }
        const url = currentUrl();
        if (value == null || value === "") {
            url.searchParams.delete(key);
        } else {
            url.searchParams.set(key, String(value));
        }
        global.history.replaceState(
            null,
            "",
            url.pathname + url.search + url.hash
        );
    }

    function hashId() {
        const raw = global.location.hash || "";
        return raw.charAt(0) === "#" ? raw.substring(1) : raw;
    }

    global.UiPersist = {
        get: get,
        set: set,
        hashId: hashId
    };
})(window);
