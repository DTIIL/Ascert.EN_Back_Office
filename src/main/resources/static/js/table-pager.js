(function (global) {
    function pageItems(current, total) {
        if (total <= 5) {
            const pages = [];
            for (let page = 1; page <= total; page += 1) {
                pages.push(page);
            }
            return pages;
        }

        const included = new Set([1, total]);
        for (let page = current - 1; page <= current + 1; page += 1) {
            if (page >= 1 && page <= total) {
                included.add(page);
            }
        }
        if (current <= 2) {
            included.add(2);
            included.add(3);
        }
        if (current >= total - 1) {
            included.add(total - 1);
            included.add(total - 2);
        }

        const sorted = Array.from(included)
            .filter(function (page) {
                return page >= 1 && page <= total;
            })
            .sort(function (left, right) {
                return left - right;
            });

        const items = [];
        sorted.forEach(function (page, index) {
            if (index > 0 && page - sorted[index - 1] > 1) {
                items.push("ellipsis");
            }
            items.push(page);
        });
        return items;
    }

    function button(label, ariaLabel, disabled, onClick, current) {
        const control = document.createElement("button");
        control.type = "button";
        control.className = "page-nav-btn" + (current ? " is-current" : "");
        control.textContent = label;
        control.setAttribute("aria-label", ariaLabel);
        if (current) {
            control.setAttribute("aria-current", "page");
        }
        control.disabled = disabled;
        if (!disabled) {
            control.addEventListener("click", onClick);
        }
        return control;
    }

    function render(nav, current, total, onSelect) {
        if (!nav) {
            return;
        }
        const safeTotal = Math.max(1, total || 1);
        const safeCurrent = Math.min(Math.max(current || 1, 1), safeTotal);
        nav.replaceChildren();

        nav.appendChild(button("‹", "Previous page", safeCurrent <= 1, function () {
            onSelect(safeCurrent - 1);
        }, false));

        pageItems(safeCurrent, safeTotal).forEach(function (item) {
            if (item === "ellipsis") {
                const gap = document.createElement("span");
                gap.className = "page-nav-gap";
                gap.setAttribute("aria-hidden", "true");
                gap.textContent = "…";
                nav.appendChild(gap);
                return;
            }
            nav.appendChild(button(String(item), "Page " + item, false, function () {
                onSelect(item);
            }, item === safeCurrent));
        });

        nav.appendChild(button("›", "Next page", safeCurrent >= safeTotal, function () {
            onSelect(safeCurrent + 1);
        }, false));
    }

    function showing(start, end, total) {
        if (!total) {
            return "Showing 0 of 0 records";
        }
        return "Showing " + start + "–" + end + " of " + total + " records";
    }

    global.TablePager = {
        render: render,
        showing: showing
    };
})(window);
