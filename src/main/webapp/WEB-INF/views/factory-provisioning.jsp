<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Factory Provisioning | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=40">
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="factory-list-page fp-page">

                <header class="fp-bar">
                    <div>
                        <h1>Factory provisioning</h1>
                        <p>Each device moves through Build and identify → Register with the cloud → Personalise and lock.</p>
                    </div>
                    <button class="fp-export" type="button" id="factoryExport">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="m7 11 5 5 5-5"/><path d="M5 21h14"/></svg>
                        Export Excel
                    </button>
                </header>

                <div class="fp-chips" id="factoryChips">
                    <button class="fp-chip is-on" type="button" data-value="">All</button>
                    <button class="fp-chip" type="button" data-value="completed">Completed</button>
                    <button class="fp-chip" type="button" data-value="in progress">In progress</button>
                    <button class="fp-chip" type="button" data-value="pending">Pending</button>
                    <button class="fp-chip" type="button" data-value="failed">Failed</button>
                </div>

                <!-- Search -->
                <div class="factory-toolbar fp-toolbar">

                    <label class="fp-search">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
                        <input type="search"
                               id="searchInput"
                               placeholder="Search serial number, SE ID or factory"
                               aria-label="Search factory provisioning records">
                    </label>

                    <select id="factoryFilter" class="fp-select" aria-label="Factory">
                        <option value="">Factory</option>
                    </select>

                    <select id="stageFilter" class="fp-select" aria-label="Stage">
                        <option value="">Stage</option>
                        <option value="1">Build and identify</option>
                        <option value="2">Register with the cloud</option>
                        <option value="3">Personalise and lock</option>
                    </select>

                    <div class="fp-updated" id="updatedFilter">
                        <button class="fp-updated-btn" type="button" id="updatedToggle" aria-expanded="false" aria-controls="updatedPanel">
                            <span id="updatedLabel">Updated</span>
                        </button>
                        <div class="fp-updated-panel" id="updatedPanel" hidden>
                            <label class="fp-date">
                                <span>From</span>
                                <input type="date" id="dateFrom" aria-label="Filter from date">
                            </label>
                            <label class="fp-date">
                                <span>To</span>
                                <input type="date" id="dateTo" aria-label="Filter to date">
                            </label>
                            <p id="dateRangeError" class="date-range-error" role="alert" hidden>
                                From date cannot be later than To date.
                            </p>
                            <button type="button" id="clearDates" class="factory-date-clear" hidden>Clear dates</button>
                        </div>
                    </div>

                    <select id="factorySort" class="fp-select" aria-label="Sort">
                        <option value="updated-desc">Sort: Last updated</option>
                        <option value="device">Sort: Serial Number</option>
                        <option value="factory">Sort: Factory</option>
                        <option value="stage">Sort: Stage</option>
                    </select>

                </div>

                <!-- Device Table -->
                <div class="factory-table-card">

                    <div class="factory-table-wrapper">

                        <table class="factory-table" id="deviceTable">

                            <colgroup>
                                <col class="col-device">
                                <col class="col-factory">
                                <col class="col-stage">
                                <col class="col-status">
                                <col class="col-updated">
                            </colgroup>

                            <thead>
                                <tr>
                                    <th>Serial Number</th>
                                    <th>Factory</th>
                                    <th>Current stage</th>
                                    <th>Status</th>
                                    <th>Last updated</th>
                                </tr>
                            </thead>

                            <tbody id="deviceTableBody">

                                <c:forEach var="device" items="${devices}">

                                    <c:set var="lifeRaw" value="${empty device.lifecycle ? '' : device.lifecycle}"/>
                                    <c:set var="statRaw" value="${empty device.status ? '' : device.status}"/>
                                    <c:set var="life" value="${fn:toLowerCase(lifeRaw)}"/>
                                    <c:set var="stat" value="${fn:toLowerCase(statRaw)}"/>
                                    <c:set var="stageNo" value="1"/>
                                    <c:set var="stageName" value="Build and identify"/>
                                    <c:if test="${life eq 'bound' or fn:contains(life, 'register')}">
                                        <c:set var="stageNo" value="2"/>
                                        <c:set var="stageName" value="Register with the cloud"/>
                                    </c:if>
                                    <c:if test="${life eq 'active' or fn:contains(life, 'personal') or fn:contains(life, 'lock') or stat eq 'paired' or stat eq 'personalising'}">
                                        <c:set var="stageNo" value="3"/>
                                        <c:set var="stageName" value="Personalise and lock"/>
                                    </c:if>
                                    <c:choose>
                                        <c:when test="${fn:contains(stat, 'fail') or stat eq 'lost'}">
                                            <c:set var="chip" value="failed"/>
                                            <c:set var="chipLabel" value="Failed"/>
                                            <c:set var="chipTone" value="is-danger"/>
                                        </c:when>
                                        <c:when test="${stat eq 'paired'}">
                                            <c:set var="chip" value="completed"/>
                                            <c:set var="chipLabel" value="Completed"/>
                                            <c:set var="chipTone" value="is-success"/>
                                        </c:when>
                                        <c:when test="${stat eq 'personalising' or stageNo gt 1}">
                                            <c:set var="chip" value="in progress"/>
                                            <c:set var="chipLabel" value="In progress"/>
                                            <c:set var="chipTone" value="is-info"/>
                                        </c:when>
                                        <c:otherwise>
                                            <c:set var="chip" value="pending"/>
                                            <c:set var="chipLabel" value="Pending"/>
                                            <c:set var="chipTone" value="is-warning"/>
                                        </c:otherwise>
                                    </c:choose>
                                    <tr class="device-row"
                                        data-status="${chip}"
                                        data-factory="${fn:toLowerCase(empty device.factoryId ? '' : device.factoryId)}"
                                        data-stage="${stageNo}">

                                        <td>
                                            <a class="fp-device" href="${pageContext.request.contextPath}/factoryprovising/${device.deviceId}">
                                                <strong><c:out value="${device.deviceId}"/></strong>
                                                <span>SE <c:out value="${empty device.secureElementId ? '—' : device.secureElementId}"/></span>
                                            </a>
                                        </td>

                                        <td><c:out value="${device.factoryId}" default="—"/></td>

                                        <td>
                                            <div class="fp-stage">
                                                <strong><c:out value="${stageName}"/></strong>
                                                <span>Stage <c:out value="${stageNo}"/> of 3</span>
                                            </div>
                                        </td>

                                       <td>
                                           <em class="qdsd-pill ${chipTone}"><i></i><c:out value="${chipLabel}"/></em>
                                       </td>

                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty device.updatedAt}">
                                                    <c:set var="lastUpdated" value="${device.updatedAt}"/>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="lastUpdated" value="${device.createdAt}"/>
                                                </c:otherwise>
                                            </c:choose>
                                            <div class="fp-updated-cell">
                                                <span class="device-last-updated"
                                                      data-date="${empty lastUpdated ? '' : lastUpdated.toInstant().toEpochMilli()}">
                                                    <c:out value="${lastUpdated}" default="—"/>
                                                </span>
                                                <a class="fp-open" href="${pageContext.request.contextPath}/factoryprovising/${device.deviceId}" aria-label="Open serial number">
                                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6"/></svg>
                                                </a>
                                            </div>
                                        </td>

                                    </tr>

                                </c:forEach>

                            </tbody>

                        </table>

                        <!-- No Records Message -->
                        <div id="emptyMessage"
                             class="factory-empty"
                             style="display:none;">

                            No devices found.

                        </div>

                    </div>

                    <div class="grid-pager users-pagination">

                        <div class="pagination-left">
                            <label class="pager-size" for="pageSize">Rows
                                <select id="pageSize" class="grid-page-size">
                                    <option value="10" selected>10</option>
                                    <option value="25">25</option>
                                    <option value="50">50</option>
                                </select>
                            </label>
                            <span class="grid-pager-info" id="paginationInfo">Showing 0 of 0 records</span>
                        </div>

                        <nav class="page-nav" id="pageNav" aria-label="Pagination"></nav>

                    </div>

                </div>

            </section>

        </main>
