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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=37">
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
<c:set var="historyTotal" value="${downloadCount + signingCount + errorCount + activityCount}"/>
<c:set var="errorTotal" value="${errorCount + failedDownloads + failedSignings}"/>
<c:set var="dash" value="—"/>
<c:set var="roleName" value="${empty userRole ? '' : fn:toLowerCase(userRole)}"/>
<c:set var="isViewer" value="${fn:contains(roleName, 'viewer')}"/>
<c:set var="isAdmin" value="${roleName eq 'admin'}"/>

<section class="app-shell">
    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>
    <main class="app-content">
        <section class="qd-page">

            <header class="qd-bar">
                <div class="qd-heading">
                    <nav class="qd-crumb" aria-label="Breadcrumb">
                        <a href="${pageContext.request.contextPath}/qdsdmanager">QDSD Manager</a>
                        <span aria-hidden="true">&gt;</span>
                        <span><c:out value="${serialNumber}"/></span>
                    </nav>
                    <h1><c:out value="${serialNumber}"/></h1>
                    <p>
                        Serial Number
                        ·
                        <c:choose>
                            <c:when test="${mode eq 'unpaired'}">not paired</c:when>
                            <c:otherwise>
                                <c:out value="${empty qdsdDetails.assignedUser ? 'Unassigned' : qdsdDetails.assignedUser}"/>
                                ·
                                <c:out value="${empty qdsdDetails.organizationName ? 'No organisation' : qdsdDetails.organizationName}"/>
                            </c:otherwise>
                        </c:choose>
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
                                <button class="qd-btn is-primary" type="button" data-unavailable="reactivate">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12a8 8 0 1 0 2.2-5.5"/><path d="M4 4v5h5"/></svg>
                                    Reactivate
                                </button>
                            </c:when>
                            <c:otherwise>
                                <button class="qd-btn" type="button" data-unavailable="suspend">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8"/><path d="M9 9l6 6"/></svg>
                                    Suspend
                                </button>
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
                            <c:when test="${mode eq 'unpaired'}">Factory Provisioned Date <c:out value="${qdsdDetails.createdDate}" default="—"/></c:when>
                            <c:when test="${mode eq 'suspended'}">Last Updated Date <c:out value="${qdsdDetails.updatedDate}" default="—"/></c:when>
                            <c:when test="${not empty signingHistory}">Last used <c:out value="${signingHistory[0].signedAt}"/></c:when>
                            <c:otherwise>Last Updated Date <c:out value="${qdsdDetails.updatedDate}" default="—"/></c:otherwise>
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
                                    <c:when test="${mode eq 'ready' and not empty signingHistory}">Last signed <c:out value="${signingHistory[0].signedAt}"/></c:when>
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
                            <c:when test="${not empty errorLogs}"><c:out value="${errorLogs[0].status}"/>. <c:out value="${errorLogs[0].hostDetails}"/></c:when>
                            <c:when test="${not empty downloadHistory}"><c:out value="${downloadHistory[0].errorDetails}" default="The latest download attempt failed."/></c:when>
                            <c:otherwise>The latest download attempt failed.</c:otherwise>
                        </c:choose>
                    </p>
                </div>
            </c:if>
            <c:if test="${mode eq 'suspended'}">
                <div class="qd-banner is-warning" role="status">
                    <strong>Suspended<c:if test="${not empty qdsdDetails.updatedDate}"> · Last Updated Date <c:out value="${qdsdDetails.updatedDate}"/></c:if></strong>
                    <p>Signing is blocked. Lifecycle: <c:out value="${qdsdDetails.lifecycle}" default="Suspended"/>.</p>
                </div>
            </c:if>

            <div class="qd-tabs" role="tablist">
                <button class="qd-tab is-on" type="button" role="tab" data-tab="overview" aria-selected="true">Overview</button>
                <button class="qd-tab" type="button" role="tab" data-tab="history" aria-selected="false">History <span><c:out value="${historyTotal}"/></span></button>
            </div>

            <div id="overview" class="qd-panel">
                <div class="qd-col">
                    <article class="qd-card">
                        <h2>Subscriber</h2>
                        <dl>
                            <div><dt>Name</dt><dd><c:out value="${mode eq 'unpaired' or empty qdsdDetails.assignedUser ? 'Not assigned yet' : qdsdDetails.assignedUser}"/></dd></div>
                            <div><dt>Email</dt><dd><c:out value="${empty qdsdDetails.emailId ? dash : qdsdDetails.emailId}"/></dd></div>
                            <div><dt>Mobile</dt><dd><c:out value="${empty qdsdDetails.mobileE164 ? dash : qdsdDetails.mobileE164}"/></dd></div>
                            <div><dt>Organisation</dt><dd><c:out value="${empty qdsdDetails.organizationName ? dash : qdsdDetails.organizationName}"/></dd></div>
                            <div><dt>Factory Provisioned Date</dt><dd><c:out value="${empty qdsdDetails.createdDate ? dash : qdsdDetails.createdDate}"/></dd></div>
                        </dl>
                    </article>
                    <article class="qd-card">
                        <h2>Pairing</h2>
                        <dl>
                            <div><dt>Paired device</dt><dd><c:out value="${empty qdsdDetails.deviceModel ? (empty qdsdDetails.deviceId ? dash : qdsdDetails.deviceId) : qdsdDetails.deviceModel}"/></dd></div>
                            <div><dt>Paired by</dt><dd><c:out value="${empty qdsdDetails.assignedUser ? dash : qdsdDetails.assignedUser}"/></dd></div>
                            <div><dt>Paired Date</dt><dd><c:out value="${empty qdsdDetails.pairingRequestedDate ? dash : qdsdDetails.pairingRequestedDate}"/></dd></div>
                            <div><dt>Last pairing attempt</dt><dd><c:out value="${empty qdsdDetails.pairingRequestedDate ? dash : qdsdDetails.pairingRequestedDate}"/></dd></div>
                            <c:if test="${not empty qdsdDetails.firmwareVersion}"><div><dt>Firmware</dt><dd><c:out value="${qdsdDetails.firmwareVersion}"/></dd></div></c:if>
                            <c:if test="${not empty qdsdDetails.deviceVersion}"><div><dt>Device version</dt><dd><c:out value="${qdsdDetails.deviceVersion}"/></dd></div></c:if>
                            <c:if test="${not empty qdsdDetails.appVersion}"><div><dt>App version</dt><dd><c:out value="${qdsdDetails.appVersion}"/></dd></div></c:if>
                            <c:if test="${not empty qdsdDetails.lifecycle}"><div><dt>Lifecycle</dt><dd><c:out value="${qdsdDetails.lifecycle}"/></dd></div></c:if>
                        </dl>
                    </article>
                </div>
                <div class="qd-col">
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
                                    <div><dt>Signings made</dt><dd><c:out value="${signingCount}"/></dd></div>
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
            </div>

            <div id="history" class="qd-panel" hidden>
                <article class="qd-card qd-history">
                    <div class="qd-filters" role="tablist" aria-label="History filters">
                        <button type="button" class="is-on" data-filter="all">All activity</button>
                        <button type="button" data-filter="download">DSC downloads <c:out value="${downloadCount}"/></button>
                        <button type="button" data-filter="signing">Signing <c:out value="${signingCount}"/></button>
                        <button type="button" data-filter="error">Errors only <c:out value="${errorTotal}"/></button>
                    </div>
                    <div id="qdEvents">
                        <c:forEach var="history" items="${downloadHistory}">
                            <c:set var="failed" value="${fn:contains(fn:toLowerCase(history.status), 'fail') or fn:contains(fn:toLowerCase(history.status), 'error')}"/>
                            <article class="qd-event ${failed ? 'is-fail' : ''}" data-kind="download" data-error="${failed}">
                                <time><c:out value="${history.dateTime}" default="—"/></time>
                                <span class="qd-event-icon" aria-hidden="true"></span>
                                <div>
                                    <strong><c:out value="${empty history.status ? 'DSC download' : history.status}"/></strong>
                                    <p><c:out value="${empty history.errorDetails ? history.status : history.errorDetails}" default="Download recorded."/></p>
                                    <span><c:out value="${history.downloadedBy}" default=""/> · <c:out value="${history.caName}" default=""/> · Attempt <c:out value="${history.attempt}" default="—"/></span>
                                </div>
                            </article>
                        </c:forEach>
                        <c:forEach var="history" items="${signingHistory}">
                            <c:set var="failed" value="${fn:contains(fn:toLowerCase(history.status), 'fail') or fn:contains(fn:toLowerCase(history.status), 'error')}"/>
                            <article class="qd-event ${failed ? 'is-fail' : ''}" data-kind="signing" data-error="${failed}">
                                <time><c:out value="${history.signedAt}" default="—"/></time>
                                <span class="qd-event-icon" aria-hidden="true"></span>
                                <div>
                                    <strong><c:out value="${empty history.status ? 'Signing' : history.status}"/></strong>
                                    <p><c:out value="${empty history.errorDetails ? history.document : history.errorDetails}" default="Signing recorded."/></p>
                                    <span><c:out value="${history.signedBy}" default=""/> · <c:out value="${history.document}" default=""/></span>
                                </div>
                            </article>
                        </c:forEach>
                        <c:forEach var="error" items="${errorLogs}">
                            <article class="qd-event is-fail" data-kind="error" data-error="true">
                                <time><c:out value="${error.dateTime}" default="—"/></time>
                                <span class="qd-event-icon" aria-hidden="true"></span>
                                <div>
                                    <strong><c:out value="${empty error.status ? 'Error' : error.status}"/></strong>
                                    <p><c:out value="${empty error.hostDetails ? 'Not applicable' : error.hostDetails}"/></p>
                                    <span><c:out value="${error.ipAddress}" default=""/></span>
                                </div>
                            </article>
                        </c:forEach>
                        <c:forEach var="activity" items="${activityHistory}">
                            <article class="qd-event" data-kind="activity" data-error="false">
                                <time><c:out value="${activity.dateTime}" default="—"/></time>
                                <span class="qd-event-icon" aria-hidden="true"></span>
                                <div>
                                    <strong><c:out value="${empty activity.activity ? 'Activity' : activity.activity}"/></strong>
                                    <p><c:out value="${empty activity.hostDetails ? 'Not applicable' : activity.hostDetails}"/></p>
                                    <span><c:out value="${activity.ipAddress}" default=""/></span>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                    <div class="qd-empty" id="qdHistoryEmpty" hidden>
                        <span aria-hidden="true">
                            <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="M12 8v5l3 2"/></svg>
                        </span>
                        <strong>No activity yet</strong>
                        <p>Pairing, DSC downloads, signing and admin actions for this QDSD will appear here as they happen.</p>
                    </div>
                    <div class="qd-pager" id="qdPager" hidden>
                        <span id="qdPagerInfo"></span>
                        <nav id="qdPagerNav" aria-label="History pages"></nav>
                    </div>
                </article>
            </div>
        </section>
    </main>
