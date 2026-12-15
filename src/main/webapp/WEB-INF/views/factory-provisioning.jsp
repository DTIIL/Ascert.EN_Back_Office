<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Factory Provisioning | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=16">

    <style>
        .factory-status-filter {
            min-width: 160px;
            height: 40px;
            padding: 0 12px;
            border: 1px solid #d7deea;
            border-radius: 8px;
            background: #ffffff;
            color: #344563;
            font: inherit;
        }

        /* Date filter styles */
        .factory-date-filter {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        .factory-date-filter label {
            display: flex;
            align-items: center;
            gap: 6px;
            color: #344563;
            font-size: 13px;
        }
        .factory-date-filter input[type="date"] {
            width: 148px;
            height: 40px;
            padding: 0 8px;
            border: 1px solid #d7deea;
            border-radius: 8px;
            background: #ffffff;
            color: #344563;
            font: inherit;
            box-sizing: border-box;
        }
        .factory-date-clear {
            height: 40px;
            padding: 0 12px;
            border: 1px solid #d7deea;
            border-radius: 8px;
            background: #ffffff;
            color: #344563;
            cursor: pointer;
        }
    </style>
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="factory-list-page">

                <!-- Page Header -->
                <header class="page-head factory-list-header">
                    <div>
                        <h1>Factory Provisioning</h1>
                        <p>Track every device from the factory floor to a locked state.</p>
                    </div>
                </header>

                <div class="bo-chips" id="factoryChips">
                    <button class="bo-chip is-on" type="button" data-value="">All</button>
                    <button class="bo-chip" type="button" data-value="not paired">Not Paired</button>
                    <button class="bo-chip" type="button" data-value="paired">Paired</button>
                    <button class="bo-chip" type="button" data-value="suspended">Suspended</button>
                    <button class="bo-chip" type="button" data-value="lost">Lost</button>
                    <button class="bo-chip" type="button" data-value="personalising">Personalising</button>
                </div>

                <!-- Search -->
                <div class="factory-toolbar toolbar">

                    <input type="search"
                           id="searchInput"
                           class="factory-search"
                           placeholder="Search devices, stages, or statuses"
                           aria-label="Search factory provisioning records">

                    <select id="statusFilter"
                            class="factory-status-filter"
                            aria-label="Filter devices by status">
                        <option value="">All Statuses</option>
                        <option value="not paired">Not Paired</option>
                        <option value="paired">Paired</option>
                        <option value="suspended">Suspended</option>
                        <option value="lost">Lost</option>
                        <option value="personalising">Personalising</option>
                    </select>

                    <!-- Date Range Filter -->
                    <div class="factory-date-filter">
                        <label>
                            <span>From</span>
                            <input type="date" id="dateFrom" aria-label="Filter from date">
                        </label>
                        <label>
                            <span>To</span>
                            <input type="date" id="dateTo" aria-label="Filter to date">
                        </label>
                        <button type="button" id="clearDates" class="factory-date-clear" hidden>Clear dates</button>
                    </div>

                    <p id="dateRangeError" class="date-range-error" role="alert" hidden>
                        From date cannot be later than To date.
                    </p>

                </div>

                <!-- Device Table -->
                <div class="factory-table-card">

                    <div class="factory-table-wrapper">

                        <table class="factory-table" id="deviceTable">

                            <colgroup>
                                <col class="col-device">
                                <col class="col-secure">
                                <col class="col-factory">
                                <col class="col-stage">
                                <col class="col-status">
                                <col class="col-updated">
                                <col class="col-action">
                            </colgroup>

                            <thead>
                                <tr>
                                    <th>Serial Number</th>
                                    <th>Secure Element ID</th>
                                    <th>Factory ID</th>
                                    <th>Current Stage</th>
                                    <th>Status</th>
                                    <th>Last Updated</th>
                                    <th>Action</th>
                                </tr>
                            </thead>

                            <tbody id="deviceTableBody">

                                <c:forEach var="device" items="${devices}">

                                    <tr class="device-row">

                                        <td>
                                            <span class="device-id">
                                                <c:out value="${device.deviceId}"/>
                                            </span>
                                        </td>

                                        <td>
                                            <c:out value="${device.secureElementId}" default="—"/>
                                        </td>

                                        <td>
                                            <c:out value="${device.factoryId}" default="—"/>
                                        </td>

                                        <td>
                                            <c:out value="${device.lifecycle}"/>
                                        </td>

                                       <td>
                                           <c:choose>
                                               <c:when test="${device.status eq 'Paired'}">
                                                   <span class="status-pill tone-success">Paired</span>
                                               </c:when>

                                               <c:when test="${device.status eq 'Not Paired'}">
                                                   <span class="status-pill tone-warning">Not Paired</span>
                                               </c:when>

                                               <c:when test="${device.status eq 'Suspended'}">
                                                   <span class="status-pill tone-danger">Suspended</span>
                                               </c:when>

                                               <c:when test="${device.status eq 'Lost'}">
                                                   <span class="status-pill tone-neutral">Lost</span>
                                               </c:when>

                                               <c:when test="${device.status eq 'Personalising'}">
                                                   <span class="status-pill tone-neutral">Personalising</span>
                                               </c:when>

                                               <c:otherwise>
                                                   <span class="status-pill tone-neutral">
                                                       <c:out value="${device.status}" default="—"/>
                                                   </span>
                                               </c:otherwise>
                                           </c:choose>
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
                                            <span class="device-last-updated"
                                                  data-date="${empty lastUpdated ? '' : lastUpdated.toInstant().toEpochMilli()}">
                                                <c:out value="${lastUpdated}" default="—"/>
                                            </span>
                                        </td>

                                        <td>
                                            <a class="view-action"
                                               href="${pageContext.request.contextPath}/factoryprovising/${device.deviceId}">
                                                View
                                            </a>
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
    const statusFilter = document.getElementById("statusFilter");
    const dateFromInput = document.getElementById("dateFrom");
    const dateToInput = document.getElementById("dateTo");
    const clearDatesButton = document.getElementById("clearDates");
    const dateRangeError = document.getElementById("dateRangeError");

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
        const selectedStatus = statusFilter.value.toLowerCase();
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

            const statusCell = row.cells[4];
            const rowStatus = statusCell
                ? statusCell.innerText.trim().toLowerCase()
                : "";

            const matchesStatus =
                selectedStatus === "" || rowStatus === selectedStatus;

            const dateElement = row.querySelector(".device-last-updated");
            const rowDate = getIndiaDateKey(dateElement ? dateElement.getAttribute("data-date") : "");
            const matchesFromDate = fromDate === "" || (rowDate !== "" && rowDate >= fromDate);
            const matchesToDate = toDate === "" || (rowDate !== "" && rowDate <= toDate);

            return matchesSearch && matchesStatus && matchesFromDate && matchesToDate;
        });

        currentPage = 1;
        renderTable();
    }

    function syncFactoryChips() {
        const value = statusFilter.value;
        document.querySelectorAll("#factoryChips .bo-chip").forEach(function(chip) {
            chip.classList.toggle("is-on", chip.getAttribute("data-value") === value);
        });
    }

    document.querySelectorAll("#factoryChips .bo-chip").forEach(function(chip) {
        chip.addEventListener("click", function() {
            statusFilter.value = chip.getAttribute("data-value");
            syncFactoryChips();
            filterDevices();
        });
    });

    searchInput.addEventListener("input", filterDevices);
    statusFilter.addEventListener("change", function() {
        syncFactoryChips();
        filterDevices();
    });
    dateFromInput.addEventListener("change", filterDevices);
    dateToInput.addEventListener("change", filterDevices);

    function updateClearDatesButton() {
        clearDatesButton.hidden = dateFromInput.value === "" && dateToInput.value === "";
    }

    dateFromInput.addEventListener("change", updateClearDatesButton);
    dateToInput.addEventListener("change", updateClearDatesButton);
    clearDatesButton.addEventListener("click", function() {
        dateFromInput.value = "";
        dateToInput.value = "";
        updateClearDatesButton();
        filterDevices();
    });

    // Page size
    pageSizeSelect.addEventListener("change", function() {

        pageSize = Number(this.value);
        currentPage = 1;

        renderTable();
    });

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
