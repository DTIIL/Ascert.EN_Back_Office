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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=61">
</head>

<body>
<c:set var="roleName" value="${empty userRole ? '' : fn:toLowerCase(userRole)}"/>
<c:set var="viewerRole" value="${isViewer or fn:contains(roleName, 'viewer')}"/>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="factory-list-page fp-page fixed-table-page">

                <c:if test="${not empty success}">
                    <div class="users-message success" role="status"><c:out value="${success}"/></div>
                </c:if>
                <c:if test="${not empty error}">
                    <div class="users-message error" role="alert"><c:out value="${error}"/></div>
                </c:if>

                <header class="fp-bar">
                    <div>
                        <h1>Factory provisioning</h1>
                        <p>Each device moves through Build and identify → Register with the cloud → Personalise and lock.</p>
                    </div>
                    <div class="fp-bar-actions">
                        <c:if test="${not viewerRole and not empty nextLotBatch}">
                            <form method="post"
                                  action="${pageContext.request.contextPath}/factoryprovising/lots"
                                  id="generateLotForm"
                                  data-batch="<c:out value='${nextLotBatch}'/>">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                <button class="fp-generate" type="submit">
                                    Generate 10 serial numbers
                                </button>
                            </form>
                        </c:if>
                        <c:if test="${not empty latestLotBatch}">
                            <a class="fp-export" id="generateLotExcel"
                               href="${pageContext.request.contextPath}/factoryprovising/lots/<c:out value='${latestLotBatch}'/>">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="m7 11 5 5 5-5"/><path d="M5 21h14"/></svg>
                                Generate Excel
                            </a>
                        </c:if>
                        <button class="fp-export" type="button" id="factoryExport">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="m7 11 5 5 5-5"/><path d="M5 21h14"/></svg>
                            Export Excel
                        </button>
                    </div>
                </header>

                <c:if test="${not empty generatedLot}">
                    <section class="fp-lot-result" id="generatedLotResult">
                        <div class="fp-lot-result-head">
                            <div>
                                <h2>Lot <c:out value="${generatedLotBatch}"/></h2>
                                <p>10 serial numbers are saved as EXPECTED and ready for factory engraving.</p>
                            </div>
                        </div>
                        <ol class="fp-lot-serials">
                            <c:forEach var="row" items="${generatedLot}">
                                <li><c:out value="${row.serialNumber}"/></li>
                            </c:forEach>
                        </ol>
                    </section>
                </c:if>

                <div class="fp-chips" id="factoryChips">
                    <button class="fp-chip${empty selectedStatus ? ' is-on' : ''}" type="button" data-value="">All <c:out value="${statusCounts['all']}"/></button>
                    <button class="fp-chip${selectedStatus eq 'completed' ? ' is-on' : ''}" type="button" data-value="completed">Completed <c:out value="${statusCounts['completed']}"/></button>
                    <button class="fp-chip${selectedStatus eq 'in progress' ? ' is-on' : ''}" type="button" data-value="in progress">In progress <c:out value="${statusCounts['in progress']}"/></button>
                    <button class="fp-chip${selectedStatus eq 'pending' ? ' is-on' : ''}" type="button" data-value="pending">Pending <c:out value="${statusCounts['pending']}"/></button>
                    <button class="fp-chip${selectedStatus eq 'failed' ? ' is-on' : ''}" type="button" data-value="failed">Failed <c:out value="${statusCounts['failed']}"/></button>
                </div>

                <form class="factory-toolbar fp-toolbar" id="factoryFilterForm"
                      action="${pageContext.request.contextPath}/factoryprovising"
                      method="get">

                    <input type="hidden" name="status" id="factoryStatusField" value="<c:out value='${selectedStatus}'/>">
                    <input type="hidden" name="size" value="<c:out value='${pageSize}'/>">

                    <label class="fp-search">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
                        <input type="search"
                               id="searchInput"
                               name="search"
                               value="<c:out value='${searchTerm}'/>"
                               placeholder="Search serial number, factory or factory serial"
                               aria-label="Search factory provisioning records"
                               autocomplete="off">
                    </label>

                    <select id="factoryFilter" name="factory" class="fp-select" aria-label="Factory">
                        <option value="">Factory</option>
                        <c:forEach var="option" items="${factoryOptions}">
                            <option value="<c:out value='${option}'/>" ${selectedFactory eq option ? 'selected' : ''}>
                                <c:out value="${option}"/>
                            </option>
                        </c:forEach>
                    </select>

                    <select id="stageFilter" name="stage" class="fp-select" aria-label="Stage">
                        <option value="">Stage</option>
                        <option value="1" ${selectedStage eq '1' ? 'selected' : ''}>Build and identify</option>
                        <option value="2" ${selectedStage eq '2' ? 'selected' : ''}>Register with the cloud</option>
                        <option value="3" ${selectedStage eq '3' ? 'selected' : ''}>Personalise and lock</option>
                    </select>

                    <div class="fp-updated" id="updatedFilter">
                        <button class="fp-updated-btn" type="button" id="updatedToggle" aria-expanded="false" aria-controls="updatedPanel">
                            <span id="updatedLabel">Updated</span>
                        </button>
                        <div class="fp-updated-panel" id="updatedPanel" hidden>
                            <label class="fp-date">
                                <span>From</span>
                                <input type="date" id="dateFrom" name="fromDate" value="<c:out value='${fromDate}'/>" aria-label="Filter from date">
                            </label>
                            <label class="fp-date">
                                <span>To</span>
                                <input type="date" id="dateTo" name="toDate" value="<c:out value='${toDate}'/>" aria-label="Filter to date">
                            </label>
                            <p id="dateRangeError" class="date-range-error" role="alert" ${empty dateError ? 'hidden' : ''}>
                                <c:out value="${empty dateError ? 'From date cannot be later than To date.' : dateError}"/>
                            </p>
                            <button type="button" id="clearDates" class="factory-date-clear" ${empty fromDate and empty toDate ? 'hidden' : ''}>Clear dates</button>
                        </div>
                    </div>

                    <select id="factorySort" name="sort" class="fp-select" aria-label="Sort">
                        <option value="updated-desc" ${selectedSort eq 'updated-desc' ? 'selected' : ''}>Sort: Last updated</option>
                        <option value="device" ${selectedSort eq 'device' ? 'selected' : ''}>Sort: Serial Number</option>
                        <option value="factory" ${selectedSort eq 'factory' ? 'selected' : ''}>Sort: Factory</option>
                        <option value="stage" ${selectedSort eq 'stage' ? 'selected' : ''}>Sort: Stage</option>
                    </select>

                </form>

                <!-- Device Table -->
                <div class="factory-table-card fixed-table-card">

                    <div class="factory-table-wrapper fixed-table-scroll">

                        <table class="factory-table" id="deviceTable">

                            <colgroup>
                                <col class="col-device">
                                <col class="col-factory">
                                <col class="col-factory-serial">
                                <col class="col-stage">
                                <col class="col-status">
                                <col class="col-updated">
                                <col class="col-action">
                            </colgroup>

                            <thead>
                                <tr>
                                    <th>Serial Number</th>
                                    <th>Factory</th>
                                    <th>Factory serial</th>
                                    <th>Current stage</th>
                                    <th>Status</th>
                                    <th>Last updated</th>
                                    <th class="col-action" data-export-ignore>Action</th>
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
                                        data-factory="<c:out value='${device.factoryId}'/>"
                                        data-device-id="<c:out value='${device.deviceId}'/>"
                                        data-stage="${stageNo}">

                                        <td>
                                            <a class="fp-device" href="${pageContext.request.contextPath}/factoryprovising/${device.deviceId}">
                                                <strong><c:out value="${empty device.deviceId ? '—' : device.deviceId}"/></strong>
                                            </a>
                                        </td>

                                        <td><c:out value="${device.factoryId}" default="—"/></td>

                                        <td><c:out value="${empty device.serialNumber ? '—' : device.serialNumber}"/></td>

                                        <td><c:out value="${stageName}"/></td>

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
                                            </div>
                                        </td>

                                        <td class="col-action" data-export-ignore>
                                            <a class="fp-open" href="${pageContext.request.contextPath}/factoryprovising/${device.deviceId}" aria-label="Open serial number">
                                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6"/></svg>
                                            </a>
                                        </td>

                                    </tr>

                                </c:forEach>

                            </tbody>

                        </table>

                        <c:if test="${empty devices}">
                        <div id="emptyMessage" class="factory-empty">
                            <c:choose>
                                <c:when test="${not empty searchTerm or not empty selectedStatus or not empty selectedFactory or not empty selectedStage or not empty fromDate or not empty toDate}">
                                    No devices match the current search or filters.
                                </c:when>
                                <c:otherwise>No devices found.</c:otherwise>
                            </c:choose>
                        </div>
                        </c:if>

                    </div>

                    <c:if test="${totalRecords > 0}">
                    <c:set var="pagerPages" value="${totalPages > 0 ? totalPages : 1}"/>
                    <c:set var="rangeStart" value="${(currentPage - 1) * pageSize + 1}"/>
                    <c:set var="rangeEnd" value="${currentPage * pageSize > totalRecords ? totalRecords : currentPage * pageSize}"/>
                    <div class="grid-pager users-pagination">

                        <div class="pagination-left">
                            <label class="pager-size" for="pageSize">Rows
                                <select id="pageSize" class="grid-page-size">
                                    <c:forEach var="sizeOption" items="${pageSizeOptions}">
                                        <option value="${sizeOption}" ${sizeOption == pageSize ? 'selected' : ''}>${sizeOption}</option>
                                    </c:forEach>
                                </select>
                            </label>
                            <span class="grid-pager-info" id="paginationInfo">
                                Showing <c:out value="${rangeStart}"/>–<c:out value="${rangeEnd}"/> of <c:out value="${totalRecords}"/> records
                            </span>
                        </div>

                        <nav class="page-nav" id="pageNav" aria-label="Pagination"
                             data-current="${currentPage}"
                             data-total="${pagerPages}"></nav>

                    </div>
                    </c:if>

                </div>

            </section>

        </main>
