<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>QDSD Manager | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=37">
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="qdsd-section">

                <header class="qdsd-bar">
                    <div class="qdsd-heading">
                        <h1>QDSD Manager</h1>
                        <p>Find a QDSD and see where it is in pairing, DSC download and signing.</p>
                    </div>
                    <button class="qdsd-export" type="button" id="qdsdExport">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="m7 11 5 5 5-5"/><path d="M5 21h14"/></svg>
                        Export Excel
                    </button>
                </header>

                <div class="qdsd-filters">
                    <div class="qdsd-chips" id="qdsdChips">
                        <button class="qdsd-chip${empty selectedPairingStatus and empty selectedDownloadStatus and empty selectedQdsdStatus ? ' is-on' : ''}"
                                type="button" data-field="" data-value="">All <c:out value="${statusCounts['all']}"/></button>
                        <button class="qdsd-chip${selectedQdsdStatus eq 'Ready' ? ' is-on' : ''}"
                                type="button" data-field="qdsdStatus" data-value="Ready">Ready <c:out value="${statusCounts['ready']}"/></button>
                        <button class="qdsd-chip${selectedQdsdStatus eq 'Waiting for DSC' ? ' is-on' : ''}"
                                type="button" data-field="qdsdStatus" data-value="Waiting for DSC">Waiting for DSC <c:out value="${statusCounts['waiting']}"/></button>
                        <button class="qdsd-chip${selectedDownloadStatus eq 'Download Failed' ? ' is-on' : ''}"
                                type="button" data-field="downloadStatus" data-value="Download Failed">Download failed <c:out value="${statusCounts['failed']}"/></button>
                        <button class="qdsd-chip${selectedPairingStatus eq 'Not Paired' ? ' is-on' : ''}"
                                type="button" data-field="pairingStatus" data-value="Not Paired">Not paired <c:out value="${statusCounts['notPaired']}"/></button>
                        <button class="qdsd-chip${selectedQdsdStatus eq 'Suspended' ? ' is-on' : ''}"
                                type="button" data-field="qdsdStatus" data-value="Suspended">Suspended <c:out value="${statusCounts['suspended']}"/></button>
                    </div>

                <form class="qdsd-toolbar"
                      action="${pageContext.request.contextPath}/qdsdmanager"
                      method="get">

                    <input type="hidden" name="size" value="<c:out value='${pageSize}'/>">
                    <input type="hidden" name="pairingStatus" value="<c:out value='${selectedPairingStatus}'/>">
                    <input type="hidden" name="downloadStatus" value="<c:out value='${selectedDownloadStatus}'/>">
                    <input type="hidden" name="qdsdStatus" value="<c:out value='${selectedQdsdStatus}'/>">

                    <label class="qdsd-search">
                        <svg viewBox="0 0 24 24" aria-hidden="true">
                            <circle cx="11" cy="11" r="7"/>
                            <path d="m20 20-3.5-3.5"/>
                        </svg>
                        <input type="search"
                               id="qdsdSearch"
                               name="search"
                               value="<c:out value='${searchTerm}'/>"
                               placeholder="Search serial number or Subscriber"
                               aria-label="Search QDSD records"
                               autocomplete="off"
                               <c:if test="${not empty searchTerm}">autofocus</c:if>>
                        <button class="qdsd-search-clear" type="button" id="clearQdsdSearch"
                                aria-label="Clear search" ${empty searchTerm ? 'hidden' : ''}>×</button>
                    </label>

                    <label class="qdsd-select">
                        <select name="organization" aria-label="Organisation">
                            <option value="">Organisation</option>
                            <c:forEach var="option" items="${organizationOptions}">
                                <option value="<c:out value='${option}'/>" ${selectedOrganization eq option ? 'selected' : ''}>
                                    <c:out value="${option}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </label>

                    <details class="qdsd-select qdsd-date">
                        <summary>
                            <c:choose>
                                <c:when test="${not empty fromDate or not empty toDate}">
                                    Last used:
                                    <c:out value="${fromDate}"/>
                                    <c:if test="${not empty toDate}"> – <c:out value="${toDate}"/></c:if>
                                </c:when>
                                <c:otherwise>Last used</c:otherwise>
                            </c:choose>
                        </summary>
                        <div class="qdsd-date-panel">
                            <label>From
                                <input type="date" name="fromDate" value="<c:out value='${fromDate}'/>">
                            </label>
                            <label>To
                                <input type="date" name="toDate" value="<c:out value='${toDate}'/>">
                            </label>
                            <button type="button" id="clearQdsdDates">Clear dates</button>
                        </div>
                    </details>

                    <c:set var="filtersOn" value="${not empty searchTerm or not empty selectedOrganization or not empty selectedPairingStatus or not empty selectedDownloadStatus or not empty selectedQdsdStatus or not empty fromDate or not empty toDate}"/>
                    <c:if test="${filtersOn}">
                        <a class="qdsd-clear" href="${pageContext.request.contextPath}/qdsdmanager">Clear filters</a>
                    </c:if>

                    <label class="qdsd-select">
                        <select name="sort" aria-label="Sort">
                            <option value="lastUsed" ${selectedSort eq 'lastUsed' ? 'selected' : ''}>Sort: Last used</option>
                            <option value="subscriber" ${selectedSort eq 'subscriber' ? 'selected' : ''}>Sort: Subscriber</option>
                            <option value="qdsd" ${selectedSort eq 'qdsd' ? 'selected' : ''}>Sort: Serial Number</option>
                        </select>
                    </label>
                </form>
                </div>


                <!-- Validation Messages -->
                <c:if test="${not empty dateError}">
                    <p class="qdsd-validation-message" role="alert">
                        <c:out value="${dateError}"/>
                    </p>
                </c:if>

                <c:if test="${param.error eq 'notFound'}">
                    <p class="qdsd-validation-message" role="alert">
                        The requested QDSD record was not found.
                    </p>
                </c:if>

                <!-- QDSD Table -->
                <div class="qdsd-table-card" id="qdsd-grid">
                    <div class="qdsd-table-scroll">
                        <table class="qdsd-table">
                            <thead>
                                <tr>
                                    <th class="col-qdsd">Serial Number</th>
                                    <th>Subscriber</th>
                                    <th class="col-status">Status</th>
                                    <th class="col-used">Last used</th>
                                    <th class="col-menu" data-export-ignore></th>
                                    <th class="col-open" data-export-ignore></th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty qdsdList}">
                                        <c:forEach var="qdsd" items="${qdsdList}">
                                            <c:set var="rawId" value="${empty qdsd.qdsdId ? '' : qdsd.qdsdId}"/>
                                            <c:set var="chip" value="${qdsd.qdsdStatus}"/>
                                            <c:set var="tone" value="neutral"/>
                                            <c:set var="detail" value="${qdsd.pairingStatus}"/>
                                            <c:choose>
                                                <c:when test="${qdsd.qdsdStatus eq 'Suspended'}">
                                                    <c:set var="chip" value="Suspended"/>
                                                    <c:set var="tone" value="warning"/>
                                                    <c:set var="detail" value="Suspended"/>
                                                </c:when>
                                                <c:when test="${qdsd.pairingStatus eq 'Not Paired' or qdsd.qdsdStatus eq 'UNASSIGNED' or qdsd.qdsdStatus eq 'MANUFACTURING'}">
                                                    <c:set var="chip" value="Not paired"/>
                                                    <c:set var="tone" value="neutral"/>
                                                    <c:set var="detail" value="Waiting for a Subscriber"/>
                                                </c:when>
                                                <c:when test="${qdsd.downloadStatus eq 'Download Failed' or qdsd.qdsdStatus eq 'Error'}">
                                                    <c:set var="chip" value="Download failed"/>
                                                    <c:set var="tone" value="danger"/>
                                                    <c:set var="detail" value="${empty qdsd.pairingStatus ? 'Download failed' : qdsd.pairingStatus} · download failed"/>
                                                </c:when>
                                                <c:when test="${qdsd.qdsdStatus eq 'Waiting for DSC' or qdsd.downloadStatus eq 'Pending'}">
                                                    <c:set var="chip" value="Waiting for DSC"/>
                                                    <c:set var="tone" value="info"/>
                                                    <c:set var="detail" value="${empty qdsd.pairingStatus ? 'Download not started' : qdsd.pairingStatus} · download not started"/>
                                                </c:when>
                                                <c:when test="${qdsd.qdsdStatus eq 'Ready' or qdsd.downloadStatus eq 'Downloaded'}">
                                                    <c:set var="chip" value="Ready"/>
                                                    <c:set var="tone" value="success"/>
                                                    <c:set var="detail" value="${empty qdsd.pairingStatus ? 'DSC downloaded' : qdsd.pairingStatus} · DSC downloaded"/>
                                                </c:when>
                                            </c:choose>
                                            <c:set var="detailHref" value="${pageContext.request.contextPath}/qdsdmanager/details/${qdsd.id}"/>
                                            <tr class="data-row">
                                                <td>
                                                    <a class="qdsd-view-link qdsd-id" href="${detailHref}">
                                                        <strong><c:out value="${empty rawId ? '—' : rawId}"/></strong>
                                                    </a>
                                                </td>
                                                <td>
                                                    <div class="qdsd-person">
                                                        <strong><c:out value="${empty qdsd.assignedUser ? 'Unassigned' : qdsd.assignedUser}"/></strong>
                                                        <span><c:out value="${empty qdsd.organization ? 'No organisation' : qdsd.organization}"/></span>
                                                    </div>
                                                </td>
                                                <td>
                                                    <div class="qdsd-status">
                                                        <span class="qdsd-pill is-${tone}"><i></i><c:out value="${chip}"/></span>
                                                        <span><c:out value="${detail}"/></span>
                                                    </div>
                                                </td>
                                                <td class="qdsd-used"><c:out value="${empty qdsd.lastUsed ? '—' : qdsd.lastUsed}"/></td>
                                                <td class="col-menu" data-export-ignore>
                                                    <c:if test="${empty userRole or not fn:containsIgnoreCase(userRole, 'viewer')}">
                                                        <div class="qdsd-menu">
                                                            <button type="button" class="qdsd-more" aria-label="More actions" aria-expanded="false">
                                                                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="5" r="1.4"/><circle cx="12" cy="12" r="1.4"/><circle cx="12" cy="19" r="1.4"/></svg>
                                                            </button>
                                                            <div class="qdsd-menu-panel" hidden role="menu">
                                                                <a role="menuitem" href="${detailHref}">
                                                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6S2 12 2 12z"/><circle cx="12" cy="12" r="2.5"/></svg>
                                                                    View details
                                                                </a>
                                                            </div>
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td class="col-open" data-export-ignore>
                                                    <a class="qdsd-open" href="${detailHref}" aria-label="Open QDSD">
                                                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6"/></svg>
                                                    </a>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="6">
                                                <div class="qdsd-empty">
                                                    <span class="qdsd-empty-icon" aria-hidden="true">
                                                        <svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
                                                    </span>
                                                    <strong>
                                                        <c:choose>
                                                            <c:when test="${not empty searchTerm}">No QDSDs match “<c:out value="${searchTerm}"/>”</c:when>
                                                            <c:when test="${filtersOn}">No QDSDs match these filters</c:when>
                                                            <c:otherwise>No QDSD records found.</c:otherwise>
                                                        </c:choose>
                                                    </strong>
                                                    <c:if test="${filtersOn}">
                                                        <p>Check the serial number, or clear filters to see all <c:out value="${statusCounts['all']}"/> QDSDs.</p>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>

                    <c:if test="${totalRecords > 0}">
                    <c:set var="pagerPages" value="${totalPages > 0 ? totalPages : 1}"/>
                    <c:set var="rangeStart" value="${(currentPage - 1) * pageSize + 1}"/>
                    <c:set var="rangeEnd" value="${currentPage * pageSize > totalRecords ? totalRecords : currentPage * pageSize}"/>
                    <div class="grid-pager users-pagination">
                        <span class="grid-pager-info" id="recordInfo">
                            Showing <c:out value="${rangeStart}"/>–<c:out value="${rangeEnd}"/> of <c:out value="${totalRecords}"/> QDSDs
                        </span>
                        <label class="pager-size" for="pageSize">Rows
                            <select id="pageSize" class="grid-page-size">
                                <c:forEach var="sizeOption" items="${pageSizeOptions}">
                                    <option value="${sizeOption}" ${sizeOption == pageSize ? 'selected' : ''}>${sizeOption}</option>
                                </c:forEach>
                            </select>
                        </label>
                        <nav class="page-nav" id="pageNav" aria-label="Pagination"
                             data-current="${currentPage}"
                             data-total="${pagerPages}"></nav>
                    </div>
                    </c:if>
                </div>
                </div>

            </section>

        </main>
