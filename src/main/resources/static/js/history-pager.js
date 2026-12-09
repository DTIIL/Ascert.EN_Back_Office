(function () {
    document.querySelectorAll("table.details-history-table").forEach(function (table) {
        const tbody = table.tBodies[0];
        if (!tbody || table.dataset.paged === "true" || !window.TablePager) {
            return;
        }
        table.dataset.paged = "true";

        const rows = Array.from(tbody.rows);
        const dataRows = rows.filter(function (row) {
            return row.querySelector("td[colspan]") == null;
        });
        const emptyRow = rows.find(function (row) {
            return row.querySelector("td[colspan]") != null;
        });

        const uid = "hist" + Math.random().toString(36).slice(2, 8);
        const pager = document.createElement("div");
        pager.className = "grid-pager users-pagination";
        pager.innerHTML =
            '<div class="pagination-left">' +
                '<label class="pager-size" for="' + uid + 'Size">Rows' +
                    '<select id="' + uid + 'Size" class="grid-page-size">' +
                        '<option value="10" selected>10</option>' +
                        '<option value="25">25</option>' +
                        '<option value="50">50</option>' +
                    "</select>" +
                "</label>" +
                '<span class="grid-pager-info" id="' + uid + 'Info">Showing 0 of 0 records</span>' +
            "</div>" +
            '<nav class="page-nav" id="' + uid + 'Nav" aria-label="Pagination"></nav>';

        const container = table.closest(".details-history-table-container");
        if (container) {
            container.insertAdjacentElement("afterend", pager);
        } else {
            table.insertAdjacentElement("afterend", pager);
        }

        const sizeSelect = pager.querySelector("select");
        const info = document.getElementById(uid + "Info");
        const pageNav = document.getElementById(uid + "Nav");
        let currentPage = 1;

        function render() {
            const pageSize = Number(sizeSelect.value);
            const totalRecords = dataRows.length;
            const totalPages = Math.max(1, Math.ceil(totalRecords / pageSize) || 1);
            currentPage = Math.min(Math.max(currentPage, 1), totalPages);
            const startIndex = (currentPage - 1) * pageSize;
            const endIndex = Math.min(startIndex + pageSize, totalRecords);

            dataRows.forEach(function (row) {
                row.hidden = true;
            });
            dataRows.slice(startIndex, endIndex).forEach(function (row) {
                row.hidden = false;
            });
            if (emptyRow) {
                emptyRow.hidden = totalRecords !== 0;
            }

            info.textContent = window.TablePager.showing(
                totalRecords === 0 ? 0 : startIndex + 1,
                endIndex,
                totalRecords
            );
            window.TablePager.render(
                pageNav,
                currentPage,
                totalRecords === 0 ? 1 : totalPages,
                function (page) {
                    currentPage = page;
                    render();
                }
            );
        }

        sizeSelect.addEventListener("change", function () {
            currentPage = 1;
            render();
        });

        render();
    });
})();
