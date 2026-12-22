<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html>
<head>
    <title>QDSD Details | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=56">
</head>
<body>

<c:set var="rawId" value="${empty qdsdDetails.qdsdId ? '' : qdsdDetails.qdsdId}"/>
<c:set var="serialNumber" value="${empty rawId ? '—' : rawId}"/>
<c:set var="mode" value="ready"/>
<c:set var="chip" value="Ready"/>
<c:set var="tone" value="success"/>
<c:choose>
    <c:when test="${qdsdDetails.qdsdStatus eq 'Suspended'}">
        <c:set var="mode" value="suspended"/>
        <c:set var="chip" value="Suspended"/>
        <c:set var="tone" value="warning"/>
    </c:when>
    <c:when test="${qdsdDetails.downloadStatus eq 'Download Failed' or qdsdDetails.qdsdStatus eq 'Error'}">
        <c:set var="mode" value="failed"/>
        <c:set var="chip" value="Download failed"/>
        <c:set var="tone" value="danger"/>
    </c:when>
    <c:when test="${qdsdDetails.pairingStatus eq 'Not Paired' or qdsdDetails.qdsdStatus eq 'UNASSIGNED' or qdsdDetails.qdsdStatus eq 'MANUFACTURING'}">
        <c:set var="mode" value="unpaired"/>
        <c:set var="chip" value="Not paired"/>
        <c:set var="tone" value="neutral"/>
    </c:when>
    <c:when test="${qdsdDetails.qdsdStatus eq 'Waiting for DSC' or qdsdDetails.downloadStatus eq 'Pending'}">
        <c:set var="mode" value="waiting"/>
        <c:set var="chip" value="Waiting for DSC"/>
        <c:set var="tone" value="info"/>
    </c:when>
</c:choose>
<c:set var="hasCert" value="${not empty qdsdDetails.serialNumber or not empty qdsdDetails.issuerName or not empty qdsdDetails.validFrom}"/>
<c:set var="downloadCount" value="${empty downloadHistory ? 0 : fn:length(downloadHistory)}"/>
<c:set var="signingCount" value="${empty signingHistory ? 0 : fn:length(signingHistory)}"/>
<c:set var="signedCount" value="0"/>
<c:set var="lastSignedAt" value=""/>
<c:forEach var="history" items="${signingHistory}">
    <c:if test="${history.status eq 'Document Signed'}">
        <c:set var="signedCount" value="${signedCount + 1}"/>
        <c:if test="${empty lastSignedAt}">
            <c:set var="lastSignedAt" value="${history.signedAt}"/>
        </c:if>
    </c:if>
</c:forEach>
<c:set var="errorCount" value="${empty errorLogs ? 0 : fn:length(errorLogs)}"/>
<c:set var="activityCount" value="${empty activityHistory ? 0 : fn:length(activityHistory)}"/>
<c:set var="failedDownloads" value="0"/>
<c:forEach var="history" items="${downloadHistory}">
    <c:if test="${fn:contains(fn:toLowerCase(history.status), 'fail') or fn:contains(fn:toLowerCase(history.status), 'error')}">
        <c:set var="failedDownloads" value="${failedDownloads + 1}"/>
    </c:if>
</c:forEach>
<c:set var="failedSignings" value="0"/>
<c:forEach var="history" items="${signingHistory}">
    <c:if test="${fn:contains(fn:toLowerCase(history.status), 'fail') or fn:contains(fn:toLowerCase(history.status), 'error')}">
        <c:set var="failedSignings" value="${failedSignings + 1}"/>
    </c:if>
</c:forEach>
<c:set var="historyTotal" value="${activityCount}"/>
<c:set var="errorTotal" value="${errorCount}"/>
<c:set var="showHistoryTab" value="${param.tab eq 'history' or (param.tab ne 'overview' and (not empty param.hf or not empty param.page))}"/>
<c:set var="dash" value="—"/>
<c:set var="roleName" value="${empty userRole ? '' : fn:toLowerCase(userRole)}"/>
<c:set var="isViewer" value="${fn:contains(roleName, 'viewer')}"/>
<c:set var="isAdmin" value="${roleName eq 'admin'}"/>