</section>

<script src="${pageContext.request.contextPath}/js/ui-persist.js"></script>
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

// Server-side filters + pagination
(function () {

    const filterForm = document.getElementById("factoryFilterForm");
    const searchInput = document.getElementById("searchInput");
    const statusField = document.getElementById("factoryStatusField");
    const stageFilter = document.getElementById("stageFilter");
    const factorySort = document.getElementById("factorySort");
    const factoryFilter = document.getElementById("factoryFilter");
    const dateFromInput = document.getElementById("dateFrom");
    const dateToInput = document.getElementById("dateTo");
    const clearDatesButton = document.getElementById("clearDates");
    const updatedToggle = document.getElementById("updatedToggle");
    const updatedPanel = document.getElementById("updatedPanel");
    const updatedLabel = document.getElementById("updatedLabel");
    const updatedFilter = document.getElementById("updatedFilter");
    let searchTimer = null;
    let searchRequestId = 0;
    let lastSearchedValue = searchInput ? searchInput.value : "";

    function buildFactoryUrl(overrides) {
        const action = filterForm.getAttribute("action") || window.location.pathname;
        const url = new URL(action, window.location.origin);
        const params = new URLSearchParams(new FormData(filterForm));
        if (overrides) {
            Object.keys(overrides).forEach(function(key) {
                const value = overrides[key];
                if (value === null || value === undefined || value === "") {
                    params.delete(key);
                } else {
                    params.set(key, String(value));
                }
            });
        }
        url.search = params.toString();
        return url;
    }

    function navigate(overrides) {
        window.location.href = buildFactoryUrl(overrides).toString();
    }

    function bindPager() {
        const pageNav = document.getElementById("pageNav");
        if (!pageNav || !window.TablePager) {
            return;
        }
        window.TablePager.render(
            pageNav,
            Number(pageNav.dataset.current) || 1,
            Number(pageNav.dataset.total) || 1,
            function (page) {
                navigate({ page: String(page) });
            }
        );
    }

    function bindPageSize() {
        const pageSizeSelect = document.getElementById("pageSize");
        if (!pageSizeSelect) {
            return;
        }
        pageSizeSelect.onchange = function() {
            const sizeField = filterForm.querySelector('input[name="size"]');
            if (sizeField) {
                sizeField.value = this.value;
            }
            navigate({ size: this.value, page: "1" });
        };
    }

    function formatDates() {
        document.querySelectorAll(".device-last-updated").forEach(function(element) {
            const date = parseEpochDate(element.getAttribute("data-date"));
            if (!date) {
                return;
            }
            element.textContent = formatIndiaDateTime(date);
        });
    }

    function restoreSearchFocus() {
        if (!searchInput) {
            return;
        }
        searchInput.focus();
        try {
            const end = searchInput.value.length;
            searchInput.setSelectionRange(end, end);
        } catch (e) {
            // ignore
        }
    }

    function refreshFactoryResults(searchValue) {
        const requestId = ++searchRequestId;
        const url = buildFactoryUrl({
            search: searchValue == null ? "" : searchValue,
            page: "1"
        });
        return fetch(url.toString(), {
            credentials: "same-origin",
            headers: {
                "X-Requested-With": "XMLHttpRequest",
                "Accept": "text/html"
            }
        }).then(function(response) {
            if (requestId !== searchRequestId) {
                return null;
            }
            if (response.redirected && /\/login(\?|$)/i.test(response.url)) {
                window.location.href = response.url;
                return null;
            }
            if (!response.ok) {
                throw new Error("Factory search failed");
            }
            return response.text();
        }).then(function(html) {
            if (html == null || requestId !== searchRequestId) {
                return;
            }
            const doc = new DOMParser().parseFromString(html, "text/html");
            const newChips = doc.querySelector("#factoryChips");
            const currentChips = document.querySelector("#factoryChips");
            if (newChips && currentChips) {
                currentChips.replaceWith(newChips);
                bindChips();
            }
            const newCard = doc.querySelector(".factory-table-card");
            const currentCard = document.querySelector(".factory-table-card");
            if (!newCard || !currentCard) {
                window.location.href = url.toString();
                return;
            }
            currentCard.replaceWith(newCard);
            lastSearchedValue = searchValue == null ? "" : searchValue;
            history.replaceState(null, "", url.pathname + url.search);
            bindPageSize();
            bindPager();
            formatDates();
            restoreSearchFocus();
        }).catch(function() {
            if (requestId === searchRequestId) {
                filterForm.submit();
            }
        });
    }

    function bindChips() {
        document.querySelectorAll("#factoryChips .fp-chip").forEach(function(chip) {
            chip.onclick = function() {
                const value = chip.getAttribute("data-value") || "";
                if (statusField) {
                    statusField.value = value;
                }
                if (window.UiPersist) {
                    window.UiPersist.set("status", value || null);
                }
                navigate({ status: value, page: "1" });
            };
        });
    }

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

    bindChips();
    bindPageSize();
    bindPager();
    updateUpdatedLabel();

    if (factoryFilter) {
        factoryFilter.addEventListener("change", function() {
            navigate({ factory: factoryFilter.value, page: "1" });
        });
    }
    if (stageFilter) {
        stageFilter.addEventListener("change", function() {
            navigate({ stage: stageFilter.value, page: "1" });
        });
    }
    if (factorySort) {
        factorySort.addEventListener("change", function() {
            navigate({ sort: factorySort.value, page: "1" });
        });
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
        clearDatesButton.hidden = dateFromInput.value === "" && dateToInput.value === "";
        navigate({ fromDate: dateFromInput.value, toDate: dateToInput.value, page: "1" });
    });
    dateToInput.addEventListener("change", function() {
        updateUpdatedLabel();
        clearDatesButton.hidden = dateFromInput.value === "" && dateToInput.value === "";
        navigate({ fromDate: dateFromInput.value, toDate: dateToInput.value, page: "1" });
    });
    clearDatesButton.addEventListener("click", function() {
        dateFromInput.value = "";
        dateToInput.value = "";
        clearDatesButton.hidden = true;
        updateUpdatedLabel();
        navigate({ fromDate: "", toDate: "", page: "1" });
    });

    if (searchInput) {
        searchInput.addEventListener("input", function() {
            window.clearTimeout(searchTimer);
            searchTimer = window.setTimeout(function() {
                const nextValue = searchInput.value;
                if (nextValue === lastSearchedValue) {
                    return;
                }
                refreshFactoryResults(nextValue);
            }, 350);
        });
        searchInput.addEventListener("keydown", function(event) {
            if (event.key === "Enter") {
                event.preventDefault();
                window.clearTimeout(searchTimer);
                refreshFactoryResults(searchInput.value);
            }
        });
    }

    const generateLotForm = document.getElementById("generateLotForm");
    if (generateLotForm) {
        generateLotForm.addEventListener("submit", function(event) {
            const batch = generateLotForm.getAttribute("data-batch") || "";
            if (!window.confirm("Generate lot " + batch + " with 10 serial numbers?")) {
                event.preventDefault();
            }
        });
    }

    const factoryExport = document.getElementById("factoryExport");
    if (factoryExport) {
        factoryExport.addEventListener("click", function() {
            const table = document.getElementById("deviceTable");
            if (!table || !table.tHead || !table.tBodies[0]) {
                return;
            }
            const headers = Array.prototype.filter.call(table.tHead.rows[0].cells, function(cell) {
                return !cell.hasAttribute("data-export-ignore") && cell.textContent.trim();
            }).map(function(cell) { return cell.textContent.trim(); });
            const indexes = [];
            Array.prototype.forEach.call(table.tHead.rows[0].cells, function(cell, index) {
                if (!cell.hasAttribute("data-export-ignore") && cell.textContent.trim()) indexes.push(index);
            });
            const body = Array.prototype.filter.call(table.tBodies[0].rows, function(row) {
                return row.classList.contains("device-row");
            }).map(function(row) {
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
