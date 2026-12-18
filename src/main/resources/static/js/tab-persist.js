/**
 * Legacy helper. Active tab/filter persistence uses ui-persist.js
 * (URL query params) so refresh and silent SSO returnTo keep state.
 *
 * Markup that still uses [data-tabs] / nav.details-tabs with data-tab
 * buttons continues to work via hash for older pages.
 */
(function () {
    "use strict";

    function panelFor(tabId) {
        return document.getElementById(tabId);
    }

    function activate(buttons, tabId, writeHash) {
        const button = buttons.find(function (item) {
            return item.getAttribute("data-tab") === tabId;
        });
        if (!button) {
            return false;
        }

        buttons.forEach(function (item) {
            item.classList.toggle("active", item === button);
            item.classList.toggle("is-on", item === button);
        });

        buttons.forEach(function (item) {
            const panel = panelFor(item.getAttribute("data-tab"));
            if (panel) {
                panel.hidden = item !== button;
            }
        });

        if (writeHash) {
            const url = new URL(window.location.href);
            url.hash = tabId;
            history.replaceState(null, "", url.pathname + url.search + url.hash);
        }

        return true;
    }

    function hashTabId() {
        const raw = window.location.hash || "";
        return raw.charAt(0) === "#" ? raw.substring(1) : raw;
    }

    function initTabGroup(nav) {
        const buttons = Array.prototype.slice.call(
            nav.querySelectorAll("[data-tab]")
        );
        if (!buttons.length) {
            return;
        }

        buttons.forEach(function (button) {
            button.addEventListener("click", function () {
                activate(buttons, button.getAttribute("data-tab"), true);
            });
        });

        const fromHash = hashTabId();
        if (fromHash && activate(buttons, fromHash, false)) {
            // Restored from URL hash after refresh / shared link.
        } else {
            const current =
                buttons.find(function (item) {
                    return item.classList.contains("active")
                        || item.classList.contains("is-on");
                }) || buttons[0];
            activate(buttons, current.getAttribute("data-tab"), false);
        }

        window.addEventListener("hashchange", function () {
            const tabId = hashTabId();
            if (tabId) {
                activate(buttons, tabId, false);
            }
        });
    }

    function boot() {
        document
            .querySelectorAll("[data-tabs], nav.details-tabs")
            .forEach(initTabGroup);
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", boot);
    } else {
        boot();
    }
})();