<section class="app-shell">
    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>
    <main class="app-content">
        <section class="qd-page">

            <c:if test="${not empty success}">
                <div class="qd-snack" role="status"><c:out value="${success}"/></div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="qd-banner is-danger" role="alert"><c:out value="${error}"/></div>
            </c:if>

            <header class="qd-bar">
                <div class="qd-heading">
                    <nav class="qd-crumb" aria-label="Breadcrumb">
                        <a href="${pageContext.request.contextPath}/qdsdmanager">QDSD Manager</a>
                        <span aria-hidden="true">&gt;</span>
                        <span><c:out value="${serialNumber}"/></span>
                    </nav>
                    <h1><c:out value="${serialNumber}"/></h1>
                    <p>
                        <c:out value="${empty qdsdDetails.assignedUser ? 'Unassigned' : qdsdDetails.assignedUser}"/>
                        ·
                        <c:out value="${empty qdsdDetails.organizationName ? 'No organisation' : qdsdDetails.organizationName}"/>
                    </p>
                </div>
                <div class="qd-actions">
                    <c:choose>
                        <c:when test="${isViewer}">
                            <p class="qd-view-only">You have view-only access</p>
                        </c:when>
                        <c:otherwise>
                        <c:choose>
                            <c:when test="${mode eq 'suspended'}">
                                <form method="post" action="${pageContext.request.contextPath}/qdsdmanager/details/${qdsdDetails.id}/reactivate">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button class="qd-btn is-primary" type="submit">
                                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12a8 8 0 1 0 2.2-5.5"/><path d="M4 4v5h5"/></svg>
                                        Reactivate
                                    </button>
                                </form>
                            </c:when>
                            <c:otherwise>
                                <form method="post" action="${pageContext.request.contextPath}/qdsdmanager/details/${qdsdDetails.id}/suspend">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button class="qd-btn" type="submit">
                                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8"/><path d="M9 9l6 6"/></svg>
                                        Suspend
                                    </button>
                                </form>
                                <c:if test="${mode eq 'failed'}">
                                    <button class="qd-btn is-primary" type="button" id="retryDownload" data-subscriber="<c:out value='${empty qdsdDetails.assignedUser ? "The Subscriber" : qdsdDetails.assignedUser}'/>">
                                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12a8 8 0 1 0 2.2-5.5"/><path d="M4 4v5h5"/></svg>
                                        Retry DSC download
                                    </button>
                                </c:if>
                            </c:otherwise>
                        </c:choose>
                        </c:otherwise>
                    </c:choose>
                    <c:if test="${isAdmin}">
                    <div class="qd-menu">
                        <button class="qd-more" type="button" aria-label="More actions" aria-expanded="false">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="6" r="1.3"/><circle cx="12" cy="12" r="1.3"/><circle cx="12" cy="18" r="1.3"/></svg>
                        </button>
                        <div class="qd-menu-panel" hidden>
                            <button type="button" id="copyQdsdId" data-id="<c:out value='${qdsdDetails.qdsdId}'/>">Copy serial number</button>
                        </div>
                    </div>
                    </c:if>
                </div>
            </header>

            <section class="qd-status" aria-label="QDSD status">
                <div class="qd-status-top">
                    <span>Status</span>
                    <strong class="qdsd-pill is-${tone}"><i></i><c:out value="${chip}"/></strong>
                    <span class="qd-status-meta">
                        <c:choose>
                            <c:when test="${mode eq 'failed' and not empty downloadHistory}">Last attempt <c:out value="${downloadHistory[0].dateTime}"/></c:when>
                            <c:when test="${mode eq 'unpaired'}">Added <c:out value="${qdsdDetails.createdDate}" default="—"/></c:when>
                            <c:when test="${mode eq 'suspended'}">Suspended <c:out value="${qdsdDetails.updatedDate}" default="—"/></c:when>
                            <c:when test="${not empty qdsdDetails.lastUsed}">Last used <c:out value="${qdsdDetails.lastUsed}"/></c:when>
                            <c:otherwise>Last used —</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <ol class="qd-steps">
                    <li class="qd-step ${mode eq 'unpaired' ? 'is-current' : 'is-done'}">
                        <span class="qd-step-mark" aria-hidden="true">1</span>
                        <div>
                            <strong><c:out value="${mode eq 'unpaired' ? 'Pairing' : 'Paired'}"/></strong>
                            <span>
                                <c:choose>
                                    <c:when test="${mode eq 'unpaired'}">No Subscriber has paired this QDSD yet</c:when>
                                    <c:otherwise>
                                        <c:set var="pairedOn" value="${qdsdDetails.pairingRequestedDate}"/>
                                        <c:if test="${pairedOn eq '-' or pairedOn eq '—'}">
                                            <c:set var="pairedOn" value=""/>
                                        </c:if>
                                        <c:out value="${pairedOn}"/>
                                        <c:if test="${not empty pairedOn and not empty qdsdDetails.deviceModel}"> · </c:if>
                                        <c:if test="${not empty qdsdDetails.deviceModel}"><c:out value="${qdsdDetails.deviceModel}"/></c:if>
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </li>
                    <li class="qd-line ${mode eq 'unpaired' ? '' : 'is-on'}" aria-hidden="true"></li>
                    <li class="qd-step ${mode eq 'failed' ? 'is-failed' : (mode eq 'waiting' ? 'is-current' : (mode eq 'unpaired' ? 'is-wait' : 'is-done'))}">
                        <span class="qd-step-mark" aria-hidden="true">2</span>
                        <div>
                            <strong>
                                <c:choose>
                                    <c:when test="${mode eq 'failed'}">DSC download failed</c:when>
                                    <c:when test="${mode eq 'ready' or mode eq 'suspended'}">DSC downloaded</c:when>
                                    <c:otherwise>DSC download</c:otherwise>
                                </c:choose>
                            </strong>
                            <span>
                                <c:choose>
                                    <c:when test="${mode eq 'failed'}"><c:out value="${failedDownloads}"/> attempts failed</c:when>
                                    <c:when test="${mode eq 'waiting'}">Waiting for the Subscriber to download</c:when>
                                    <c:when test="${mode eq 'unpaired'}">After pairing</c:when>
                                    <c:otherwise>
                                        <c:out value="${qdsdDetails.downloadedDate}" default=""/>
                                        <c:if test="${not empty qdsdDetails.issuerName}"> · <c:out value="${qdsdDetails.issuerName}"/></c:if>
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </li>
                    <li class="qd-line ${mode eq 'ready' or mode eq 'suspended' ? 'is-on' : ''}" aria-hidden="true"></li>
                    <li class="qd-step ${mode eq 'ready' ? 'is-done' : (mode eq 'suspended' ? 'is-failed' : 'is-wait')}">
                        <span class="qd-step-mark" aria-hidden="true">3</span>
                        <div>
                            <strong><c:out value="${mode eq 'suspended' ? 'Suspended' : 'Ready to sign'}"/></strong>
                            <span>
                                <c:choose>
                                    <c:when test="${mode eq 'ready' and not empty lastSignedAt}">Last signed <c:out value="${lastSignedAt}"/></c:when>
                                    <c:when test="${mode eq 'failed'}">Blocked until a download succeeds</c:when>
                                    <c:when test="${mode eq 'suspended'}">Signing blocked</c:when>
                                    <c:otherwise>After the DSC is downloaded</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </li>
                </ol>
            </section>

            <c:if test="${mode eq 'failed'}">
                <div class="qd-banner is-danger" role="status">
                    <strong>Download failed <c:out value="${failedDownloads}"/> times</strong>
                    <p>
                        <c:choose>
                            <c:when test="${not empty errorLogs}"><c:out value="${errorLogs[0].status}"/>. <c:out value="${empty errorLogs[0].errorDetails ? '—' : errorLogs[0].errorDetails}"/></c:when>
                            <c:when test="${not empty downloadHistory}"><c:out value="${downloadHistory[0].errorDetails}" default="The latest download attempt failed."/></c:when>
                            <c:otherwise>The latest download attempt failed.</c:otherwise>
                        </c:choose>
                    </p>
                </div>
            </c:if>
            <c:if test="${mode eq 'suspended'}">
                <div class="qd-banner is-warning" role="status">
                    <strong>Suspended<c:if test="${not empty qdsdDetails.updatedDate}"> · <c:out value="${qdsdDetails.updatedDate}"/></c:if></strong>
                    <p>Signing is blocked. Lifecycle: <c:out value="${qdsdDetails.lifecycle}" default="Suspended"/>.</p>
                </div>
            </c:if>

            <div class="qd-tabs" role="tablist">
                <button class="qd-tab ${showHistoryTab ? '' : 'is-on'}" type="button" role="tab" data-tab="overview" aria-selected="${showHistoryTab ? 'false' : 'true'}">Overview</button>
                <button class="qd-tab ${showHistoryTab ? 'is-on' : ''}" type="button" role="tab" data-tab="history" aria-selected="${showHistoryTab ? 'true' : 'false'}">History <span><c:out value="${historyTotal}"/></span></button>
            </div>

            <div id="overview" class="qd-panel" ${showHistoryTab ? 'hidden' : ''}>
                <article class="qd-card">
                    <h2>Subscriber</h2>
                    <dl>
                        <div><dt>Name</dt><dd><c:out value="${mode eq 'unpaired' or empty qdsdDetails.assignedUser ? 'Not assigned yet' : qdsdDetails.assignedUser}"/></dd></div>
                        <div><dt>Email</dt><dd><c:out value="${empty qdsdDetails.emailId ? dash : qdsdDetails.emailId}"/></dd></div>
                        <div><dt>Mobile</dt><dd><c:out value="${empty qdsdDetails.mobileE164 ? dash : qdsdDetails.mobileE164}"/></dd></div>
                        <div><dt>Organisation</dt><dd><c:out value="${empty qdsdDetails.organizationName ? dash : qdsdDetails.organizationName}"/></dd></div>
                        <div><dt>QDSD added</dt><dd><c:out value="${empty qdsdDetails.createdDate ? dash : qdsdDetails.createdDate}"/></dd></div>
                    </dl>
                </article>
                <article class="qd-card">
                    <h2>Pairing</h2>
                    <dl>
                        <div><dt>Paired device</dt><dd><c:out value="${empty qdsdDetails.deviceModel ? (empty qdsdDetails.deviceId ? dash : qdsdDetails.deviceId) : qdsdDetails.deviceModel}"/></dd></div>
                        <div><dt>Paired by</dt><dd><c:out value="${empty qdsdDetails.assignedUser ? dash : qdsdDetails.assignedUser}"/></dd></div>
                        <div><dt>Paired on</dt><dd><c:out value="${empty qdsdDetails.pairingRequestedDate ? dash : qdsdDetails.pairingRequestedDate}"/></dd></div>
                        <div><dt>Last pairing attempt</dt><dd><c:out value="${empty qdsdDetails.pairingRequestedDate ? dash : qdsdDetails.pairingRequestedDate}"/></dd></div>
                        <c:if test="${not empty qdsdDetails.pairingExpiryDate}"><div><dt>Pairing expiry</dt><dd><c:out value="${qdsdDetails.pairingExpiryDate}"/></dd></div></c:if>
                        <c:if test="${not empty qdsdDetails.firmwareVersion}"><div><dt>Firmware</dt><dd><c:out value="${qdsdDetails.firmwareVersion}"/></dd></div></c:if>
                        <c:if test="${not empty qdsdDetails.deviceVersion}"><div><dt>Device version</dt><dd><c:out value="${qdsdDetails.deviceVersion}"/></dd></div></c:if>
                        <c:if test="${not empty qdsdDetails.appVersion}"><div><dt>App version</dt><dd><c:out value="${qdsdDetails.appVersion}"/></dd></div></c:if>
                        <c:if test="${not empty qdsdDetails.lifecycle}"><div><dt>Lifecycle</dt><dd><c:out value="${qdsdDetails.lifecycle}"/></dd></div></c:if>
                    </dl>
                </article>
                <article class="qd-card">
                    <h2><c:out value="${hasCert ? 'DSCs & certificates' : 'DSC & certificate'}"/></h2>
                    <c:choose>
                        <c:when test="${hasCert}">
                            <dl>
                                <div><dt>Certifying Authority</dt><dd><c:out value="${empty qdsdDetails.issuerName ? dash : qdsdDetails.issuerName}"/></dd></div>
                                <div><dt>Certificate serial</dt><dd><c:out value="${empty qdsdDetails.serialNumber ? dash : qdsdDetails.serialNumber}"/></dd></div>
                                <div><dt>Subject</dt><dd><c:out value="${empty qdsdDetails.subscriberName ? dash : qdsdDetails.subscriberName}"/></dd></div>
                                <div><dt>Valid</dt><dd><c:out value="${qdsdDetails.validFrom}" default=""/> <c:if test="${not empty qdsdDetails.validTo}">– <c:out value="${qdsdDetails.validTo}"/></c:if></dd></div>
                                <div><dt>Certificate status</dt><dd><c:out value="${empty qdsdDetails.certificateStatus ? dash : qdsdDetails.certificateStatus}"/></dd></div>
                                <div><dt>Downloaded on</dt><dd><c:out value="${empty qdsdDetails.downloadedDate ? dash : qdsdDetails.downloadedDate}"/></dd></div>
                                <div><dt>Signings made</dt><dd><c:out value="${signedCount}"/></dd></div>
                                <c:if test="${not empty qdsdDetails.certificateType}"><div><dt>Certificate type</dt><dd><c:out value="${qdsdDetails.certificateType}"/></dd></div></c:if>
                                <c:if test="${not empty qdsdDetails.downloadedOs}"><div><dt>Downloaded OS</dt><dd><c:out value="${qdsdDetails.downloadedOs}"/></dd></div></c:if>
                                <c:if test="${not empty qdsdDetails.keySlot}"><div><dt>Key slot</dt><dd><c:out value="${qdsdDetails.keySlot}"/></dd></div></c:if>
                                <c:if test="${not empty qdsdDetails.keygenSeq}"><div><dt>Key generation sequence</dt><dd><c:out value="${qdsdDetails.keygenSeq}"/></dd></div></c:if>
                            </dl>
                        </c:when>
                        <c:otherwise>
                            <p class="qd-attempts">Download attempts <strong><c:out value="${downloadCount}"/></strong></p>
                            <div class="qd-empty">
                                <span aria-hidden="true">
                                    <svg viewBox="0 0 24 24"><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M8 8h8M8 12h8"/></svg>
                                </span>
                                <strong>No DSC on this QDSD yet</strong>
                                <p>Certificate details appear here after the Subscriber downloads a DSC.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </article>
            </div>

            <div id="history" class="qd-panel" ${showHistoryTab ? '' : 'hidden'}>
                <section class="qd-history">
                    <div class="qd-filters" role="tablist" aria-label="History filters">
                        <button type="button" class="${historyFilter eq 'all' ? 'is-on' : ''}" data-filter="all">All activity</button>
                        <button type="button" class="${historyFilter eq 'download' ? 'is-on' : ''}" data-filter="download">DSC downloads <c:out value="${downloadCount}"/></button>
                        <button type="button" class="${historyFilter eq 'signing' ? 'is-on' : ''}" data-filter="signing">Signing <c:out value="${signingCount}"/></button>
                        <button type="button" class="${historyFilter eq 'error' ? 'is-on' : ''}" data-filter="error">Errors only <c:out value="${errorTotal}"/></button>
                    </div>
                    <div class="qdsd-table-card qd-history-card">
                        <div class="qdsd-table-scroll">
                            <table class="qdsd-table qd-history-table">
                                <thead>
                                    <tr>
                                        <th class="col-when">Date and Time</th>
                                        <th class="col-hstatus">Status</th>
                                        <th class="col-error">Error Message</th>
                                        <th class="col-by">By</th>
                                        <th class="col-file">File</th>
                                        <th class="col-attempt">Attempt</th>
                                    </tr>
                                </thead>
                                <tbody id="qdEvents">
                                    <c:forEach var="event" items="${historyEvents}">
                                        <tr class="qd-history-row${event.error ? ' is-fail' : ''}" data-kind="<c:out value='${event.kind}'/>" data-error="${event.error}">
                                            <td class="qd-history-when"><c:out value="${empty event.when ? '—' : event.when}"/></td>
                                            <td class="qd-history-status">
                                                <c:out value="${empty event.title ? '—' : event.title}"/>
                                            </td>
                                            <td class="qd-history-error"><c:out value="${empty event.detail ? '—' : event.detail}"/></td>
                                            <td class="qd-history-by"><c:out value="${empty event.actor ? '—' : event.actor}"/></td>
                                            <td class="qd-history-file"><c:out value="${empty event.file ? '—' : event.file}"/></td>
                                            <td class="qd-history-attempt"><c:out value="${empty event.attempt ? '—' : event.attempt}"/></td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    <div class="qd-empty" id="qdHistoryEmpty" ${historyTotalRecords > 0 ? 'hidden' : ''}>
                        <span aria-hidden="true">
                            <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="M12 8v5l3 2"/></svg>
                        </span>
                        <strong>No activity yet</strong>
                        <p>Pairing, DSC downloads, signing and admin actions for this QDSD will appear here as they happen.</p>
                    </div>
                    <c:if test="${historyTotalRecords > 0}">
                    <c:set var="historyPagerPages" value="${historyTotalPages > 0 ? historyTotalPages : 1}"/>
                    <c:set var="historyRangeStart" value="${(historyCurrentPage - 1) * historyPageSize + 1}"/>
                    <c:set var="historyRangeEnd" value="${historyCurrentPage * historyPageSize > historyTotalRecords ? historyTotalRecords : historyCurrentPage * historyPageSize}"/>
                    <div class="qd-pager grid-pager users-pagination" id="qdPager">
                        <div class="pagination-left">
                            <label class="pager-size" for="historyPageSize">Rows
                                <select id="historyPageSize" class="grid-page-size">
                                    <c:forEach var="sizeOption" items="${pageSizeOptions}">
                                        <option value="${sizeOption}" ${sizeOption == historyPageSize ? 'selected' : ''}>${sizeOption}</option>
                                    </c:forEach>
                                </select>
                            </label>
                            <span id="qdPagerInfo">
                                Showing <c:out value="${historyRangeStart}"/>–<c:out value="${historyRangeEnd}"/> of <c:out value="${historyTotalRecords}"/>
                            </span>
                        </div>
                        <nav class="page-nav" id="qdPagerNav" aria-label="History pages"
                             data-current="${historyCurrentPage}"
                             data-total="${historyPagerPages}"></nav>
                    </div>
                    </c:if>
                    </div>
                </section>
            </div>
        </section>
    </main>