</section>

<script src="${pageContext.request.contextPath}/js/table-pager.js"></script>
<script>

    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        menu.hidden = !menu.hidden;
    }

    document.addEventListener("click", function(event) {
        const menu = document.getElementById("logoutMenu");
        const userMenu = document.querySelector(".user-menu");
        if (userMenu && !userMenu.contains(event.target)) {
            menu.hidden = true;
        }
        document.querySelectorAll(".qdsd-menu-panel").forEach(function(item) {
            item.hidden = true;
        });
        document.querySelectorAll(".qdsd-more").forEach(function(item) {
            item.setAttribute("aria-expanded", "false");
        });
    });

    const qdsdFilterForm = document.querySelector(".qdsd-toolbar");
    const qdsdSearch = document.getElementById("qdsdSearch")
        || (qdsdFilterForm && qdsdFilterForm.querySelector('input[type="search"]'));
    const clearSearch = document.getElementById("clearQdsdSearch");
    let searchTimer = null;
    let searchRequestId = 0;
    let lastSearchedValue = qdsdSearch ? qdsdSearch.value : "";

    function setHidden(name, value) {
        const field = qdsdFilterForm.querySelector('input[name="' + name + '"]');
        if (field) {
            field.value = value;
        }
    }

    function buildQdsdUrl(overrides) {
        const action = qdsdFilterForm.getAttribute("action") || window.location.pathname;
        const url = new URL(action, window.location.origin);
        const params = new URLSearchParams(new FormData(qdsdFilterForm));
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

    function bindPageSize() {
        const qdsdPageSize = document.getElementById("pageSize");
        if (!qdsdPageSize) {
            return;
        }
        qdsdPageSize.onchange = function() {
            const sizeField = qdsdFilterForm.querySelector('input[name="size"]');
            if (sizeField) {
                sizeField.value = this.value;
            }
            window.location.href = buildQdsdUrl({ size: this.value, page: "1" }).toString();
        };
    }

    function bindPager() {
        const qdsdPageNav = document.getElementById("pageNav");
        const qdsdPageSize = document.getElementById("pageSize");
        if (!qdsdPageNav || !window.TablePager) {
            return;
        }
        window.TablePager.render(
            qdsdPageNav,
            Number(qdsdPageNav.dataset.current) || 1,
            Number(qdsdPageNav.dataset.total) || 1,
            function (page) {
                const size = qdsdPageSize ? qdsdPageSize.value : undefined;
                window.location.href = buildQdsdUrl({
                    page: String(page),
                    size: size
                }).toString();
            }
        );
    }

    function bindChips() {
        document.querySelectorAll("#qdsdChips .qdsd-chip").forEach(function(chip) {
            chip.onclick = function() {
                const field = chip.getAttribute("data-field");
                const value = chip.getAttribute("data-value") || "";
                ["pairingStatus", "downloadStatus", "qdsdStatus"].forEach(function(name) {
                    setHidden(name, name === field ? value : "");
                });
                qdsdFilterForm.submit();
            };
        });
    }

    function bindRowMenus() {
        document.querySelectorAll(".qdsd-more").forEach(function(button) {
            button.onclick = function(event) {
                event.stopPropagation();
                const panel = button.parentElement.querySelector(".qdsd-menu-panel");
                const open = panel.hidden;
                document.querySelectorAll(".qdsd-menu-panel").forEach(function(item) {
                    item.hidden = true;
                });
                document.querySelectorAll(".qdsd-more").forEach(function(item) {
                    item.setAttribute("aria-expanded", "false");
                });
                panel.hidden = !open;
                button.setAttribute("aria-expanded", open ? "true" : "false");
            };
        });
    }

    function bindRowClicks() {
        document.querySelectorAll("#qdsd-grid tbody tr.data-row").forEach(function(row) {
            row.onclick = function(event) {
                if (event.target.closest("a, button")) {
                    return;
                }
                const link = row.querySelector("a.qdsd-view-link");
                if (link) {
                    window.location.href = link.href;
                }
            };
        });
    }

    function bindGridInteractions() {
        bindPageSize();
        bindPager();
        bindRowMenus();
        bindRowClicks();
    }

    function updateClearFiltersLink(doc, searchValue) {
        const toolbar = qdsdFilterForm;
        if (!toolbar) {
            return;
        }
        const existing = toolbar.querySelector("a.qdsd-clear");
        const org = toolbar.querySelector('[name="organization"]');
        const pairing = toolbar.querySelector('[name="pairingStatus"]');
        const download = toolbar.querySelector('[name="downloadStatus"]');
        const qdsdStatus = toolbar.querySelector('[name="qdsdStatus"]');
        const fromDate = toolbar.querySelector('[name="fromDate"]');
        const toDate = toolbar.querySelector('[name="toDate"]');
        const filtersOn = !!(
            (searchValue && searchValue.trim())
            || (org && org.value)
            || (pairing && pairing.value)
            || (download && download.value)
            || (qdsdStatus && qdsdStatus.value)
            || (fromDate && fromDate.value)
            || (toDate && toDate.value)
        );
        if (filtersOn && !existing) {
            const fromDoc = doc && doc.querySelector("a.qdsd-clear");
            const link = document.createElement("a");
            link.className = "qdsd-clear";
            link.href = fromDoc ? fromDoc.getAttribute("href") : (qdsdFilterForm.getAttribute("action") || "/qdsdmanager");
            link.textContent = "Clear filters";
            const sortLabel = toolbar.querySelector('select[name="sort"]');
            if (sortLabel && sortLabel.closest("label")) {
                toolbar.insertBefore(link, sortLabel.closest("label"));
            } else {
                toolbar.appendChild(link);
            }
        } else if (!filtersOn && existing) {
            existing.remove();
        }
    }

    function restoreSearchFocus() {
        if (!qdsdSearch) {
            return;
        }
        qdsdSearch.focus();
        try {
            const end = qdsdSearch.value.length;
            qdsdSearch.setSelectionRange(end, end);
        } catch (e) {
            // ignore browsers that reject selection on type=search
        }
    }

    function refreshQdsdResults(searchValue, options) {
        const opts = options || {};
        const keepFocus = opts.keepFocus !== false;
        const requestId = ++searchRequestId;
        const url = buildQdsdUrl({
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
                throw new Error("QDSD search failed");
            }
            return response.text();
        }).then(function(html) {
            if (html == null || requestId !== searchRequestId) {
                return;
            }
            const doc = new DOMParser().parseFromString(html, "text/html");
            if (!doc.querySelector("#qdsd-grid")) {
                window.location.href = url.toString();
                return;
            }

            const newChips = doc.querySelector("#qdsdChips");
            const currentChips = document.querySelector("#qdsdChips");
            if (newChips && currentChips) {
                currentChips.replaceWith(newChips);
                bindChips();
            }

            const newGrid = doc.querySelector("#qdsd-grid");
            const currentGrid = document.querySelector("#qdsd-grid");
            if (newGrid && currentGrid) {
                currentGrid.replaceWith(newGrid);
                bindGridInteractions();
            }

            updateClearFiltersLink(doc, searchValue);
            lastSearchedValue = searchValue == null ? "" : searchValue;
            history.replaceState(null, "", url.pathname + url.search);

            if (keepFocus) {
                restoreSearchFocus();
            }
        }).catch(function() {
            if (requestId !== searchRequestId) {
                return;
            }
            // Fall back to a full navigation if fetch fails (e.g. SSO redirect).
            qdsdFilterForm.submit();
        });
    }

    function scheduleLiveSearch() {
        if (!qdsdSearch) {
            return;
        }
        if (clearSearch) {
            clearSearch.hidden = !qdsdSearch.value.trim();
        }
        window.clearTimeout(searchTimer);
        searchTimer = window.setTimeout(function() {
            const nextValue = qdsdSearch.value;
            if (nextValue === lastSearchedValue) {
                return;
            }
            refreshQdsdResults(nextValue, { keepFocus: true });
        }, 350);
    }

    const clearDates = document.getElementById("clearQdsdDates");
    if (clearDates) {
        clearDates.addEventListener("click", function() {
            qdsdFilterForm.querySelector('[name="fromDate"]').value = "";
            qdsdFilterForm.querySelector('[name="toDate"]').value = "";
            qdsdFilterForm.submit();
        });
    }

    qdsdFilterForm.querySelectorAll('select, input[type="date"]').forEach(function(input) {
        input.addEventListener("change", function() {
            qdsdFilterForm.submit();
        });
    });

    bindChips();
    bindGridInteractions();

    if (clearSearch) {
        clearSearch.addEventListener("click", function() {
            qdsdSearch.value = "";
            clearSearch.hidden = true;
            window.clearTimeout(searchTimer);
            refreshQdsdResults("", { keepFocus: true });
        });
    }

    document.getElementById("qdsdExport").addEventListener("click", function() {
        const table = document.querySelector("#qdsd-grid table");
        if (!table || !table.tHead || !table.tBodies[0]) {
            return;
        }
        const headers = [];
        const indexes = [];
        Array.prototype.forEach.call(table.tHead.rows[0].cells, function(cell, index) {
            if (cell.hasAttribute("data-export-ignore") || !cell.textContent.trim()) {
                return;
            }
            headers.push(cell.innerText.replace(/\s+/g, " ").trim());
            indexes.push(index);
        });
        const rows = Array.prototype.filter.call(table.tBodies[0].rows, function(row) {
            return row.classList.contains("data-row") && !row.hidden;
        }).map(function(row) {
            return indexes.map(function(index) {
                const cell = row.cells[index];
                return cell ? cell.innerText.replace(/\s+/g, " ").trim() : "";
            });
        });
        if (!rows.length) {
            return;
        }
        const escapeXml = function(value) {
            return String(value)
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;");
        };
        let xml = '<?xml version="1.0"?>\n<?mso-application progid="Excel.Sheet"?>\n';
        xml += '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">\n';
        xml += '<Worksheet ss:Name="QDSD"><Table>\n';
        const addRow = function(cells) {
            xml += "<Row>";
            cells.forEach(function(cell) {
                xml += '<Cell><Data ss:Type="String">' + escapeXml(cell) + "</Data></Cell>";
            });
            xml += "</Row>\n";
        };
        addRow(headers);
        rows.forEach(addRow);
        xml += "</Table></Worksheet></Workbook>";
        const link = document.createElement("a");
        link.href = URL.createObjectURL(new Blob([xml], { type: "application/vnd.ms-excel" }));
        link.download = "qdsd-manager.xls";
        document.body.appendChild(link);
        link.click();
        link.remove();
    });

    if (qdsdSearch) {
        // Live search uses fetch; chips/org/date still do a normal form submit.
        qdsdSearch.addEventListener("input", scheduleLiveSearch);
        qdsdSearch.addEventListener("keydown", function(event) {
            if (event.key === "Enter") {
                event.preventDefault();
                window.clearTimeout(searchTimer);
                refreshQdsdResults(qdsdSearch.value, { keepFocus: true });
            }
        });
        if (document.activeElement === qdsdSearch) {
            restoreSearchFocus();
        }
    }

</script>

</body>
</html>