</section>

<script src="${pageContext.request.contextPath}/js/table-pager.js"></script>
<script>

// User menu
function toggleUserMenu() {

    const menu = document.getElementById("logoutMenu");
    const button = document.querySelector(".user-chip");

    menu.hidden = !menu.hidden;

    button.setAttribute("aria-expanded", String(!menu.hidden));
}

// Close user menu when clicking outside
document.addEventListener("click", function(event) {

    const menu = document.getElementById("logoutMenu");
    const userMenu = document.querySelector(".user-menu");
    const button = document.querySelector(".user-chip");

    if (!userMenu.contains(event.target)) {

        menu.hidden = true;

        button.setAttribute("aria-expanded", "false");
    }

});

// Close user menu with Escape
document.addEventListener("keydown", function(event) {

    if (event.key === "Escape") {

        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");

        menu.hidden = true;

        button.setAttribute("aria-expanded", "false");
    }

});

// Parse a data-date value written as epoch milliseconds.
function parseEpochDate(rawDate) {
    const text = (rawDate || "").trim();
    if (!/^\d+$/.test(text)) return null;
    const date = new Date(Number(text));
    return isNaN(date.getTime()) ? null : date;
}

// Search and Pagination
(function () {

    const searchInput = document.getElementById("searchInput");
    const stageFilter = document.getElementById("stageFilter");
    const factorySort = document.getElementById("factorySort");
    const dateFromInput = document.getElementById("dateFrom");
    const dateToInput = document.getElementById("dateTo");
    const clearDatesButton = document.getElementById("clearDates");
    const dateRangeError = document.getElementById("dateRangeError");
    const updatedToggle = document.getElementById("updatedToggle");
    const updatedPanel = document.getElementById("updatedPanel");
    const updatedLabel = document.getElementById("updatedLabel");
    const updatedFilter = document.getElementById("updatedFilter");
    const tableBody = document.getElementById("deviceTableBody");
    let selectedStatus = "";

    const rows = Array.from(
        document.querySelectorAll(".device-row")
    );

    const pageSizeSelect = document.getElementById("pageSize");
    const paginationInfo = document.getElementById("paginationInfo");
    const pageNav = document.getElementById("pageNav");

    const emptyMessage = document.getElementById("emptyMessage");

    let currentPage = 1;
    let pageSize = 10;

    let filteredRows = [...rows];

    function renderTable() {

        const totalRecords = filteredRows.length;
        const totalPages = Math.max(1, Math.ceil(totalRecords / pageSize) || 1);

        currentPage = Math.min(Math.max(currentPage, 1), totalPages);

        rows.forEach(function(row) {
            row.style.display = "none";
        });

        const startIndex = (currentPage - 1) * pageSize;

        const endIndex = Math.min(
            startIndex + pageSize,
            totalRecords
        );

        filteredRows.forEach(function(row) {
            tableBody.appendChild(row);
        });

        filteredRows.slice(startIndex, endIndex).forEach(function(row) {
            row.style.display = "";
        });

        emptyMessage.style.display =
            totalRecords === 0 ? "block" : "none";
        emptyMessage.textContent = rows.length === 0
            ? "No devices found."
            : "No devices match the current search or filters.";

        paginationInfo.textContent = window.TablePager.showing(
            totalRecords === 0 ? 0 : startIndex + 1,
            endIndex,
            totalRecords
        );
        window.TablePager.render(pageNav, currentPage, totalRecords === 0 ? 1 : totalPages, function (page) {
            currentPage = page;
            renderTable();
        });
    }

    // Convert the record timestamp (epoch milliseconds) to YYYY-MM-DD in India time.
    function getIndiaDateKey(rawDate) {
        const date = parseEpochDate(rawDate);
        if (!date) return "";
        const parts = new Intl.DateTimeFormat("en-CA", {
            year: "numeric", month: "2-digit", day: "2-digit",
            timeZone: "Asia/Kolkata"
        }).formatToParts(date);
        const year = parts.find(part => part.type === "year").value;
        const month = parts.find(part => part.type === "month").value;
        const day = parts.find(part => part.type === "day").value;
        return year + "-" + month + "-" + day;
    }

    // Search, Status, and Date Filters
    function filterDevices() {

        const searchValue = searchInput.value.toLowerCase().trim();
        let fromDate = dateFromInput.value;
        let toDate = dateToInput.value;

        const invalidRange = fromDate !== "" && toDate !== "" && fromDate > toDate;
        dateRangeError.hidden = !invalidRange;

        if (invalidRange) {
            fromDate = "";
            toDate = "";
        }

        filteredRows = rows.filter(function(row) {

            const searchText = Array.from(row.cells)
                .filter(cell => !cell.classList.contains("factory-unavailable"))
                .map(cell => cell.innerText)
                .join(" ")
                .toLowerCase();

            const matchesSearch = searchText.includes(searchValue);

            const rowStatus = (row.getAttribute("data-status") || "").trim().toLowerCase();
            const rowFactory = (row.getAttribute("data-factory") || "").trim().toLowerCase();
            const rowStage = (row.getAttribute("data-stage") || "").trim().toLowerCase();
            const factoryFilter = document.getElementById("factoryFilter");

            const matchesStatus =
                selectedStatus === "" || rowStatus === selectedStatus;
            const matchesFactory = !factoryFilter || factoryFilter.value === "" || rowFactory === factoryFilter.value;
            const matchesStage = !stageFilter || stageFilter.value === "" || rowStage === stageFilter.value;

            const dateElement = row.querySelector(".device-last-updated");
            const rowDate = getIndiaDateKey(dateElement ? dateElement.getAttribute("data-date") : "");
            const matchesFromDate = fromDate === "" || (rowDate !== "" && rowDate >= fromDate);
            const matchesToDate = toDate === "" || (rowDate !== "" && rowDate <= toDate);

            return matchesSearch && matchesStatus && matchesFactory && matchesStage && matchesFromDate && matchesToDate;
        });

        const sortMode = factorySort ? factorySort.value : "updated-desc";
        filteredRows.sort(function(a, b) {
            if (sortMode === "device") {
                return a.cells[0].innerText.localeCompare(b.cells[0].innerText);
            }
            if (sortMode === "factory") {
                return a.cells[1].innerText.localeCompare(b.cells[1].innerText);
            }
            if (sortMode === "stage") {
                return (a.getAttribute("data-stage") || "").localeCompare(b.getAttribute("data-stage") || "");
            }
            const aDate = Number((a.querySelector(".device-last-updated") || {}).getAttribute ? a.querySelector(".device-last-updated").getAttribute("data-date") : 0) || 0;
            const bDate = Number((b.querySelector(".device-last-updated") || {}).getAttribute ? b.querySelector(".device-last-updated").getAttribute("data-date") : 0) || 0;
            return bDate - aDate;
        });

        currentPage = 1;
        renderTable();
    }

    function syncFactoryChips() {
        const value = selectedStatus;
        document.querySelectorAll("#factoryChips .fp-chip").forEach(function(chip) {
            chip.classList.toggle("is-on", chip.getAttribute("data-value") === value);
        });
    }

    document.querySelectorAll("#factoryChips .fp-chip").forEach(function(chip) {
        chip.addEventListener("click", function() {
            selectedStatus = chip.getAttribute("data-value") || "";
            syncFactoryChips();
            filterDevices();
        });
    });

    function fillSelect(select, values) {
        if (!select) return;
        Array.from(values).sort().forEach(function(value) {
            const option = document.createElement("option");
            option.value = value.toLowerCase();
            option.textContent = value;
            select.appendChild(option);
        });
        select.addEventListener("change", filterDevices);
    }
    fillSelect(document.getElementById("factoryFilter"), new Set(rows.map(function(row) {
        return row.getAttribute("data-factory") || "";
    }).filter(Boolean)));
    if (stageFilter) stageFilter.addEventListener("change", filterDevices);
    if (factorySort) factorySort.addEventListener("change", filterDevices);
    document.querySelectorAll("#factoryChips .fp-chip").forEach(function(chip) {
        const value = chip.getAttribute("data-value");
        const count = value === "" ? rows.length : rows.filter(function(row) {
            return (row.getAttribute("data-status") || "") === value;
        }).length;
        chip.appendChild(document.createTextNode(" " + count));
    });

    searchInput.addEventListener("input", filterDevices);

    function formatRangePart(iso) {
        if (!iso) return "";
        const bits = iso.split("-");
        const date = new Date(Number(bits[0]), Number(bits[1]) - 1, Number(bits[2]));
        const parts = {};
        new Intl.DateTimeFormat("en-GB", {
            day: "2-digit", month: "short", year: "numeric"
        }).formatToParts(date).forEach(function(part) {
            parts[part.type] = part.value;
        });
        return parts.day + " " + parts.month + " " + parts.year;
    }

    function updateUpdatedLabel() {
        const fromDate = dateFromInput.value;
        const toDate = dateToInput.value;
        if (!fromDate && !toDate) {
            updatedLabel.textContent = "Updated";
            return;
        }
        if (fromDate && toDate && fromDate.slice(0, 7) === toDate.slice(0, 7)) {
            const end = formatRangePart(toDate);
            updatedLabel.textContent = "Updated: " + fromDate.slice(8) + "–" + end;
            return;
        }
        if (fromDate && toDate) {
            updatedLabel.textContent = "Updated: " + formatRangePart(fromDate) + " – " + formatRangePart(toDate);
            return;
        }
        updatedLabel.textContent = "Updated: " + formatRangePart(fromDate || toDate);
    }

    function closeUpdatedPanel() {
        updatedPanel.hidden = true;
        updatedToggle.setAttribute("aria-expanded", "false");
    }

    updatedToggle.addEventListener("click", function(event) {
        event.stopPropagation();
        const open = updatedPanel.hidden;
        updatedPanel.hidden = !open;
        updatedToggle.setAttribute("aria-expanded", String(open));
    });
    document.addEventListener("click", function(event) {
        if (!updatedFilter.contains(event.target)) closeUpdatedPanel();
    });
    document.addEventListener("keydown", function(event) {
        if (event.key === "Escape") closeUpdatedPanel();
    });

    dateFromInput.addEventListener("change", function() {
        updateUpdatedLabel();
        filterDevices();
    });
    dateToInput.addEventListener("change", function() {
        updateUpdatedLabel();
        filterDevices();
    });

    function updateClearDatesButton() {
        clearDatesButton.hidden = dateFromInput.value === "" && dateToInput.value === "";
    }

    dateFromInput.addEventListener("change", updateClearDatesButton);
    dateToInput.addEventListener("change", updateClearDatesButton);
    clearDatesButton.addEventListener("click", function() {
        dateFromInput.value = "";
        dateToInput.value = "";
        updateClearDatesButton();
        updateUpdatedLabel();
        filterDevices();
    });

    // Page size
    pageSizeSelect.addEventListener("change", function() {

        pageSize = Number(this.value);
        currentPage = 1;

        renderTable();
    });

    const factoryExport = document.getElementById("factoryExport");
    if (factoryExport) {
        factoryExport.addEventListener("click", function() {
            const table = document.getElementById("deviceTable");
            const headers = Array.prototype.filter.call(table.tHead.rows[0].cells, function(cell) {
                return !cell.hasAttribute("data-export-ignore") && cell.textContent.trim();
            }).map(function(cell) { return cell.textContent.trim(); });
            const indexes = [];
            Array.prototype.forEach.call(table.tHead.rows[0].cells, function(cell, index) {
                if (!cell.hasAttribute("data-export-ignore") && cell.textContent.trim()) indexes.push(index);
            });
            const body = filteredRows.map(function(row) {
                return indexes.map(function(index) {
                    return row.cells[index] ? row.cells[index].innerText.replace(/\s+/g, " ").trim() : "";
                });
            });
            const escapeXml = function(value) {
                return String(value).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
            };
            let xml = '<?xml version="1.0"?><Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet"><Worksheet ss:Name="Factory"><Table>';
            function addRow(cells) {
                xml += "<Row>";
                cells.forEach(function(cell) { xml += '<Cell><Data ss:Type="String">' + escapeXml(cell) + "</Data></Cell>"; });
                xml += "</Row>";
            }
            addRow(headers);
            body.forEach(addRow);
            xml += "</Table></Worksheet></Workbook>";
            const link = document.createElement("a");
            link.href = URL.createObjectURL(new Blob([xml], { type: "application/vnd.ms-excel" }));
            link.download = "factory-provisioning.xls";
            link.click();
        });
    }

    // Initial rendering
    renderTable();

})();


document.querySelectorAll(".device-last-updated").forEach(function(element) {

    const date = parseEpochDate(element.getAttribute("data-date"));

    if (!date) {
        return;
    }

    element.textContent = formatIndiaDateTime(date);

});

// Same display format as server-formatted dates: "24 Nov 2026, 03:03 PM" (India time).
function formatIndiaDateTime(date) {
    const parts = {};

    new Intl.DateTimeFormat("en-US", {
        day: "2-digit",
        month: "short",
        year: "numeric",
        hour: "2-digit",
        minute: "2-digit",
        hour12: true,
        timeZone: "Asia/Kolkata"
    }).formatToParts(date).forEach(function(part) {
        parts[part.type] = part.value;
    });

    return parts.day + " " + parts.month + " " + parts.year + ", "
        + parts.hour + ":" + parts.minute + " " + (parts.dayPeriod || "").toUpperCase();
}

</script>

</body>
</html>
