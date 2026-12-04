<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>QDSD Manager | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=8">


    <style>
        .multi-filter-dropdown {
            position: relative;
            min-width: 180px;
        }

        .multi-filter-button {
            cursor: pointer;
            padding: 10px 14px;
            border: 1px solid #d1d5db;
            border-radius: 6px;
            background: white;
            display: flex;
            justify-content: space-between;
            align-items: center;
            list-style: none;
        }

        .multi-filter-button::-webkit-details-marker {
            display: none;
        }

        .multi-filter-menu {
            position: absolute;
            top: calc(100% + 5px);
            left: 0;
            width: 230px;
            max-height: 350px;
            overflow-y: auto;
            background: white;
            border: 1px solid #d1d5db;
            border-radius: 6px;
            padding: 12px;
            z-index: 1000;
            box-shadow: 0 4px 12px rgba(0,0,0,0.12);
        }

        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 9px;
        }

        .filter-group strong {
            margin-bottom: 4px;
        }

        .filter-group label {
            display: flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
        }

        .filter-group input[type="radio"] {
            cursor: pointer;
        }

        .filter-divider {
            border-top: 1px solid #e5e7eb;
            margin: 12px 0;
        }

        #qdsd-grid tr.data-row {
            cursor: pointer;
        }
    </style>
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="qdsd-section">

                <!-- Page Heading -->
                <header class="page-head">
                    <div>
                        <h1>QDSD Manager</h1>
                        <p>Find a QDSD and see where it is in pairing, DSC download and signing.</p>
                    </div>
                    <div class="bo-actions">
                        <button class="bo-btn" type="button" id="qdsdExport">Export Excel</button>
                    </div>
                </header>

                <div class="bo-chips" id="qdsdChips">
                    <button class="bo-chip${empty selectedPairingStatus and empty selectedDownloadStatus and empty selectedQdsdStatus ? ' is-on' : ''}"
                            type="button" data-field="" data-value="">All</button>
                    <button class="bo-chip${selectedQdsdStatus eq 'Ready' ? ' is-on' : ''}"
                            type="button" data-field="qdsdStatus" data-value="Ready">Ready</button>
                    <button class="bo-chip${selectedQdsdStatus eq 'Waiting for DSC' ? ' is-on' : ''}"
                            type="button" data-field="qdsdStatus" data-value="Waiting for DSC">Waiting for DSC</button>
                    <button class="bo-chip${selectedDownloadStatus eq 'Download Failed' ? ' is-on' : ''}"
                            type="button" data-field="downloadStatus" data-value="Download Failed">Download failed</button>
                    <button class="bo-chip${selectedPairingStatus eq 'Not Paired' ? ' is-on' : ''}"
                            type="button" data-field="pairingStatus" data-value="Not Paired">Not paired</button>
                    <button class="bo-chip${selectedQdsdStatus eq 'Suspended' ? ' is-on' : ''}"
                            type="button" data-field="qdsdStatus" data-value="Suspended">Suspended</button>
                </div>

                <!-- Search and Filter -->
                <form class="qdsd-toolbar toolbar"
                      action="${pageContext.request.contextPath}/qdsdmanager"
                      method="get">

                    <input type="hidden" name="size" value="<c:out value='${pageSize}'/>">

                    <!-- Search -->
                    <div class="qdsd-search">

                        <svg viewBox="0 0 24 24" aria-hidden="true">
                            <circle cx="10.8" cy="10.8" r="6.8"/>
                            <path d="m16 16 5 5"/>
                        </svg>

                        <input type="search"
                               name="search"
                               value="<c:out value='${searchTerm}'/>"
                               placeholder="Search by ID, user, or organization"
                               aria-label="Search QDSD records">
                    </div>

                    <!-- Status Filter -->
                    <div class="qdsd-filter">

                        <details class="multi-filter-dropdown">

                            <summary class="multi-filter-button">
                                Filter by status
                                <span>&#9662;</span>
                            </summary>

                            <div class="multi-filter-menu">

                                <!-- Pairing Status -->
                                <div class="filter-group">

                                    <strong>Pairing status</strong>

                                    <label>
                                        <input type="radio"
                                               name="pairingStatus"
                                               value=""
                                               ${empty selectedPairingStatus ? 'checked' : ''}>
                                        All
                                    </label>

                                    <c:forEach var="option" items="${pairingStatusOptions}">
                                        <label>
                                            <input type="radio"
                                                   name="pairingStatus"
                                                   value="<c:out value='${option}'/>"
                                                   ${selectedPairingStatus eq option ? 'checked' : ''}>
                                            <c:out value="${option}"/>
                                        </label>
                                    </c:forEach>

                                </div>

                                <div class="filter-divider"></div>

                                <!-- Download Status -->
                                <div class="filter-group">

                                    <strong>Download status</strong>

                                    <label>
                                        <input type="radio"
                                               name="downloadStatus"
                                               value=""
                                               ${empty selectedDownloadStatus ? 'checked' : ''}>
                                        All
                                    </label>

                                    <c:forEach var="option" items="${downloadStatusOptions}">
                                        <label>
                                            <input type="radio"
                                                   name="downloadStatus"
                                                   value="<c:out value='${option}'/>"
                                                   ${selectedDownloadStatus eq option ? 'checked' : ''}>
                                            <c:out value="${option}"/>
                                        </label>
                                    </c:forEach>

                                </div>

                                <div class="filter-divider"></div>

                                <!-- QDSD Status -->
                                <div class="filter-group">

                                    <strong>QDSD status</strong>

                                    <label>
                                        <input type="radio"
                                               name="qdsdStatus"
                                               value=""
                                               ${empty selectedQdsdStatus ? 'checked' : ''}>
                                        All
                                    </label>

                                    <c:forEach var="option" items="${qdsdStatusOptions}">
                                        <label>
                                            <input type="radio"
                                                   name="qdsdStatus"
                                                   value="<c:out value='${option}'/>"
                                                   ${selectedQdsdStatus eq option ? 'checked' : ''}>
                                            <c:out value="${option}"/>
                                        </label>
                                    </c:forEach>

                                </div>

                            </div>
                        </details>

                    </div>

                    <!-- Date Range Filter -->
                    <div class="qdsd-date-filter">
                        <label class="qdsd-date-field">
                            <span>From Date</span>
                            <input type="date" name="fromDate" class="qdsd-date-input" value="<c:out value='${fromDate}'/>" aria-label="Filter from date">
                        </label>
                        <label class="qdsd-date-field">
                            <span>To Date</span>
                            <input type="date" name="toDate" class="qdsd-date-input" value="<c:out value='${toDate}'/>" aria-label="Filter to date">
                        </label>
                        <button type="button" class="qdsd-date-clear" id="clearQdsdDates">Clear Dates</button>
                    </div>

                    <a href="${pageContext.request.contextPath}/qdsdmanager"
                       class="qdsd-reset-button">
                        Reset
                    </a>

                </form>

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

                    <div class="qdsd-table-heading">
                        <div>
                            <h2>Qualified Digital Signing Devices</h2>
                            <p>
                                <c:out value="${totalRecords}"/> devices found
                            </p>
                        </div>
                    </div>

                    <div class="qdsd-table-scroll">

                        <table class="qdsd-table">

                            <thead>
                                <tr>
                                    <th>QDSD ID</th>
                                    <th>Serial Number</th>
                                    <th>Assigned User</th>
                                    <th>Organization</th>
                                    <th>Pairing</th>
                                    <th>Download</th>
                                    <th>QDSD Status</th>
                                    <th>Last Used</th>
                                    <th data-export-ignore>Action</th>
                                </tr>
                            </thead>

                            <tbody>

                                <c:choose>

                                    <c:when test="${not empty qdsdList}">

                                        <c:forEach var="qdsd" items="${qdsdList}">

                                            <tr class="data-row">

                                                <td class="qdsd-id">
                                                    <c:out value="${qdsd.qdsdId}"/>
                                                </td>

                                                <td>
                                                    <c:out value="${qdsd.serialNumber}"
                                                           default="—"/>
                                                </td>

                                                <td>
                                                    <c:out value="${qdsd.assignedUser}"
                                                           default="—"/>
                                                </td>

                                                <td>
                                                    <c:out value="${qdsd.organization}"
                                                           default="—"/>
                                                </td>

                                                <td>
                                                    <span class="status-pill"
                                                          data-status="<c:out value='${qdsd.pairingStatus}'/>">
                                                        <c:out value="${qdsd.pairingStatus}"
                                                               default="—"/>
                                                    </span>
                                                </td>

                                                <td>
                                                    <span class="status-pill"
                                                          data-status="<c:out value='${qdsd.downloadStatus}'/>">
                                                        <c:out value="${qdsd.downloadStatus}"
                                                               default="—"/>
                                                    </span>
                                                </td>

                                                <td>
                                                    <span class="status-pill"
                                                          data-status="<c:out value='${qdsd.qdsdStatus}'/>">
                                                        <c:out value="${qdsd.qdsdStatus}"
                                                               default="—"/>
                                                    </span>
                                                </td>

                                                <td>
                                                    <c:out value="${qdsd.lastUsed}"
                                                           default="—"/>
                                                </td>

                                                <td>
                                                    <a class="qdsd-view-link"
                                                       href="${pageContext.request.contextPath}/qdsdmanager/details/${qdsd.id}">
                                                        View
                                                    </a>
                                                </td>

                                            </tr>

                                        </c:forEach>

                                    </c:when>

                                    <c:otherwise>

                                        <tr>
                                            <td colspan="9" class="qdsd-empty">
                                                No QDSD records found.
                                            </td>
                                        </tr>

                                    </c:otherwise>

                                </c:choose>

                            </tbody>

                        </table>

                    </div>

                    <!-- Pagination -->
                    <c:if test="${totalPages > 0}">
                        <div class="qdsd-pagination">

                            <div class="qdsd-page-size">
                                <label for="qdsdPageSize">Page Size:</label>
                                <select id="qdsdPageSize">
                                    <c:forEach var="sizeOption" items="${pageSizeOptions}">
                                        <option value="${sizeOption}" ${sizeOption == pageSize ? 'selected' : ''}>${sizeOption}</option>
                                    </c:forEach>
                                </select>
                            </div>

                            <span class="qdsd-pagination-info">
                                <c:choose>
                                    <c:when test="${totalRecords > 0}">
                                        <c:out value="${(currentPage - 1) * pageSize + 1}"/> to
                                        <c:out value="${currentPage * pageSize > totalRecords ? totalRecords : currentPage * pageSize}"/> of
                                        <c:out value="${totalRecords}"/>
                                    </c:when>
                                    <c:otherwise>0 to 0 of 0</c:otherwise>
                                </c:choose>
                            </span>

                            <div class="qdsd-pagination-actions">

                                <c:url var="firstPageUrl" value="/qdsdmanager">
                                    <c:param name="page" value="1"/>
                                    <c:param name="search" value="${searchTerm}"/>
                                    <c:param name="size" value="${pageSize}"/>
                                    <c:if test="${not empty fromDate}">
                                        <c:param name="fromDate" value="${fromDate}"/>
                                    </c:if>
                                    <c:if test="${not empty toDate}">
                                        <c:param name="toDate" value="${toDate}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedPairingStatus}">
                                        <c:param name="pairingStatus" value="${selectedPairingStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedDownloadStatus}">
                                        <c:param name="downloadStatus" value="${selectedDownloadStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedQdsdStatus}">
                                        <c:param name="qdsdStatus" value="${selectedQdsdStatus}"/>
                                    </c:if>
                                </c:url>
                                <c:choose>
                                    <c:when test="${currentPage <= 1}">
                                        <span class="pagination-link disabled" aria-disabled="true"
                                              aria-label="First page" title="First page">|&lt;</span>
                                    </c:when>
                                    <c:otherwise>
                                        <a class="pagination-link"
                                           href="${firstPageUrl}" aria-label="First page" title="First page">|&lt;</a>
                                    </c:otherwise>
                                </c:choose>

                                <c:url var="previousUrl" value="/qdsdmanager">
                                    <c:param name="page" value="${currentPage > 1 ? currentPage - 1 : 1}"/>
                                    <c:param name="search" value="${searchTerm}"/>
                                    <c:param name="size" value="${pageSize}"/>
                                    <c:if test="${not empty fromDate}">
                                        <c:param name="fromDate" value="${fromDate}"/>
                                    </c:if>
                                    <c:if test="${not empty toDate}">
                                        <c:param name="toDate" value="${toDate}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedPairingStatus}">
                                        <c:param name="pairingStatus" value="${selectedPairingStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedDownloadStatus}">
                                        <c:param name="downloadStatus" value="${selectedDownloadStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedQdsdStatus}">
                                        <c:param name="qdsdStatus" value="${selectedQdsdStatus}"/>
                                    </c:if>
                                </c:url>
                                <c:choose>
                                    <c:when test="${currentPage <= 1}">
                                        <span class="pagination-link disabled" aria-disabled="true"
                                              aria-label="Previous page" title="Previous page">&lt;</span>
                                    </c:when>
                                    <c:otherwise>
                                        <a class="pagination-link"
                                           href="${previousUrl}" aria-label="Previous page" title="Previous page">&lt;</a>
                                    </c:otherwise>
                                </c:choose>

                                <span class="qdsd-current-page">
                                    Page <c:out value="${currentPage}"/> of <c:out value="${totalPages}"/>
                                </span>

                                <c:url var="nextUrl" value="/qdsdmanager">
                                    <c:param name="page" value="${currentPage < totalPages ? currentPage + 1 : totalPages}"/>
                                    <c:param name="search" value="${searchTerm}"/>
                                    <c:param name="size" value="${pageSize}"/>
                                    <c:if test="${not empty fromDate}">
                                        <c:param name="fromDate" value="${fromDate}"/>
                                    </c:if>
                                    <c:if test="${not empty toDate}">
                                        <c:param name="toDate" value="${toDate}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedPairingStatus}">
                                        <c:param name="pairingStatus" value="${selectedPairingStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedDownloadStatus}">
                                        <c:param name="downloadStatus" value="${selectedDownloadStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedQdsdStatus}">
                                        <c:param name="qdsdStatus" value="${selectedQdsdStatus}"/>
                                    </c:if>
                                </c:url>
                                <c:choose>
                                    <c:when test="${currentPage >= totalPages}">
                                        <span class="pagination-link disabled" aria-disabled="true"
                                              aria-label="Next page" title="Next page">&gt;</span>
                                    </c:when>
                                    <c:otherwise>
                                        <a class="pagination-link"
                                           href="${nextUrl}" aria-label="Next page" title="Next page">&gt;</a>
                                    </c:otherwise>
                                </c:choose>

                                <c:url var="lastPageUrl" value="/qdsdmanager">
                                    <c:param name="page" value="${totalPages}"/>
                                    <c:param name="search" value="${searchTerm}"/>
                                    <c:param name="size" value="${pageSize}"/>
                                    <c:if test="${not empty fromDate}">
                                        <c:param name="fromDate" value="${fromDate}"/>
                                    </c:if>
                                    <c:if test="${not empty toDate}">
                                        <c:param name="toDate" value="${toDate}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedPairingStatus}">
                                        <c:param name="pairingStatus" value="${selectedPairingStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedDownloadStatus}">
                                        <c:param name="downloadStatus" value="${selectedDownloadStatus}"/>
                                    </c:if>
                                    <c:if test="${not empty selectedQdsdStatus}">
                                        <c:param name="qdsdStatus" value="${selectedQdsdStatus}"/>
                                    </c:if>
                                </c:url>
                                <c:choose>
                                    <c:when test="${currentPage >= totalPages}">
                                        <span class="pagination-link disabled" aria-disabled="true"
                                              aria-label="Last page" title="Last page">&gt;|</span>
                                    </c:when>
                                    <c:otherwise>
                                        <a class="pagination-link"
                                           href="${lastPageUrl}" aria-label="Last page" title="Last page">&gt;|</a>
                                    </c:otherwise>
                                </c:choose>

                            </div>
                        </div>
                    </c:if>

                </div>

            </section>

        </main>
