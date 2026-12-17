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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=37">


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

            <section class="reports-section">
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
                            <strong id="totalRecords" hidden><c:out value="${reportRows.size()}"/></strong>
                        </c:when>
                        <c:otherwise>
                            <button type="button" class="report-export" id="reportExport">
                                <svg viewBox="0 0 16 16" aria-hidden="true"><path d="M8 2.5v7M5.2 7.2 8 10l2.8-2.8M3.5 13h9"/></svg>
                                Export Excel
                            </button>
                            <strong id="totalRecords" hidden><c:out value="${reportRows.size()}"/></strong>
                        </c:otherwise>
                    </c:choose>
                </header>
                </div>
                <div class="report-snack" id="reportSnack" hidden role="status"></div>

                <c:if test="${reportType == 'download'}">
                    <c:set var="dscAttempts" value="${0}"/>
                    <c:set var="dscOk" value="${0}"/>
                    <c:set var="dscFail" value="${0}"/>
                    <c:set var="dscWait" value="${0}"/>
                    <c:forEach var="statRow" items="${reportRows}">
                        <c:set var="dscAttempts" value="${dscAttempts + 1}"/>
                        <c:set var="statStatus" value="${empty statRow.status ? '' : fn:toLowerCase(statRow.status)}"/>
                        <c:choose>
                            <c:when test="${fn:contains(statStatus, 'fail')}">
                                <c:set var="dscFail" value="${dscFail + 1}"/>
                            </c:when>
                            <c:when test="${fn:contains(statStatus, 'download')}">
                                <c:set var="dscOk" value="${dscOk + 1}"/>
                            </c:when>
                            <c:otherwise>
                                <c:set var="dscWait" value="${dscWait + 1}"/>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                    <div class="report-stats">
                        <article><span>Attempts</span><strong><c:out value="${dscAttempts}"/></strong><small>Records in this report</small></article>
                        <article><span>Succeeded</span><strong><c:out value="${dscOk}"/></strong><small>Downloaded</small></article>
                        <article class="is-fail"><span>Failed</span><strong><c:out value="${dscFail}"/></strong><small>Download failed</small></article>
                        <article><span>Waiting for DSC</span><strong><c:out value="${dscWait}"/></strong><small>Not downloaded yet</small></article>
                    </div>
                </c:if>

                <c:if test="${reportType == 'failure'}">
                    <c:set var="failProv" value="${0}"/>
                    <c:set var="failDsc" value="${0}"/>
                    <c:set var="failSign" value="${0}"/>
                    <c:forEach var="statRow" items="${reportRows}">
                        <c:set var="statAction" value="${empty statRow.actionName ? '' : fn:toLowerCase(statRow.actionName)}"/>
                        <c:choose>
                            <c:when test="${fn:contains(statAction, 'sign')}">
                                <c:set var="failSign" value="${failSign + 1}"/>
                            </c:when>
                            <c:when test="${fn:contains(statAction, 'download') or fn:contains(statAction, 'dsc')}">
                                <c:set var="failDsc" value="${failDsc + 1}"/>
                            </c:when>
                            <c:otherwise>
                                <c:set var="failProv" value="${failProv + 1}"/>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                    <div class="report-tabs" role="tablist">
                        <button type="button" data-fail-tab="" class="is-on">All <span><c:out value="${failProv + failDsc + failSign}"/></span></button>
                        <button type="button" data-fail-tab="provisioning">Provisioning <span><c:out value="${failProv}"/></span></button>
                        <button type="button" data-fail-tab="dsc">DSC downloads <span><c:out value="${failDsc}"/></span></button>
                        <button type="button" data-fail-tab="signing">Signing <span><c:out value="${failSign}"/></span></button>
                    </div>
                </c:if>

                <c:set var="searchPlaceholder" value="Search this report"/>
                <c:if test="${reportType == 'usage'}"><c:set var="searchPlaceholder" value="Search serial number, device or Subscriber"/></c:if>
                <c:if test="${reportType == 'signing'}"><c:set var="searchPlaceholder" value="Search request, Document Name or Subscriber"/></c:if>
                <c:if test="${reportType == 'download'}"><c:set var="searchPlaceholder" value="Search serial number, device, Subscriber or CA"/></c:if>
                <c:if test="${reportType == 'files'}"><c:set var="searchPlaceholder" value="Search file or user"/></c:if>
                <c:if test="${reportType == 'device'}"><c:set var="searchPlaceholder" value="Search serial number or device"/></c:if>
                <c:if test="${reportType == 'provisioning'}"><c:set var="searchPlaceholder" value="Search serial number, device or factory"/></c:if>
                <c:if test="${reportType == 'users'}"><c:set var="searchPlaceholder" value="Search name or email"/></c:if>
                <c:if test="${reportType == 'audit'}"><c:set var="searchPlaceholder" value="Search actor, action or target"/></c:if>
                <c:if test="${reportType == 'failure'}"><c:set var="searchPlaceholder" value="Search serial number, failure type or details"/></c:if>

                <div class="report-toolbar">

                    <label class="report-search-field">
                        <svg viewBox="0 0 16 16" aria-hidden="true"><circle cx="7" cy="7" r="4.25"/><path d="M10.2 10.2 13 13"/></svg>
                        <input type="search"
                               id="reportSearch"
                               class="report-search"
                               placeholder="${searchPlaceholder}"
                               aria-label="${searchPlaceholder}">
                    </label>

                    <c:if test="${reportType == 'usage'}">
                        <select id="facetFilter" class="report-pill" data-empty="Subscriber" aria-label="Subscriber">
                            <option value="">Subscriber</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'files'}">
                        <select id="facetFilter" class="report-pill" data-empty="File type" aria-label="File type">
                            <option value="">File type</option>
                        </select>
                        <select id="stageFilter" class="report-pill" data-empty="Factory" aria-label="Factory">
                            <option value="">Factory</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'device' or reportType == 'provisioning' or reportType == 'failure'}">
                        <select id="facetFilter" class="report-pill" data-empty="Factory" aria-label="Factory">
                            <option value="">Factory</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'users'}">
                        <select id="facetFilter" class="report-pill" data-empty="Role" aria-label="Role">
                            <option value="">Role</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'audit'}">
                        <select id="facetFilter" class="report-pill" data-empty="Actor" aria-label="Actor">
                            <option value="">Actor</option>
                        </select>
                    </c:if>

                    <c:if test="${reportType == 'provisioning'}">
                        <select id="statusFilter" class="report-pill" aria-label="Status">
                            <option value="">Status</option>
                            <option value="not paired">Not Paired</option>
                            <option value="paired">Paired</option>
                            <option value="suspended">Suspended</option>
                            <option value="lost">Lost</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'users'}">
                        <select id="statusFilter" class="report-pill" aria-label="Status">
                            <option value="">Status</option>
                            <option value="active">Active</option>
                            <option value="inactive">Inactive</option>
                            <option value="pending">Pending</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'device'}">
                        <select id="statusFilter" class="report-pill" aria-label="State">
                            <option value="">State</option>
                            <option value="active">Active</option>
                            <option value="revoked">Revoked</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'usage'}">
                        <select id="statusFilter" class="report-pill" data-empty="Status" data-from="status" aria-label="Status">
                            <option value="">Status</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'download'}">
                        <select id="statusFilter" class="report-pill" aria-label="Status">
                            <option value="">Status</option>
                            <option value="downloaded">Downloaded</option>
                            <option value="download failed">Download Failed</option>
                        </select>
                        <select id="facetFilter" class="report-pill" data-empty="Certification Authority" aria-label="Certification Authority">
                            <option value="">Certification Authority</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'signing'}">
                        <select id="statusFilter" class="report-pill" aria-label="Status">
                            <option value="">Status</option>
                            <c:forEach var="statusEntry" items="${signingStatusLabels}">
                                <option value="${fn:toLowerCase(statusEntry.value)}"><c:out value="${statusEntry.value}"/></option>
                            </c:forEach>
                        </select>
                        <select id="facetFilter" class="report-pill" data-empty="Subscriber" aria-label="Subscriber">
                            <option value="">Subscriber</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'audit'}">
                        <select id="actionFilter" class="report-pill" data-empty="Action" aria-label="Action">
                            <option value="">Action</option>
                        </select>
                    </c:if>
                    <c:if test="${reportType == 'failure'}">
                        <select id="stageFilter" class="report-pill" data-empty="Failure type" aria-label="Failure type">
                            <option value="">Failure type</option>
                        </select>
                    </c:if>

                    <c:if test="${reportType != 'device' and reportType != 'users'}">
                        <div class="report-range">
                            <span id="rangeLabel">Date range</span>
                            <input type="date" id="fromDate" aria-label="From date">
                            <input type="date" id="toDate" aria-label="To date">
                            <button type="button" id="clearDates" aria-label="Clear dates" hidden>×</button>
                        </div>
                    </c:if>

                    <select id="reportSort" class="report-pill" aria-label="Sort">
                        <c:choose>
                            <c:when test="${reportType == 'usage'}">
                                <option value="date-desc">Sort: Operations</option>
                            </c:when>
                            <c:when test="${reportType == 'device'}">
                                <option value="date-desc">Sort: Created</option>
                            </c:when>
                            <c:when test="${reportType == 'provisioning'}">
                                <option value="date-desc">Sort: Last updated</option>
                            </c:when>
                            <c:when test="${reportType == 'users'}">
                                <option value="name-asc">Sort: Name</option>
                            </c:when>
                            <c:otherwise>
                                <option value="date-desc">Sort: Newest</option>
                            </c:otherwise>
                        </c:choose>
                        <option value="">Sort: Original</option>
                    </select>

                </div>

                <p id="dateRangeError" class="date-range-error" role="alert" hidden>
                    From Date cannot be later than To Date.
                </p>

                <!-- Report Table -->
                <div class="report-table-wrapper">

                    <table class="report-data-table">

                        <thead>
                        <tr>

                            <!-- Provisioning Columns -->
                            <c:if test="${reportType == 'provisioning'}">

                                <th data-sortable="true">Serial Number</th>
                                <th data-sortable="true">Model</th>
                                <th data-sortable="true">Current stage</th>
                                <th data-sortable="true">Status</th>
                                <th data-sortable="true">Last updated</th>

                            </c:if>

                            <c:if test="${reportType == 'users'}">

                                <th data-sortable="true">User</th>
                                <th data-sortable="true">Role</th>
                                <th data-sortable="true">Status</th>
                                <th data-sortable="true">Created</th>

                            </c:if>

                            <!-- Other Report Columns -->
                            <c:if test="${reportType != 'provisioning' and reportType != 'users'}">

                                <c:choose>

                                    <c:when test="${reportType == 'usage' or reportType == 'audit'}">
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Action</th>
                                        <th data-sortable="true">When</th>
                                    </c:when>

                                    <c:when test="${reportType == 'device'}">
                                        <th data-sortable="true">Device</th>
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Assigned to</th>
                                        <th data-sortable="true">Organisation</th>
                                        <th data-sortable="true">State</th>
                                        <th data-sortable="true">Created</th>
                                    </c:when>

                                    <c:when test="${reportType == 'failure'}">
                                        <th data-sortable="true">Serial Number</th>
                                        <th data-sortable="true">Failure type</th>
                                        <th data-sortable="true">Factory</th>
                                        <th data-sortable="true">Date</th>
                                        <th data-sortable="true">Details</th>
                                    </c:when>

                                    <c:when test="${reportType == 'download' or reportType == 'files'}">
                                        <th data-sortable="true">Download</th>
                                        <th data-sortable="true">Status</th>
                                        <th data-sortable="true">Attempted at</th>
                                    </c:when>

                                    <c:when test="${reportType == 'signing'}">
                                        <th data-sortable="true">Request</th>
                                        <th data-sortable="true">Document Name</th>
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

                            <c:set var="filterDate"
                                   value="${reportType eq 'provisioning' ? item.lastUpdate : (reportType eq 'signing' ? (empty item.signedDate ? item.eventDate : item.signedDate) : item.eventDate)}"/>
                            <c:set var="rowStatus"
                                   value="${reportType eq 'provisioning' ? item.qdsdStatus : (reportType eq 'signing' ? signingStatusLabels[item.status] : item.status)}"/>
                            <c:set var="rowFacet"
                                   value="${(reportType eq 'usage' or reportType eq 'signing') ? item.subscriberName : (reportType eq 'files' ? item.certificateType : (reportType eq 'users' ? item.actionName : (reportType eq 'audit' ? item.subscriberName : item.organization)))}"/>
                            <c:set var="rowStage" value=""/>
                            <c:set var="rowStageNote" value=""/>
                            <c:choose>
                                <c:when test="${reportType eq 'provisioning'}">
                                    <c:set var="rowStage" value="${item.lifecycle}"/>
                                </c:when>
                                <c:when test="${reportType eq 'files'}">
                                    <c:set var="rowStage" value="${item.organization}"/>
                                </c:when>
                                <c:when test="${reportType eq 'failure'}">
                                    <c:set var="rowStage" value="${item.actionName}"/>
                                </c:when>
                            </c:choose>
                            <c:set var="rowActionKey" value="${empty item.actionName ? '' : fn:toLowerCase(item.actionName)}"/>
                            <c:set var="rowBucket" value="${reportType ne 'failure' ? '' : (fn:contains(rowActionKey, 'sign') ? 'signing' : ((fn:contains(rowActionKey, 'download') or fn:contains(rowActionKey, 'dsc')) ? 'dsc' : 'provisioning'))}"/>

                            <tr data-filter-date="${fn:escapeXml(filterDate)}"
                                data-status="${fn:escapeXml(rowStatus)}"
                                data-action="${fn:escapeXml(item.actionName)}"
                                data-facet="${fn:escapeXml(rowFacet)}"
                                data-stage="${fn:escapeXml(rowStage)}"
                                data-bucket="${rowBucket}"
                                <c:if test="${reportType == 'users'}">data-search="<c:out value='${item.organization}'/>"</c:if>>

                                <!-- Provisioning Rows -->
                                <c:if test="${reportType == 'provisioning'}">

                                    <td>
                                        <div class="cell-title"><c:out value="${item.qdsdId}" default="—"/></div>
                                        <div class="cell-sub"><c:out value="${item.deviceId}" default="—"/></div>
                                    </td>
                                    <td><c:out value="${item.deviceModel}" default="—"/></td>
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

                                    <td>
                                        <div class="cell-title"><c:out value="${item.subscriberName}" default="—"/></div>
                                        <div class="cell-sub"><c:out value="${empty item.organization ? '—' : pii.email(item.organization)}"/></div>
                                    </td>
                                    <td><c:out value="${item.actionName}" default="—"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${item.status eq 'Active' or item.status eq 'Success' or item.status eq 'Downloaded' or item.status eq 'Paired'}">
                                                <span class="status-pill tone-success"><c:out value="${item.status}"/></span>
                                            </c:when>
                                            <c:when test="${item.status eq 'Pending' or item.status eq 'Not Paired' or item.status eq 'Waiting for DSC'}">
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

                                </c:if>

                                <!-- Other Report Rows -->
                                <c:if test="${reportType != 'provisioning' and reportType != 'users'}">

                                    <c:choose>


                                        <c:when test="${reportType == 'usage' or reportType == 'audit'}">

                                            <td>
                                                <div class="cell-title"><c:out value="${item.qdsdId}" default="—"/></div>
                                                <div class="cell-sub"><c:out value="${item.deviceId}" default="—"/></div>
                                            </td>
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


                                        <c:when test="${reportType == 'device'}">

                                            <td>
                                                <div class="cell-title"><c:out value="${item.deviceId}" default="—"/></div>
                                                <div class="cell-sub"><c:out value="${item.deviceModel}" default="—"/></div>
                                            </td>
                                            <td><c:out value="${item.qdsdId}" default="—"/></td>
                                            <td><c:out value="${item.subscriberName}" default="—"/></td>
                                            <td><c:out value="${item.organization}" default="—"/></td>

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

                                            <td>
                                                <div class="cell-title"><c:out value="${item.qdsdId}" default="—"/></div>
                                                <div class="cell-sub"><c:out value="${empty item.deviceModel ? item.deviceId : item.deviceModel}" default="—"/></div>
                                            </td>
                                            <td><c:out value="${item.actionName}" default="—"/></td>
                                            <td><c:out value="${item.organization}" default="—"/></td>
                                            <td><c:out value="${item.eventDate}" default="—"/></td>
                                            <td><c:out value="${item.failureReason}" default="—"/></td>

                                        </c:when>


                                        <c:when test="${reportType == 'download' or reportType == 'files'}">

                                            <td>
                                                <div class="cell-title"><c:out value="${item.certificateType}" default="—"/></div>
                                                <div class="cell-sub"><c:out value="${item.qdsdId}" default="—"/></div>
                                            </td>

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

                                        </c:when>


                                        <c:when test="${reportType == 'signing'}">

                                            <td>
                                                <div class="cell-title"><c:out value="${item.transactionId}" default="—"/></div>
                                                <div class="cell-sub"><c:out value="${item.qdsdId}" default="—"/></div>
                                            </td>
                                            <td>
                                                <div class="cell-title"><c:out value="${item.documentName}" default="—"/></div>
                                                <div class="cell-sub"><c:out value="${item.subscriberName}" default="—"/></div>
                                            </td>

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

                        <tr id="noRecordsRow"
                            style="${empty reportRows ? '' : 'display:none;'}">

                            <td colspan="10" class="no-report-records">
                                No report records found.
                            </td>

                        </tr>

                        </tbody>

                    </table>

                <div class="grid-pager users-pagination" id="reportPagination">

                    <div class="pagination-left">
                        <label class="pager-size" for="pageSize">Rows
                            <select id="pageSize" class="grid-page-size">
                                <option value="10" selected>10</option>
                                <option value="25">25</option>
                                <option value="50">50</option>
                            </select>
                        </label>
                        <span class="grid-pager-info" id="recordRange">Showing 0 of 0 records</span>
                    </div>

                    <nav class="page-nav" id="pageNav" aria-label="Pagination"></nav>

                </div>
                </div>

            </section>

        </main>