</section>
<div class="qd-snack" id="qdSnack" hidden role="status"></div>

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

    document.querySelectorAll(".qd-tab").forEach(function(tab) {
        tab.addEventListener("click", function() {
            document.querySelectorAll(".qd-tab").forEach(function(item) {
                item.classList.remove("is-on");
                item.setAttribute("aria-selected", "false");
            });
            tab.classList.add("is-on");
            tab.setAttribute("aria-selected", "true");
            document.getElementById("overview").hidden = tab.dataset.tab !== "overview";
            document.getElementById("history").hidden = tab.dataset.tab !== "history";
        });
    });

    const events = Array.prototype.slice.call(document.querySelectorAll("#qdEvents .qd-event"));
    const empty = document.getElementById("qdHistoryEmpty");
    const pager = document.getElementById("qdPager");
    const pagerInfo = document.getElementById("qdPagerInfo");
    const pagerNav = document.getElementById("qdPagerNav");
    let filter = "all";
    let page = 1;
    const pageSize = 10;

    function visibleEvents() {
        return events.filter(function(item) {
            if (filter === "all") return true;
            if (filter === "error") return item.dataset.error === "true" || item.dataset.kind === "error";
            return item.dataset.kind === filter;
        });
    }

    function renderHistory() {
        const rows = visibleEvents();
        const pages = Math.max(1, Math.ceil(rows.length / pageSize));
        page = Math.min(page, pages);
        const start = (page - 1) * pageSize;
        events.forEach(function(item) { item.hidden = true; });
        rows.slice(start, start + pageSize).forEach(function(item) { item.hidden = false; });
        empty.hidden = rows.length !== 0;
        pager.hidden = rows.length === 0;
        const end = Math.min(start + pageSize, rows.length);
        pagerInfo.textContent = rows.length === 0 ? "" : "Showing " + (start + 1) + "–" + end + " of " + rows.length;
        pagerNav.innerHTML = "";
        for (let index = 1; index <= pages && rows.length; index += 1) {
            const button = document.createElement("button");
            button.type = "button";
            button.textContent = String(index);
            if (index === page) button.className = "is-on";
            button.addEventListener("click", function() {
                page = index;
                renderHistory();
            });
            pagerNav.appendChild(button);
        }
    }

    document.querySelectorAll(".qd-filters button").forEach(function(button) {
        button.addEventListener("click", function() {
            document.querySelectorAll(".qd-filters button").forEach(function(item) { item.classList.remove("is-on"); });
            button.classList.add("is-on");
            filter = button.dataset.filter;
            page = 1;
            renderHistory();
        });
    });
    renderHistory();

    if (location.hash === "#history") {
        document.querySelector('.qd-tab[data-tab="history"]').click();
    }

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