</section>
<div class="qd-snack" id="qdSnack" hidden role="status"></div>

<script src="${pageContext.request.contextPath}/js/ui-persist.js"></script>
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
        if (!event.target.closest(".qd-menu")) {
            document.querySelectorAll(".qd-menu-panel").forEach(function(panel) { panel.hidden = true; });
        }
    });

    function activateQdTab(tabId, persist) {
        const tab = document.querySelector('.qd-tab[data-tab="' + tabId + '"]');
        if (!tab) {
            return;
        }
        document.querySelectorAll(".qd-tab").forEach(function(item) {
            item.classList.remove("is-on");
            item.setAttribute("aria-selected", "false");
        });
        tab.classList.add("is-on");
        tab.setAttribute("aria-selected", "true");
        document.getElementById("overview").hidden = tabId !== "overview";
        document.getElementById("history").hidden = tabId !== "history";
        if (persist && window.UiPersist) {
            window.UiPersist.set("tab", tabId);
            if (window.location.hash === "#history" || window.location.hash === "#overview") {
                const url = new URL(window.location.href);
                url.hash = "";
                window.history.replaceState(null, "", url.pathname + url.search);
            }
        }
    }

    document.querySelectorAll(".qd-tab").forEach(function(tab) {
        tab.addEventListener("click", function() {
            activateQdTab(tab.dataset.tab, true);
        });
    });

    function historyUrl(overrides) {
        const url = new URL(window.location.href);
        if (overrides) {
            Object.keys(overrides).forEach(function(key) {
                const value = overrides[key];
                if (value === null || value === undefined || value === "" || (key === "hf" && value === "all")) {
                    url.searchParams.delete(key);
                } else {
                    url.searchParams.set(key, String(value));
                }
            });
        }
        url.searchParams.set("tab", "history");
        return url;
    }

    document.querySelectorAll(".qd-filters button").forEach(function(button) {
        button.addEventListener("click", function() {
            const value = button.dataset.filter || "all";
            window.location.href = historyUrl({ hf: value, page: "1" }).toString();
        });
    });

    const historyPageSize = document.getElementById("historyPageSize");
    if (historyPageSize) {
        historyPageSize.addEventListener("change", function() {
            window.location.href = historyUrl({ size: this.value, page: "1" }).toString();
        });
    }
    const pagerNav = document.getElementById("qdPagerNav");
    if (pagerNav && window.TablePager) {
        window.TablePager.render(
            pagerNav,
            Number(pagerNav.dataset.current) || 1,
            Number(pagerNav.dataset.total) || 1,
            function (page) {
                window.location.href = historyUrl({ page: String(page) }).toString();
            }
        );
    }

    const historyParams = new URLSearchParams(window.location.search);
    const requestedTab = historyParams.get("tab");
    const hashTab = window.UiPersist ? window.UiPersist.hashId() : "";
    const openHistory = requestedTab === "history"
        || (requestedTab !== "overview" && (hashTab === "history" || historyParams.has("hf") || historyParams.has("page")));
    activateQdTab(openHistory ? "history" : "overview", false);

    const more = document.querySelector(".qd-more");
    if (more) {
        more.addEventListener("click", function(event) {
            event.stopPropagation();
            const panel = more.parentElement.querySelector(".qd-menu-panel");
            panel.hidden = !panel.hidden;
            more.setAttribute("aria-expanded", panel.hidden ? "false" : "true");
        });
    }
    const retryDownload = document.getElementById("retryDownload");
    const snack = document.getElementById("qdSnack");
    if (retryDownload && snack) {
        retryDownload.addEventListener("click", function() {
            const name = retryDownload.getAttribute("data-subscriber") || "The Subscriber";
            snack.textContent = "Download attempts reset. " + name + " was asked to download the DSC again.";
            snack.hidden = false;
            clearTimeout(snack._hide);
            snack._hide = setTimeout(function() { snack.hidden = true; }, 5000);
        });
    }

    const copyButton = document.getElementById("copyQdsdId");
    if (copyButton) {
        copyButton.addEventListener("click", function() {
            const value = copyButton.getAttribute("data-id") || "";
            if (navigator.clipboard) {
                navigator.clipboard.writeText(value);
            }
            copyButton.textContent = "Copied";
        });
    }
</script>
</body>
</html>