</section>

<script src="${pageContext.request.contextPath}/js/report-dates.js"></script>
<script src="${pageContext.request.contextPath}/js/table-pager.js"></script>

<script>

    // User menu
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        menu.hidden = !menu.hidden;
    }

    document.addEventListener("click", function(event) {
        const menu = document.getElementById("logoutMenu");
        const userMenu = document.querySelector(".user-menu");

        if (!userMenu.contains(event.target)) {
            menu.hidden = true;
        }
    });


    // Report configuration
    const reportType = "${reportType}";

    const searchInput = document.getElementById("reportSearch");
    const reportTableBody = document.getElementById("reportTableBody");
    const totalRecordsDisplay = document.getElementById("totalRecords");
    const noRecordsRow = document.getElementById("noRecordsRow");

    const pageSizeSelect = document.getElementById("pageSize");
    const recordRange = document.getElementById("recordRange");
    const pageNav = document.getElementById("pageNav");

    const statusFilter = document.getElementById("statusFilter");
    const actionFilter = document.getElementById("actionFilter");
    const facetFilter = document.getElementById("facetFilter");
    const stageFilter = document.getElementById("stageFilter");
    const reportSort = document.getElementById("reportSort");
    const fromDateInput = document.getElementById("fromDate");
    const toDateInput = document.getElementById("toDate");
    const clearDatesButton = document.getElementById("clearDates");
    const rangeLabel = document.getElementById("rangeLabel");
    let failTab = "";
    const dateRangeError = document.getElementById("dateRangeError");

    const allRows = Array.from(
        reportTableBody.querySelectorAll("tr:not(#noRecordsRow)")
    );

    let filteredRows = [...allRows];
    let currentPage = 1;
    let pageSize = 10;

    let sortColumn = -1;
    let sortDirection = "asc";


    // Populate Action filters from actual table values
    function populateActionFilter() {

        if (!actionFilter) {
            return;
        }

        const actions = [
            ...new Set(
                allRows.map(row => (row.dataset.action || "").trim()).filter(Boolean)
            )
        ].sort((a, b) => a.localeCompare(b));

        actionFilter.innerHTML = '<option value="">' + (actionFilter.dataset.empty || "Action") + '</option>';

        actions.forEach(action => {
            const option = document.createElement("option");
            option.value = action.toLowerCase();
            option.textContent = action;
            actionFilter.appendChild(option);
        });
    }


    // Get the date column index for the current report type
    function getDateCellIndex() {
        switch (reportType) {
            case "provisioning": return 5;
            case "usage": return 3;
            case "device": return 5;
            case "failure": return 3;
            case "download": return 7;
            case "signing": return 8;
            case "users": return 4;
            default: return -1;
        }
    }

    // Date used for range filtering; signing rows fall back to the created date
    function getRowFilterDate(row, dateCellIndex) {
        const fallbackDate = row.dataset.filterDate || "";

        if (fallbackDate !== "") {
            return ReportDates.toDateKey(fallbackDate);
        }

        return dateCellIndex >= 0 && row.cells[dateCellIndex]
            ? ReportDates.toDateKey(row.cells[dateCellIndex].innerText)
            : "";
    }

    // Filter records
    function filterReport() {

        const searchValue = searchInput.value.toLowerCase().trim();
        let selectedFromDate = fromDateInput ? fromDateInput.value : "";
        let selectedToDate = toDateInput ? toDateInput.value : "";
        const dateCellIndex = getDateCellIndex();

        const invalidRange = selectedFromDate !== ""
            && selectedToDate !== ""
            && selectedFromDate > selectedToDate;

        if (dateRangeError) {
            dateRangeError.hidden = !invalidRange;
        }

        if (invalidRange) {
            selectedFromDate = "";
            selectedToDate = "";
        }

        const selectedStatus = statusFilter
            ? statusFilter.value.toLowerCase()
            : "";

        const selectedAction = actionFilter
            ? actionFilter.value.toLowerCase()
            : "";
        const selectedFacet = facetFilter ? facetFilter.value.toLowerCase() : "";
        const selectedStage = stageFilter ? stageFilter.value.toLowerCase() : "";

        filteredRows = allRows.filter(row => {

            const rowText = (row.innerText + " " + (row.dataset.search || "")).toLowerCase();

            const matchesSearch = rowText.includes(searchValue);

            let matchesStatus = true;
            let matchesAction = true;
            let matchesDate = true;

            if (fromDateInput && (selectedFromDate !== "" || selectedToDate !== "")) {
                const rowDate = getRowFilterDate(row, dateCellIndex);

                // Exclude rows with missing/unparseable dates when a date range is set.
                if (!rowDate) {
                    matchesDate = false;
                } else {
                    if (selectedFromDate !== "" && rowDate < selectedFromDate) {
                        matchesDate = false;
                    }
                    if (selectedToDate !== "" && rowDate > selectedToDate) {
                        matchesDate = false;
                    }
                }
            }

            if (selectedStatus !== "") {

                const statusText = (row.dataset.status || "").trim().toLowerCase();
                matchesStatus = statusText === selectedStatus;
            }

            if (selectedAction !== "") {

                const actionText = (row.dataset.action || "").trim().toLowerCase();

                matchesAction = actionText === selectedAction;
            }

            const matchesFacet = selectedFacet === ""
                || (row.dataset.facet || "").trim().toLowerCase() === selectedFacet;
            const matchesStage = selectedStage === ""
                || (row.dataset.stage || "").trim().toLowerCase() === selectedStage;
            const matchesTab = failTab === "" || (row.dataset.bucket || "") === failTab;

            return matchesSearch && matchesStatus && matchesAction && matchesDate
                && matchesFacet && matchesStage && matchesTab;

        });

        applyReportSort();
        currentPage = 1;
        renderTable();
        paintRangeLabel();
    }

    function fillDynamicFilter(select, attribute) {
        if (!select || !select.dataset.empty) {
            return;
        }
        const values = [...new Set(allRows.map(row => (row.dataset[attribute] || "").trim()).filter(Boolean))]
            .sort((a, b) => a.localeCompare(b));
        select.innerHTML = '<option value="">' + select.dataset.empty + '</option>';
        values.forEach(value => {
            const option = document.createElement("option");
            option.value = value.toLowerCase();
            option.textContent = value;
            select.appendChild(option);
        });
    }

    function applyReportSort() {
        const mode = reportSort ? reportSort.value : "";
        if (mode === "name-asc") {
            filteredRows.sort((a, b) => (a.cells[0]?.innerText || "").localeCompare(b.cells[0]?.innerText || "", undefined, { sensitivity: "base" }));
        } else if (mode === "date-desc" || mode === "date-asc") {
            filteredRows.sort((a, b) => {
                const left = ReportDates.toSortValue(a.dataset.filterDate || "");
                const right = ReportDates.toSortValue(b.dataset.filterDate || "");
                if (left === null) return 1;
                if (right === null) return -1;
                return mode === "date-desc" ? right - left : left - right;
            });
        }
    }

    function paintRangeLabel() {
        if (!rangeLabel || !fromDateInput) {
            return;
        }
        const format = value => {
            if (!value) return "";
            const parts = value.split("-");
            const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            return parts[2] + " " + months[Number(parts[1]) - 1] + " " + parts[0];
        };
        const from = format(fromDateInput.value);
        const to = format(toDateInput.value);
        rangeLabel.textContent = from || to ? (from || "…") + " – " + (to || "…") : "Date range";
        if (clearDatesButton) {
            clearDatesButton.hidden = !(fromDateInput.value || toDateInput.value);
        }
    }


    // Sort records
    function sortTable(columnIndex) {

        if (sortColumn === columnIndex) {
            sortDirection = sortDirection === "asc" ? "desc" : "asc";
        } else {
            sortColumn = columnIndex;
            sortDirection = "asc";
        }

        filteredRows.sort((rowA, rowB) => {

            const valueA = rowA.cells[columnIndex]?.innerText.trim() || "";
            const valueB = rowB.cells[columnIndex]?.innerText.trim() || "";

            const numberA = Number(valueA);
            const numberB = Number(valueB);

            const dateA = ReportDates.toSortValue(valueA);
            const dateB = ReportDates.toSortValue(valueB);

            let comparison;

            if (dateA !== null || dateB !== null) {

                // Rows without a date always sort after dated rows.
                if (dateA === null) {
                    return 1;
                }
                if (dateB === null) {
                    return -1;
                }

                comparison = dateA - dateB;

            } else if (valueA !== "" && valueB !== ""
                && !Number.isNaN(numberA)
                && !Number.isNaN(numberB)) {

                comparison = numberA - numberB;

            } else {

                comparison = valueA.localeCompare(valueB, undefined, {
                    numeric: true,
                    sensitivity: "base"
                });

            }

            return sortDirection === "asc"
                ? comparison
                : -comparison;

        });

        document.querySelectorAll(".report-data-table th").forEach(th => {
            const oldIndicator = th.querySelector(".sort-indicator");
            if (oldIndicator) {
                oldIndicator.remove();
            }
        });

        const heading = document.querySelectorAll(".report-data-table th")[columnIndex];

        if (heading) {
            const indicator = document.createElement("span");
            indicator.className = "sort-indicator";
            indicator.textContent = sortDirection === "asc" ? "▲" : "▼";
            heading.appendChild(indicator);
        }

        currentPage = 1;
        renderTable();
    }


    // Attach sorting to all column headings
    document.querySelectorAll(
        ".report-data-table th[data-sortable='true']"
    ).forEach((heading, index) => {

        heading.addEventListener("click", function() {
            sortTable(index);
        });

    });


    // Render table and pagination
    function renderTable() {

        const totalRecords = filteredRows.length;
        const totalPages = Math.max(1, Math.ceil(totalRecords / pageSize) || 1);

        currentPage = Math.min(Math.max(currentPage, 1), totalPages);

        const startIndex = (currentPage - 1) * pageSize;

        const endIndex = Math.min(
            startIndex + pageSize,
            totalRecords
        );

        allRows.forEach(row => {
            row.style.display = "none";
        });

        filteredRows.slice(startIndex, endIndex).forEach(row => {
            row.style.display = "";
        });

        totalRecordsDisplay.textContent = totalRecords;

        recordRange.textContent = reportType === "failure"
            ? (totalRecords === 0
                ? "Showing 0 of 0 failures"
                : "Showing " + (startIndex + 1) + "–" + endIndex + " of " + totalRecords + " failures")
            : window.TablePager.showing(
                totalRecords === 0 ? 0 : startIndex + 1,
                endIndex,
                totalRecords
            );
        window.TablePager.render(pageNav, currentPage, totalRecords === 0 ? 1 : totalPages, function (page) {
            currentPage = page;
            renderTable();
        });

        const emptyCell = noRecordsRow.querySelector("td");
        if (emptyCell) {
            emptyCell.textContent = allRows.length === 0
                ? "No report records found."
                : "No report records match the current search or filters.";
        }

        noRecordsRow.style.display =
            totalRecords === 0 ? "" : "none";
    }


    pageSizeSelect.addEventListener("change", function() {
        pageSize = Number(this.value);
        currentPage = 1;
        renderTable();
    });

    searchInput.addEventListener("input", filterReport);

    if (statusFilter) {
        statusFilter.addEventListener("change", filterReport);
    }

    if (actionFilter) {
        actionFilter.addEventListener("change", filterReport);
    }
    if (facetFilter) {
        facetFilter.addEventListener("change", filterReport);
    }
    if (stageFilter) {
        stageFilter.addEventListener("change", filterReport);
    }
    if (reportSort) {
        reportSort.addEventListener("change", filterReport);
    }
    document.querySelectorAll("[data-fail-tab]").forEach(button => {
        button.addEventListener("click", function() {
            failTab = button.dataset.failTab || "";
            document.querySelectorAll("[data-fail-tab]").forEach(item => item.classList.toggle("is-on", item === button));
            filterReport();
        });
    });

    if (fromDateInput) {
        fromDateInput.addEventListener("change", filterReport);
        toDateInput.addEventListener("change", filterReport);
    }

    if (clearDatesButton) {
        clearDatesButton.addEventListener("click", function() {
            fromDateInput.value = "";
            toDateInput.value = "";
            filterReport();
        });
    }

    // Initial setup
    populateActionFilter();
    fillDynamicFilter(facetFilter, "facet");
    fillDynamicFilter(stageFilter, "stage");
    if (statusFilter && statusFilter.dataset.from === "status") {
        statusFilter.dataset.empty = statusFilter.dataset.empty || "Status";
        fillDynamicFilter(statusFilter, "status");
    }
    filterReport();

    const exportButton = document.getElementById("reportExport");
    const reportSnack = document.getElementById("reportSnack");
    if (exportButton) {
        exportButton.addEventListener("click", function() {
            const header = Array.from(document.querySelectorAll(".report-data-table thead th"))
                .map(function(cell) { return cell.innerText.replace(/[▲▼]/g, "").trim(); });
            const lines = [header];
            filteredRows.forEach(function(row) {
                lines.push(Array.from(row.cells).map(function(cell) {
                    return '"' + cell.innerText.replace(/"/g, '""').trim() + '"';
                }));
            });
            const blob = new Blob([lines.map(function(line) { return line.join(","); }).join("\n")], { type: "text/csv" });
            const link = document.createElement("a");
            link.href = URL.createObjectURL(blob);
            link.download = "report.csv";
            link.click();
            URL.revokeObjectURL(link.href);
            if (reportSnack) {
                reportSnack.hidden = false;
                reportSnack.textContent = "Exported " + filteredRows.length + " records.";
                window.setTimeout(function() { reportSnack.hidden = true; }, 5000);
            }
        });
    }

</script>

</body>
</html>