</section>

<script>

    // User menu
    function toggleUserMenu() {

        const menu = document.getElementById("logoutMenu");

        menu.hidden = !menu.hidden;
    }

    // Close user menu when clicking outside
    document.addEventListener("click", function(event) {

        const menu = document.getElementById("logoutMenu");
        const userMenu = document.querySelector(".user-menu");

        if (!userMenu.contains(event.target)) {
            menu.hidden = true;
        }

    });

    const qdsdPageSize = document.getElementById("qdsdPageSize");
    if (qdsdPageSize) {
        qdsdPageSize.addEventListener("change", function() {
            const params = new URLSearchParams(window.location.search);
            params.set("size", this.value);
            params.set("page", "1");
            window.location.search = params.toString();
        });
    }

    const qdsdFilterForm = document.querySelector(".qdsd-toolbar");

    document.getElementById("clearQdsdDates").addEventListener("click", function() {
        qdsdFilterForm.querySelector('[name="fromDate"]').value = "";
        qdsdFilterForm.querySelector('[name="toDate"]').value = "";
        qdsdFilterForm.submit();
    });

    qdsdFilterForm.querySelectorAll('input[type="radio"], input[type="date"]').forEach(function(input) {
        input.addEventListener("change", function() {
            qdsdFilterForm.submit();
        });
    });

    function selectQdsdRadio(name, value) {
        const radios = qdsdFilterForm.querySelectorAll('input[name="' + name + '"]');
        let matched = false;
        radios.forEach(function(radio) {
            const on = radio.value === value;
            radio.checked = on;
            if (on) {
                matched = true;
            }
        });
        if (!matched) {
            const all = qdsdFilterForm.querySelector('input[name="' + name + '"][value=""]');
            if (all) {
                all.checked = true;
            }
        }
    }

    document.querySelectorAll("#qdsdChips .bo-chip").forEach(function(chip) {
        chip.addEventListener("click", function() {
            const field = chip.getAttribute("data-field");
            const value = chip.getAttribute("data-value") || "";
            ["pairingStatus", "downloadStatus", "qdsdStatus"].forEach(function(name) {
                selectQdsdRadio(name, name === field ? value : "");
            });
            qdsdFilterForm.submit();
        });
    });

    document.querySelectorAll("#qdsd-grid tbody tr.data-row").forEach(function(row) {
        row.addEventListener("click", function(event) {
            if (event.target.closest("a, button")) {
                return;
            }
            const link = row.querySelector("a.qdsd-view-link");
            if (link) {
                window.location.href = link.href;
            }
        });
    });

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

    const qdsdSearch = qdsdFilterForm.querySelector('input[type="search"]');
    let qdsdSearchTimer;
    qdsdSearch.addEventListener("input", function() {
        clearTimeout(qdsdSearchTimer);
        qdsdSearchTimer = setTimeout(function() {
            qdsdFilterForm.submit();
        }, 400);
    });

</script>

</body>
</html>