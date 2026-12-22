<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html>
<head>
    <title><c:out value="${reportTitle}"/> | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=57">


    <style>
        .report-status {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
            background: #e8f5ed;
            color: #168044;
        }

        .report-status.warning {
            background: #fff4df;
            color: #a66b00;
        }

        .report-status.danger {
            background: #fdeaea;
            color: #c0392b;
        }

        .report-status.neutral {
            background: #eef0f3;
            color: #596579;
        }

        .report-data-table th[data-sortable="true"] {
            cursor: pointer;
            user-select: none;
            white-space: nowrap;
        }

        .report-data-table th[data-sortable="true"]:hover {
            background: #edf2fa;
        }

        .sort-indicator {
            margin-left: 5px;
            color: #64748b;
            font-size: 11px;
        }

        .report-filters select {
            min-width: 150px;
        }
    </style>
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="reports-section fixed-table-page">
                <c:set var="reportViewer" value="${not empty userRole and fn:contains(fn:toLowerCase(userRole), 'view')}"/>

                <div class="report-pagebar">
                <nav class="report-breadcrumb" aria-label="Breadcrumb">
                    <a href="${pageContext.request.contextPath}/report">Reports</a>
                    <span aria-hidden="true">›</span>
                    <span><c:out value="${reportTitle}"/></span>
                </nav>

                <!-- Page Heading -->
                <header class="page-head reports-page-heading">
                    <div>
                        <h1><c:out value="${reportTitle}"/></h1>
                        <p><c:out value="${reportDescription}"/></p>
                    </div>

                    <c:choose>
                        <c:when test="${reportViewer}">
                            <p class="report-view-only">View only · export not available</p>
                            <strong id="totalRecords" hidden><c:out value="${totalRecords}"/></strong>
                        </c:when>
                        <c:otherwise>
                            <button type="button" class="report-export" id="reportExport">
                                <svg viewBox="0 0 16 16" aria-hidden="true"><path d="M8 2.5v7M5.2 7.2 8 10l2.8-2.8M3.5 13h9"/></svg>
                                Export Excel
                            </button>
                            <strong id="totalRecords" hidden><c:out value="${totalRecords}"/></strong>
                        </c:otherwise>
                    </c:choose>
                </header>
                </div>
                <div class="report-snack" id="reportSnack" hidden role="status"></div>

                <c:if test="${reportType == 'download'}">
                    <div class="report-stats">
                        <article><span>Attempts</span><strong><c:out value="${dscAttempts}"/></strong><small>Records in this report</small></article>
                        <article><span>Succeeded</span><strong><c:out value="${dscOk}"/></strong><small>Downloaded</small></article>
                        <article class="is-fail"><span>Failed</span><strong><c:out value="${dscFail}"/></strong><small>Download failed</small></article>
                        <article><span>Waiting for DSC</span><strong><c:out value="${dscWait}"/></strong><small>Not downloaded yet</small></article>
                    </div>
                </c:if>

                <c:if test="${reportType == 'failure'}">
                    <div class="report-tabs" role="tablist">
                        <button type="button" data-fail-tab="" class="${empty selectedFailTab ? 'is-on' : ''}">All <span><c:out value="${failAll}"/></span></button>
                        <button type="button" data-fail-tab="provisioning" class="${selectedFailTab eq 'provisioning' ? 'is-on' : ''}">Provisioning <span><c:out value="${failProv}"/></span></button>
                        <button type="button" data-fail-tab="dsc" class="${selectedFailTab eq 'dsc' ? 'is-on' : ''}">DSC downloads <span><c:out value="${failDsc}"/></span></button>
                        <button type="button" data-fail-tab="signing" class="${selectedFailTab eq 'signing' ? 'is-on' : ''}">Signing <span><c:out value="${failSign}"/></span></button>
                    </div>
                </c:if>

                <c:set var="searchPlaceholder" value="Search this report"/>
                <c:if test="${reportType == 'usage'}"><c:set var="searchPlaceholder" value="Search serial number, Subscriber or action"/></c:if>
                <c:if test="${reportType == 'signing'}"><c:set var="searchPlaceholder" value="Search serial number, request, Document Name or Subscriber"/></c:if>
                <c:if test="${reportType == 'download'}"><c:set var="searchPlaceholder" value="Search serial number, device, Subscriber or CA"/></c:if>
                <c:if test="${reportType == 'files'}"><c:set var="searchPlaceholder" value="Search file type, document, serial number or Subscriber"/></c:if>
                <c:if test="${reportType == 'device'}"><c:set var="searchPlaceholder" value="Search serial number, device or factory"/></c:if>
                <c:if test="${reportType == 'provisioning'}"><c:set var="searchPlaceholder" value="Search serial number, device or factory"/></c:if>
                <c:if test="${reportType == 'users'}"><c:set var="searchPlaceholder" value="Search name or email"/></c:if>
                <c:if test="${reportType == 'audit'}"><c:set var="searchPlaceholder" value="Search actor, action or serial number"/></c:if>
                <c:if test="${reportType == 'failure'}"><c:set var="searchPlaceholder" value="Search serial number, device, failure type or details"/></c:if>

                <form class="report-toolbar" id="reportFilterForm" method="get"
                      action="${pageContext.request.requestURI}">
                    <input type="hidden" name="size" value="<c:out value='${pageSize}'/>">
                    <input type="hidden" name="failTab" id="failTabField" value="<c:out value='${selectedFailTab}'/>">

                    <label class="report-search-field">
                        <svg viewBox="0 0 16 16" aria-hidden="true"><circle cx="7" cy="7" r="4.25"/><path d="M10.2 10.2 13 13"/></svg>
                        <input type="search"
                               id="reportSearch"
                               name="search"
                               class="report-search"
                               value="<c:out value='${searchTerm}'/>"
                               placeholder="${searchPlaceholder}"
                               aria-label="${searchPlaceholder}"
                               autocomplete="off"
                               <c:if test="${not empty searchTerm}">autofocus</c:if>>
                    </label>

                    <c:if test="${reportType == 'usage' or reportType == 'files' or reportType == 'device' or reportType == 'provisioning' or reportType == 'failure' or reportType == 'users' or reportType == 'audit' or reportType == 'download' or reportType == 'signing'}">
                        <c:set var="facetLabel" value="Filter"/>
                        <c:if test="${reportType == 'usage' or reportType == 'signing' or reportType == 'files'}"><c:set var="facetLabel" value="Subscriber"/></c:if>
                        <c:if test="${reportType == 'device' or reportType == 'provisioning' or reportType == 'failure'}"><c:set var="facetLabel" value="Factory"/></c:if>
                        <c:if test="${reportType == 'users'}"><c:set var="facetLabel" value="Role"/></c:if>
                        <c:if test="${reportType == 'audit'}"><c:set var="facetLabel" value="Actor"/></c:if>
                        <c:if test="${reportType == 'download'}"><c:set var="facetLabel" value="Certification Authority"/></c:if>
                        <select id="facetFilter" name="facet" class="report-pill" aria-label="${facetLabel}">
                            <option value=""><c:out value="${facetLabel}"/></option>
                            <c:forEach var="option" items="${facetOptions}">
                                <option value="<c:out value='${option}'/>" ${fn:toLowerCase(selectedFacet) eq fn:toLowerCase(option) ? 'selected' : ''}>
                                    <c:out value="${option}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </c:if>

                    <c:if test="${reportType == 'files' or reportType == 'failure'}">
                        <c:set var="stageLabel" value="${reportType == 'failure' ? 'Failure type' : 'File type'}"/>
                        <select id="stageFilter" name="stage" class="report-pill" aria-label="${stageLabel}">
                            <option value=""><c:out value="${stageLabel}"/></option>
                            <c:forEach var="option" items="${stageOptions}">
                                <option value="<c:out value='${option}'/>" ${fn:toLowerCase(selectedStage) eq fn:toLowerCase(option) ? 'selected' : ''}>
                                    <c:out value="${option}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </c:if>

                    <c:if test="${reportType == 'provisioning' or reportType == 'users' or reportType == 'device' or reportType == 'download' or reportType == 'signing' or reportType == 'files'}">
                        <select id="statusFilter" name="status" class="report-pill" aria-label="Status">
                            <option value="">Status</option>
                            <c:choose>
                                <c:when test="${reportType == 'provisioning'}">
                                    <option value="Not Paired" ${fn:toLowerCase(selectedStatus) eq 'not paired' ? 'selected' : ''}>Not Paired</option>
                                    <option value="Paired" ${fn:toLowerCase(selectedStatus) eq 'paired' ? 'selected' : ''}>Paired</option>
                                    <option value="Suspended" ${fn:toLowerCase(selectedStatus) eq 'suspended' ? 'selected' : ''}>Suspended</option>
                                    <option value="Lost" ${fn:toLowerCase(selectedStatus) eq 'lost' ? 'selected' : ''}>Lost</option>
                                </c:when>
                                <c:when test="${reportType == 'users'}">
                                    <option value="Active" ${fn:toLowerCase(selectedStatus) eq 'active' ? 'selected' : ''}>Active</option>
                                    <option value="Suspended" ${fn:toLowerCase(selectedStatus) eq 'suspended' ? 'selected' : ''}>Suspended</option>
                                    <option value="Invited" ${fn:toLowerCase(selectedStatus) eq 'invited' ? 'selected' : ''}>Invited</option>
                                </c:when>
                                <c:when test="${reportType == 'device'}">
                                    <option value="Active" ${fn:toLowerCase(selectedStatus) eq 'active' ? 'selected' : ''}>Active</option>
                                    <option value="Revoked" ${fn:toLowerCase(selectedStatus) eq 'revoked' ? 'selected' : ''}>Revoked</option>
                                </c:when>
                                <c:when test="${reportType == 'download'}">
                                    <option value="Downloaded" ${fn:toLowerCase(selectedStatus) eq 'downloaded' ? 'selected' : ''}>Downloaded</option>
                                    <option value="Download Failed" ${fn:toLowerCase(selectedStatus) eq 'download failed' ? 'selected' : ''}>Download Failed</option>
                                </c:when>
                                <c:when test="${reportType == 'signing'}">
                                    <c:forEach var="statusEntry" items="${signingStatusLabels}">
                                        <option value="<c:out value='${statusEntry.value}'/>" ${fn:toLowerCase(selectedStatus) eq fn:toLowerCase(statusEntry.value) ? 'selected' : ''}>
                                            <c:out value="${statusEntry.value}"/>
                                        </option>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="option" items="${statusOptions}">
                                        <option value="<c:out value='${option}'/>" ${fn:toLowerCase(selectedStatus) eq fn:toLowerCase(option) ? 'selected' : ''}>
                                            <c:out value="${option}"/>
                                        </option>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </select>
                    </c:if>

                    <c:if test="${reportType == 'audit'}">
                        <select id="actionFilter" name="action" class="report-pill" aria-label="Action">
                            <option value="">Action</option>
                            <c:forEach var="option" items="${actionOptions}">
                                <option value="<c:out value='${option}'/>" ${fn:toLowerCase(selectedAction) eq fn:toLowerCase(option) ? 'selected' : ''}>
                                    <c:out value="${option}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </c:if>

                    <c:if test="${reportType != 'device' and reportType != 'users'}">
                        <div class="report-range">
                            <span id="rangeLabel">Date range</span>
                            <input type="date" id="fromDate" name="fromDate" value="<c:out value='${fromDate}'/>" aria-label="From date">
                            <input type="date" id="toDate" name="toDate" value="<c:out value='${toDate}'/>" aria-label="To date">
                            <button type="button" id="clearDates" aria-label="Clear dates" ${empty fromDate and empty toDate ? 'hidden' : ''}>×</button>
                        </div>
                    </c:if>

                    <select id="reportSort" name="sort" class="report-pill" aria-label="Sort">
                        <c:if test="${fn:startsWith(selectedSort, 'col:')}">
                            <option value="<c:out value='${selectedSort}'/>" selected>Sort: Column</option>
                        </c:if>
                        <c:choose>
                            <c:when test="${reportType == 'usage'}">
                                <option value="date-desc" ${selectedSort eq 'date-desc' ? 'selected' : ''}>Sort: Operations</option>
                            </c:when>
                            <c:when test="${reportType == 'device'}">
                                <option value="date-desc" ${selectedSort eq 'date-desc' ? 'selected' : ''}>Sort: Created</option>
                            </c:when>
                            <c:when test="${reportType == 'provisioning'}">
                                <option value="date-desc" ${selectedSort eq 'date-desc' ? 'selected' : ''}>Sort: Last updated</option>
                            </c:when>
                            <c:when test="${reportType == 'users'}">
                                <option value="name-asc" ${selectedSort eq 'name-asc' ? 'selected' : ''}>Sort: Name</option>
                            </c:when>
                            <c:otherwise>
                                <option value="date-desc" ${selectedSort eq 'date-desc' ? 'selected' : ''}>Sort: Newest</option>
                            </c:otherwise>
                        </c:choose>
                        <option value="" ${empty selectedSort ? 'selected' : ''}>Sort: Original</option>
                    </select>

                </form>

                <p id="dateRangeError" class="date-range-error" role="alert" ${empty dateError ? 'hidden' : ''}>
                    <c:out value="${empty dateError ? 'From Date cannot be later than To Date.' : dateError}"/>
                </p>

                <!-- Report Table -->
                <div class="report-table-wrapper fixed-table-card">

                    <div class="fixed-table-scroll">
                    <table class="report-data-table" id="reportTable" data-sort="<c:out value='${selectedSort}'/>">

                        <thead>
                        <tr>

                            <!-- Provisioning Columns -->
                            <c:if test="${reportType == 'provisioning'}">

                                <th data-sortable="true">Serial Number</th>
                                <th data-sortable="true">Model</th>
                                <th data-sortable="true">Factory</th>
                                <th data-sortable="true">Current stage</th>
                                <th data-sortable="true">Status</th>
                                <th data-sortable="true">Last updated</th>

                            </c:if>

                            <c:if test="${reportType == 'users'}">

                                <th data-sortable="true">User</th>
                                <th data-sortable="true">Email</th>
                                <th data-sortable="true">Role</th>
                                <th data-sortable="true">Status</th>
                                <th data-sortable="true">Created</th>
                                <th data-sortable="true">Last login</th>

                            </c:if>

                            <!-- Other Report Columns -->
                            <c:if test="${reportType != 'provisioning' and reportType != 'users'}">

                                <c:choose>

                                    <c:when test="${reportType == 'usage'}">
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Subscriber</th>
                                        <th data-sortable="true">Action</th>
                                        <th data-sortable="true">When</th>
                                    </c:when>

                                    <c:when test="${reportType == 'audit'}">
                                        <th data-sortable="true">Actor</th>
                                        <th data-sortable="true">Action</th>
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">When</th>
                                        <th data-sortable="true">Details</th>
                                    </c:when>

                                    <c:when test="${reportType == 'device'}">
                                        <th data-sortable="true">Device ID</th>
                                        <th data-sortable="true">Model</th>
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Assigned to</th>
                                        <th data-sortable="true">Organisation</th>
                                        <th data-sortable="true">Factory</th>
                                        <th data-sortable="true">State</th>
                                        <th data-sortable="true">Created</th>
                                    </c:when>

                                    <c:when test="${reportType == 'failure'}">
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Device ID</th>
                                        <th data-sortable="true">Model</th>
                                        <th data-sortable="true">Failure type</th>
                                        <th data-sortable="true">Factory</th>
                                        <th data-sortable="true">Date</th>
                                        <th data-sortable="true">Details</th>
                                    </c:when>

                                    <c:when test="${reportType == 'download'}">
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Certificate type</th>
                                        <th data-sortable="true">Certificate serial</th>
                                        <th data-sortable="true">Device model</th>
                                        <th data-sortable="true">Subscriber</th>
                                        <th data-sortable="true">Certification Authority</th>
                                        <th data-sortable="true">Status</th>
                                        <th data-sortable="true">Attempted at</th>
                                        <th data-sortable="true">Error details</th>
                                    </c:when>

                                    <c:when test="${reportType == 'files'}">
                                        <th data-sortable="true">File type</th>
                                        <th data-sortable="true">Document Name</th>
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Subscriber</th>
                                        <th data-sortable="true">Status</th>
                                        <th data-sortable="true">Downloaded at</th>
                                        <th data-sortable="true">Error details</th>
                                    </c:when>

                                    <c:when test="${reportType == 'signing'}">
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Request ID</th>
                                        <th data-sortable="true">Document Name</th>
                                        <th data-sortable="true">Subscriber</th>
                                        <th data-sortable="true">Signing platform</th>
                                        <th data-sortable="true">Status</th>
                                        <th data-sortable="true">Signed at</th>
                                        <th data-sortable="true">Error details</th>
                                    </c:when>

                                </c:choose>

                            </c:if>

                        </tr>
                        </thead>

                        <tbody id="reportTableBody">

                        <c:forEach var="item" items="${reportRows}">

                            <tr>

                                <!-- Provisioning Rows -->
                                <c:if test="${reportType == 'provisioning'}">

                                    <td>
                                        <div class="cell-title"><c:out value="${item.qdsdId}" default="—"/></div>
                                    </td>
                                    <td><c:out value="${item.deviceModel}" default="—"/></td>
                                    <td><c:out value="${item.factory}" default="—"/></td>
                                    <td><c:out value="${item.lifecycle}" default="—"/></td>

                                    <td>
                                        <c:choose>

                                            <c:when test="${item.qdsdStatus eq 'Paired'}">
                                                <span class="status-pill tone-success">Paired</span>
                                            </c:when>

                                            <c:when test="${item.qdsdStatus eq 'Not Paired'}">
                                                <span class="status-pill tone-warning">Not Paired</span>
                                            </c:when>

                                            <c:when test="${item.qdsdStatus eq 'Suspended'}">
                                                <span class="status-pill tone-danger">Suspended</span>
                                            </c:when>

                                            <c:when test="${item.qdsdStatus eq 'Lost'}">
                                                <span class="status-pill tone-neutral">Lost</span>
                                            </c:when>

                                            <c:otherwise>
                                                <span class="status-pill tone-neutral">
                                                    <c:out value="${item.qdsdStatus}" default="—"/>
                                                </span>
                                            </c:otherwise>

                                        </c:choose>
                                    </td>

                                    <td><c:out value="${item.lastUpdate}" default="—"/></td>

                                </c:if>

                                <c:if test="${reportType == 'users'}">

                                    <td><c:out value="${item.subscriberName}" default="—"/></td>
                                    <td><c:out value="${empty item.organization ? '—' : pii.email(item.organization)}"/></td>
                                    <td><c:out value="${item.actionName}" default="—"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${item.status eq 'Active' or item.status eq 'Success' or item.status eq 'Downloaded' or item.status eq 'Paired'}">
                                                <span class="status-pill tone-success"><c:out value="${item.status}"/></span>
                                            </c:when>
                                            <c:when test="${item.status eq 'Invited' or item.status eq 'Pending' or item.status eq 'Not Paired' or item.status eq 'Waiting for DSC'}">
                                                <span class="status-pill tone-warning"><c:out value="${item.status}"/></span>
                                            </c:when>
                                            <c:when test="${item.status eq 'Suspended' or item.status eq 'Failed' or item.status eq 'Error' or item.status eq 'Revoked' or item.status eq 'Download Failed'}">
                                                <span class="status-pill tone-danger"><c:out value="${item.status}"/></span>
                                            </c:when>
                                            <c:when test="${empty item.status}">—</c:when>
                                            <c:otherwise>
                                                <span class="status-pill tone-neutral"><c:out value="${item.status}"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><c:out value="${item.eventDate}" default="—"/></td>
                                    <td><c:out value="${item.signedDate}" default="—"/></td>

                                </c:if>

                                <!-- Other Report Rows -->
                                <c:if test="${reportType != 'provisioning' and reportType != 'users'}">

                                    <c:choose>


                                        <c:when test="${reportType == 'usage'}">

                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.subscriberName}" default="—"/></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.actionName eq 'Document Signed'}">
                                                        <span class="status-pill tone-success">
                                                            <c:out value="${item.actionName}"/>
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${item.actionName eq 'DSC Download Approval Requested'}">
                                                        <span class="status-pill tone-warning">
                                                            <c:out value="${item.actionName}"/>
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${item.actionName eq 'DSC Download Failed' or item.actionName eq 'Signing Failed'}">
                                                        <span class="status-pill tone-danger">
                                                            <c:out value="${item.actionName}"/>
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${item.actionName eq 'QDSD Paired'}">
                                                        <span class="status-pill tone-success">
                                                            <c:out value="${item.actionName}"/>
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-pill tone-neutral">
                                                            <c:out value="${item.actionName}" default="—"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><c:out value="${item.eventDate}" default="—"/></td>

                                        </c:when>

                                        <c:when test="${reportType == 'audit'}">

                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty item.subscriberName}">
                                                        <c:out value="${item.subscriberName}"/>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:out value="${item.actorName}" default="—"/>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.actionName eq 'Document Signed' or item.actionName eq 'QDSD Paired' or item.actionName eq 'Back Office Login'}">
                                                        <span class="status-pill tone-success">
                                                            <c:out value="${item.actionName}"/>
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${item.actionName eq 'DSC Download Failed' or item.actionName eq 'Signing Failed' or item.actionName eq 'Back Office Login Failed'}">
                                                        <span class="status-pill tone-danger">
                                                            <c:out value="${item.actionName}"/>
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-pill tone-neutral">
                                                            <c:out value="${item.actionName}" default="—"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.eventDate}" default="—"/></td>
                                            <td><c:out value="${item.failureReason}" default="—"/></td>

                                        </c:when>


                                        <c:when test="${reportType == 'device'}">

                                            <td><c:out value="${item.deviceId}" default="—"/></td>
                                            <td><c:out value="${item.deviceModel}" default="—"/></td>
                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.subscriberName}" default="—"/></td>
                                            <td><c:out value="${item.organization}" default="—"/></td>
                                            <td><c:out value="${item.factory}" default="—"/></td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.status eq 'Active'}">
                                                        <span class="status-pill tone-success">Active</span>
                                                    </c:when>
                                                    <c:when test="${item.status eq 'Revoked'}">
                                                        <span class="status-pill tone-danger">Revoked</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-pill tone-neutral">
                                                            <c:out value="${item.status}" default="—"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td><c:out value="${item.eventDate}" default="—"/></td>

                                        </c:when>


                                        <c:when test="${reportType == 'failure'}">

                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.deviceId}" default="—"/></td>
                                            <td><c:out value="${item.deviceModel}" default="—"/></td>
                                            <td><c:out value="${item.actionName}" default="—"/></td>
                                            <td><c:out value="${item.factory}" default="—"/></td>
                                            <td><c:out value="${item.eventDate}" default="—"/></td>
                                            <td><c:out value="${item.failureReason}" default="—"/></td>

                                        </c:when>


                                        <c:when test="${reportType == 'download'}">

                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.certificateType}" default="—"/></td>
                                            <td><c:out value="${item.serialNumber}" default="—"/></td>
                                            <td><c:out value="${item.deviceModel}" default="—"/></td>
                                            <td><c:out value="${item.subscriberName}" default="—"/></td>
                                            <td><c:out value="${item.organization}" default="—"/></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.status eq 'Downloaded'}">
                                                        <span class="status-pill tone-success">Downloaded</span>
                                                    </c:when>
                                                    <c:when test="${item.status eq 'Download Failed'}">
                                                        <span class="status-pill tone-danger">Download Failed</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-pill tone-neutral">
                                                            <c:out value="${item.status}" default="—"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><c:out value="${item.eventDate}" default="—"/></td>
                                            <td><c:out value="${item.failureReason}" default="—"/></td>

                                        </c:when>

                                        <c:when test="${reportType == 'files'}">

                                            <td><c:out value="${item.certificateType}" default="—"/></td>
                                            <td><c:out value="${item.documentName}" default="—"/></td>
                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.subscriberName}" default="—"/></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.status eq 'SUCCESS'}">
                                                        <span class="status-pill tone-success">SUCCESS</span>
                                                    </c:when>
                                                    <c:when test="${item.status eq 'FAILURE'}">
                                                        <span class="status-pill tone-danger">FAILURE</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-pill tone-neutral">
                                                            <c:out value="${item.status}" default="—"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><c:out value="${item.eventDate}" default="—"/></td>
                                            <td><c:out value="${item.failureReason}" default="—"/></td>

                                        </c:when>


                                        <c:when test="${reportType == 'signing'}">

                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.transactionId}" default="—"/></td>
                                            <td><c:out value="${item.documentName}" default="—"/></td>
                                            <td><c:out value="${item.subscriberName}" default="—"/></td>
                                            <td><c:out value="${item.signingPlatform}" default="—"/></td>
                                            <td>
                                                <c:set var="signingLabel"
                                                       value="${empty item.status ? '' : signingStatusLabels[item.status]}"/>

                                                <c:choose>

                                                    <%-- Success --%>
                                                    <c:when test="${item.status eq '23'}">
                                                        <span class="status-pill tone-success"><c:out value="${signingLabel}"/></span>
                                                    </c:when>

                                                    <%-- Failed, Declined --%>
                                                    <c:when test="${item.status eq '24' or item.status eq '21'}">
                                                        <span class="status-pill tone-danger"><c:out value="${signingLabel}"/></span>
                                                    </c:when>

                                                    <%-- Expired, Completion Unconfirmed --%>
                                                    <c:when test="${item.status eq '25' or item.status eq '26'}">
                                                        <span class="status-pill tone-warning"><c:out value="${signingLabel}"/></span>
                                                    </c:when>

                                                    <%-- Requested, Approved, Started, or an unknown code --%>
                                                    <c:otherwise>
                                                        <span class="status-pill tone-neutral">
                                                            <c:out value="${empty signingLabel ? item.status : signingLabel}" default="—"/>
                                                        </span>
                                                    </c:otherwise>

                                                </c:choose>
                                            </td>
                                            <td><c:out value="${item.signedDate}" default="—"/></td>
                                            <td><c:out value="${item.failureReason}" default="—"/></td>

                                        </c:when>

                                    </c:choose>

                                </c:if>

                            </tr>

                        </c:forEach>

                        <c:if test="${empty reportRows}">
                        <tr id="noRecordsRow">
                            <td colspan="12" class="no-report-records">
                                <c:choose>
                                    <c:when test="${not empty searchTerm or not empty selectedStatus or not empty selectedFacet or not empty selectedStage or not empty selectedAction or not empty selectedFailTab or not empty fromDate or not empty toDate}">
                                        No report records match the current search or filters.
                                    </c:when>
                                    <c:otherwise>No report records found.</c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                        </c:if>

                        </tbody>

                    </table>
                    </div>

                <c:if test="${totalRecords > 0}">
                <c:set var="pagerPages" value="${totalPages > 0 ? totalPages : 1}"/>
                <c:set var="rangeStart" value="${(currentPage - 1) * pageSize + 1}"/>
                <c:set var="rangeEnd" value="${currentPage * pageSize > totalRecords ? totalRecords : currentPage * pageSize}"/>
                <div class="grid-pager users-pagination" id="reportPagination">

                    <div class="pagination-left">
                        <label class="pager-size" for="pageSize">Rows
                            <select id="pageSize" class="grid-page-size">
                                <c:forEach var="sizeOption" items="${pageSizeOptions}">
                                    <option value="${sizeOption}" ${sizeOption == pageSize ? 'selected' : ''}>${sizeOption}</option>
                                </c:forEach>
                            </select>
                        </label>
                        <span class="grid-pager-info" id="recordRange">
                            <c:choose>
                                <c:when test="${reportType == 'failure'}">
                                    Showing <c:out value="${rangeStart}"/>–<c:out value="${rangeEnd}"/> of <c:out value="${totalRecords}"/> failures
                                </c:when>
                                <c:otherwise>
                                    Showing <c:out value="${rangeStart}"/>–<c:out value="${rangeEnd}"/> of <c:out value="${totalRecords}"/> records
                                </c:otherwise>
                            </c:choose>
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
    });

    const filterForm = document.getElementById("reportFilterForm");
    const searchInput = document.getElementById("reportSearch");
    const failTabField = document.getElementById("failTabField");
    const fromDateInput = document.getElementById("fromDate");
    const toDateInput = document.getElementById("toDate");
    const clearDatesButton = document.getElementById("clearDates");
    const rangeLabel = document.getElementById("rangeLabel");
    let searchTimer = null;
    let searchRequestId = 0;
    let lastSearchedValue = searchInput ? searchInput.value : "";

    function buildReportUrl(overrides) {
        const url = new URL(window.location.pathname, window.location.origin);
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
        window.location.href = buildReportUrl(overrides).toString();
    }

    function paintRangeLabel() {
        if (!rangeLabel || !fromDateInput) {
            return;
        }
        const format = function(value) {
            if (!value) return "";
            const parts = value.split("-");
            const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            return parts[2] + " " + months[Number(parts[1]) - 1] + " " + parts[0];
        };
        const from = format(fromDateInput.value);
        const to = format(toDateInput ? toDateInput.value : "");
        rangeLabel.textContent = from || to ? (from || "…") + " – " + (to || "…") : "Date range";
        if (clearDatesButton) {
            clearDatesButton.hidden = !(fromDateInput.value || (toDateInput && toDateInput.value));
        }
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

    function bindColumns() {
        const table = document.getElementById("reportTable");
        if (!table) {
            return;
        }
        const sort = table.getAttribute("data-sort") || "";
        const match = /^col:(\d+):(asc|desc)$/.exec(sort);
        table.querySelectorAll("th[data-sortable='true']").forEach(function(heading, index) {
            const old = heading.querySelector(".sort-indicator");
            if (old) {
                old.remove();
            }
            if (match && Number(match[1]) === index) {
                const indicator = document.createElement("span");
                indicator.className = "sort-indicator";
                indicator.textContent = match[2] === "asc" ? "▲" : "▼";
                heading.appendChild(indicator);
            }
            heading.onclick = function() {
                const asc = "col:" + index + ":asc";
                const next = sort === asc ? "col:" + index + ":desc" : asc;
                navigate({ sort: next, page: "1" });
            };
        });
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

    function restoreSearchFocus() {
        if (!searchInput) {
            return;
        }
        searchInput.focus();
        try {
            const end = searchInput.value.length;
            searchInput.setSelectionRange(end, end);
        } catch (e) {}
    }

    function refreshReportResults(searchValue) {
        const requestId = ++searchRequestId;
        const url = buildReportUrl({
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
                throw new Error("Report search failed");
            }
            return response.text();
        }).then(function(html) {
            if (html == null || requestId !== searchRequestId) {
                return;
            }
            const doc = new DOMParser().parseFromString(html, "text/html");
            const newWrapper = doc.querySelector(".report-table-wrapper");
            const currentWrapper = document.querySelector(".report-table-wrapper");
            if (!newWrapper || !currentWrapper) {
                window.location.href = url.toString();
                return;
            }
            currentWrapper.replaceWith(newWrapper);
            const totalRecordsDisplay = document.getElementById("totalRecords");
            const newTotal = doc.getElementById("totalRecords");
            if (totalRecordsDisplay && newTotal) {
                totalRecordsDisplay.textContent = newTotal.textContent;
            }
            lastSearchedValue = searchValue == null ? "" : searchValue;
            history.replaceState(null, "", url.pathname + url.search);
            bindColumns();
            bindPageSize();
            bindPager();
            restoreSearchFocus();
        }).catch(function() {
            if (requestId === searchRequestId) {
                filterForm.submit();
            }
        });
    }

    bindColumns();
    bindPageSize();
    bindPager();
    paintRangeLabel();

    ["statusFilter", "actionFilter", "facetFilter", "stageFilter", "reportSort"].forEach(function(id) {
        const el = document.getElementById(id);
        if (!el) {
            return;
        }
        el.addEventListener("change", function() {
            navigate({ page: "1" });
        });
    });

    document.querySelectorAll("[data-fail-tab]").forEach(function(button) {
        button.addEventListener("click", function() {
            const value = button.dataset.failTab || "";
            if (failTabField) {
                failTabField.value = value;
            }
            navigate({ failTab: value, page: "1" });
        });
    });

    if (fromDateInput) {
        fromDateInput.addEventListener("change", function() {
            paintRangeLabel();
            navigate({ fromDate: fromDateInput.value, toDate: toDateInput ? toDateInput.value : "", page: "1" });
        });
    }
    if (toDateInput) {
        toDateInput.addEventListener("change", function() {
            paintRangeLabel();
            navigate({ fromDate: fromDateInput ? fromDateInput.value : "", toDate: toDateInput.value, page: "1" });
        });
    }
    if (clearDatesButton) {
        clearDatesButton.addEventListener("click", function() {
            if (fromDateInput) fromDateInput.value = "";
            if (toDateInput) toDateInput.value = "";
            paintRangeLabel();
            navigate({ fromDate: "", toDate: "", page: "1" });
        });
    }

    if (searchInput) {
        searchInput.addEventListener("input", function() {
            window.clearTimeout(searchTimer);
            searchTimer = window.setTimeout(function() {
                const nextValue = searchInput.value;
                if (nextValue === lastSearchedValue) {
                    return;
                }
                refreshReportResults(nextValue);
            }, 350);
        });
        searchInput.addEventListener("keydown", function(event) {
            if (event.key === "Enter") {
                event.preventDefault();
                window.clearTimeout(searchTimer);
                refreshReportResults(searchInput.value);
            }
        });
    }

    const exportButton = document.getElementById("reportExport");
    const reportSnack = document.getElementById("reportSnack");
    if (exportButton) {
        exportButton.addEventListener("click", function() {
            const url = buildReportUrl({ export: "csv", page: "" });
            const total = document.getElementById("totalRecords");
            if (reportSnack) {
                reportSnack.hidden = false;
                reportSnack.textContent = "Exporting "
                    + (total ? total.textContent.trim() : "")
                    + " records.";
            }
            fetch(url.toString(), {
                credentials: "same-origin",
                headers: {
                    "X-Requested-With": "XMLHttpRequest",
                    "Accept": "text/csv"
                }
            }).then(function(response) {
                if (response.redirected && /\/login(\?|$)/i.test(response.url)) {
                    window.location.href = response.url;
                    return null;
                }
                if (!response.ok) {
                    throw new Error("Export failed");
                }
                const disposition = response.headers.get("Content-Disposition") || "";
                const nameMatch = /filename="([^"]+)"/.exec(disposition);
                const filename = nameMatch ? nameMatch[1] : "report.csv";
                return response.blob().then(function(blob) {
                    return { blob: blob, filename: filename };
                });
            }).then(function(file) {
                if (!file) {
                    return;
                }
                const link = document.createElement("a");
                link.href = URL.createObjectURL(file.blob);
                link.download = file.filename;
                link.click();
                URL.revokeObjectURL(link.href);
                if (reportSnack) {
                    window.setTimeout(function() { reportSnack.hidden = true; }, 5000);
                }
            }).catch(function() {
                if (reportSnack) {
                    reportSnack.hidden = false;
                    reportSnack.textContent = "Export failed.";
                }
            });
        });
    }

</script>

</body>
</html>
