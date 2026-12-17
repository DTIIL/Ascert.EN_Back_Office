<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<%-- Validate user session before displaying dashboard --%>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:url var="readyUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="Ready"/></c:url>
<c:url var="waitingUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="Waiting for DSC"/></c:url>
<c:url var="failedUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="Error"/></c:url>
<c:url var="suspendedUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="Suspended"/></c:url>
<c:url var="lostUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="Lost"/></c:url>
<c:url var="personalisingUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="Personalising"/></c:url>
<c:url var="manufacturingUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="MANUFACTURING"/></c:url>
<c:url var="unassignedUrl" value="/qdsdmanager"><c:param name="qdsdStatus" value="UNASSIGNED"/></c:url>

<!DOCTYPE html>
<html>
<head>
    <title>Dashboard | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/assets/css/globals.css?v=37">
    <script src="${ctx}/js/chart.umd.min.js"></script>
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

        <section class="dashboard-section">
            <header class="dash-bar">
                <div class="dash-heading">
                    <h1>Dashboard</h1>
                    <p>
                        <c:choose>
                            <c:when test="${not empty userName}">
                                <c:out value="${dashboardData.salutation}"/>, <c:out value="${userName}"/>.
                            </c:when>
                            <c:otherwise>
                                <c:out value="${dashboardData.salutation}"/>.
                            </c:otherwise>
                        </c:choose>
                        Here&rsquo;s what happened between <c:out value="${dashboardData.rangeSentence}"/>.
                    </p>
                    <c:if test="${not empty dateError}">
                        <p class="field-error"><c:out value="${dateError}"/></p>
                    </c:if>
                </div>
                <div class="dash-range-wrap">
                    <button class="dash-range" type="button" id="dashRangeToggle" aria-expanded="false" aria-controls="dashRangePanel">
                        <svg viewBox="0 0 24 24" aria-hidden="true">
                            <rect x="4" y="5" width="16" height="15" rx="2" />
                            <path d="M8 3.5V7M16 3.5V7M4 10h16" />
                        </svg>
                        <c:out value="${dashboardData.rangeButtonLabel}"/>
                    </button>
                    <form id="dashRangePanel" class="dash-range-panel" method="get" action="${ctx}/dashboard" hidden>
                        <label>
                            From
                            <input type="date" name="from" value="<c:out value='${dashboardData.fromIso}'/>" required>
                        </label>
                        <label>
                            To
                            <input type="date" name="to" value="<c:out value='${dashboardData.toIso}'/>" required>
                        </label>
                        <button type="submit" class="bo-btn bo-btn-primary">Apply</button>
                    </form>
                </div>
            </header>

            <div class="dash-kpis">
                <article class="dash-stat">
                    <p class="dash-stat-label">DSC downloads</p>
                    <p class="dash-stat-value"><fmt:formatNumber value="${dashboardData.downloadTotal}" groupingUsed="true"/></p>
                    <p class="dash-stat-caption">
                        <fmt:formatNumber value="${dashboardData.downloadSucceeded}" groupingUsed="true"/> succeeded
                        &middot;
                        <fmt:formatNumber value="${dashboardData.downloadFailed}" groupingUsed="true"/> failed
                    </p>
                </article>
                <article class="dash-stat">
                    <p class="dash-stat-label">Signing requests</p>
                    <p class="dash-stat-value"><fmt:formatNumber value="${dashboardData.signingTotal}" groupingUsed="true"/></p>
                    <p class="dash-stat-caption">
                        <fmt:formatNumber value="${dashboardData.signed}" groupingUsed="true"/> signed
                        &middot;
                        <fmt:formatNumber value="${dashboardData.signingFailed}" groupingUsed="true"/> failed
                    </p>
                </article>
                <article class="dash-stat">
                    <p class="dash-stat-label">Success rate</p>
                    <p class="dash-stat-value"><c:out value="${dashboardData.successRate}"/>%</p>
                    <p class="dash-stat-caption">
                        <fmt:formatNumber value="${dashboardData.operationsSucceeded}" groupingUsed="true"/>
                        of
                        <fmt:formatNumber value="${dashboardData.operationsTotal}" groupingUsed="true"/>
                        operations succeeded
                    </p>
                </article>
                <article class="dash-stat dash-stat-attention">
                    <p class="dash-stat-label">
                        Failures
                        <svg viewBox="0 0 24 24" aria-hidden="true">
                            <circle cx="12" cy="12" r="8" />
                            <path d="M12 8v5M12 16.5v.5" />
                        </svg>
                    </p>
                    <p class="dash-stat-value"><fmt:formatNumber value="${dashboardData.failureTotal}" groupingUsed="true"/></p>
                    <p class="dash-stat-caption">
                        <fmt:formatNumber value="${dashboardData.downloadFailed}" groupingUsed="true"/> downloads
                        &middot;
                        <fmt:formatNumber value="${dashboardData.signingFailed}" groupingUsed="true"/> signing
                        &mdash; see below
                    </p>
                </article>
            </div>

            <div class="dash-charts">
                <article class="dash-card dash-trend">
                    <div class="dash-trend-top">
                        <div>
                            <h2>Activity by week</h2>
                            <p id="trend-summary">
                                <fmt:formatNumber value="${dashboardData.downloadTotal}" groupingUsed="true"/> downloads
                                &middot;
                                <fmt:formatNumber value="${dashboardData.downloadSucceeded}" groupingUsed="true"/> succeeded
                                &middot;
                                <fmt:formatNumber value="${dashboardData.downloadFailed}" groupingUsed="true"/> failed
                            </p>
                        </div>
                        <div class="dash-segment" role="group" aria-label="Chart metric">
                            <button type="button" class="is-active" data-metric="downloads" aria-pressed="true">DSC downloads</button>
                            <button type="button" data-metric="signing" aria-pressed="false">Signing</button>
                        </div>
                    </div>
                    <div class="dash-legend">
                        <span><i class="swatch swatch-ok"></i><span id="trend-ok-label">Succeeded</span></span>
                        <span><i class="swatch swatch-bad"></i>Failed</span>
                    </div>
                    <div class="chart-canvas"><canvas id="chart-trend"></canvas></div>
                </article>

                <article class="dash-card dash-breakdown">
                    <div class="dash-card-title">
                        <h2>QDSDs by status</h2>
                        <p>
                            <fmt:formatNumber value="${dashboardData.qdsdTotal}" groupingUsed="true"/> QDSDs
                            &middot;
                            <fmt:formatNumber value="${dashboardData.paired}" groupingUsed="true"/> paired
                        </p>
                    </div>
                    <div class="status-bar" aria-hidden="true">
                        <c:choose>
                            <c:when test="${dashboardData.statusBarTotal == 0}">
                                <span style="flex:1;background:#e9ebf2"></span>
                            </c:when>
                            <c:otherwise>
                                <span style="flex:${dashboardData.ready};background:#16955a"></span>
                                <span style="flex:${dashboardData.waitingForDsc};background:#06708a"></span>
                                <span style="flex:${dashboardData.downloadFailedStatus};background:#d2353f"></span>
                                <span style="flex:${dashboardData.manufacturing};background:#c9ccdc"></span>
                                <span style="flex:${dashboardData.unassigned};background:#9aa3b8"></span>
                                <span style="flex:${dashboardData.suspended};background:#f2a20c"></span>
                                <span style="flex:${dashboardData.lost};background:#6b7280"></span>
                                <span style="flex:${dashboardData.personalising};background:#7c6cf0"></span>
                                <span style="flex:${dashboardData.otherStatus};background:#e9ebf2"></span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="status-legend">
                        <a href="${readyUrl}">
                            <i class="swatch" style="background:#16955a"></i>
                            <span>Ready</span>
                            <b><fmt:formatNumber value="${dashboardData.ready}" groupingUsed="true"/></b>
                            <em><c:out value="${dashboardData.readyPercent}"/>%</em>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                        </a>
                        <a href="${waitingUrl}">
                            <i class="swatch" style="background:#06708a"></i>
                            <span>Waiting for DSC</span>
                            <b><fmt:formatNumber value="${dashboardData.waitingForDsc}" groupingUsed="true"/></b>
                            <em><c:out value="${dashboardData.waitingPercent}"/>%</em>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                        </a>
                        <a href="${failedUrl}">
                            <i class="swatch" style="background:#d2353f"></i>
                            <span>Download failed</span>
                            <b><fmt:formatNumber value="${dashboardData.downloadFailedStatus}" groupingUsed="true"/></b>
                            <em><c:out value="${dashboardData.downloadFailedPercent}"/>%</em>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                        </a>
                        <a href="${manufacturingUrl}">
                            <i class="swatch" style="background:#c9ccdc"></i>
                            <span>Manufacturing</span>
                            <b><fmt:formatNumber value="${dashboardData.manufacturing}" groupingUsed="true"/></b>
                            <em><c:out value="${dashboardData.manufacturingPercent}"/>%</em>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                        </a>
                        <a href="${unassignedUrl}">
                            <i class="swatch" style="background:#9aa3b8"></i>
                            <span>Unassigned</span>
                            <b><fmt:formatNumber value="${dashboardData.unassigned}" groupingUsed="true"/></b>
                            <em><c:out value="${dashboardData.unassignedPercent}"/>%</em>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                        </a>
                        <a href="${suspendedUrl}">
                            <i class="swatch" style="background:#f2a20c"></i>
                            <span>Suspended</span>
                            <b><fmt:formatNumber value="${dashboardData.suspended}" groupingUsed="true"/></b>
                            <em><c:out value="${dashboardData.suspendedPercent}"/>%</em>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                        </a>
                        <c:if test="${dashboardData.lost > 0}">
                            <a href="${lostUrl}">
                                <i class="swatch" style="background:#6b7280"></i>
                                <span>Lost</span>
                                <b><fmt:formatNumber value="${dashboardData.lost}" groupingUsed="true"/></b>
                                <em><c:out value="${dashboardData.lostPercent}"/>%</em>
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                            </a>
                        </c:if>
                        <c:if test="${dashboardData.personalising > 0}">
                            <a href="${personalisingUrl}">
                                <i class="swatch" style="background:#7c6cf0"></i>
                                <span>Personalising</span>
                                <b><fmt:formatNumber value="${dashboardData.personalising}" groupingUsed="true"/></b>
                                <em><c:out value="${dashboardData.personalisingPercent}"/>%</em>
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                            </a>
                        </c:if>
                        <c:if test="${dashboardData.otherStatus > 0}">
                            <a href="${ctx}/qdsdmanager">
                                <i class="swatch" style="background:#e9ebf2"></i>
                                <span>Other</span>
                                <b><fmt:formatNumber value="${dashboardData.otherStatus}" groupingUsed="true"/></b>
                                <em><c:out value="${dashboardData.otherStatusPercent}"/>%</em>
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                            </a>
                        </c:if>
                    </div>
                </article>
            </div>

            <article class="dash-card dash-attention">
                <div class="dash-panel-head">
                    <h2>Needs attention</h2>
                    <a href="${ctx}/report/failure">Open failure report</a>
                </div>
                <c:choose>
                    <c:when test="${empty dashboardData.attention}">
                        <p class="dash-stat-caption">Nothing in this range needs attention.</p>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="item" items="${dashboardData.attention}">
                            <a class="attn-row" href="${ctx}${item.href}">
                                <span class="attn-badge ${item.tone}" aria-hidden="true">
                                    <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8" /><path d="M12 8v5M12 16.5v.5" /></svg>
                                </span>
                                <span class="attn-copy">
                                    <strong><c:out value="${item.title}"/></strong>
                                    <span><c:out value="${item.detail}"/></span>
                                </span>
                                <span class="attn-chip ${item.tone}"><i></i><c:out value="${item.chip}"/></span>
                                <svg class="attn-open" viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
                            </a>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </article>
        </section>

    </main>
</section>

<script>
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");
        if (!menu || !button) {
            return;
        }
        menu.hidden = !menu.hidden;
        button.setAttribute("aria-expanded", String(!menu.hidden));
    }

    document.addEventListener("click", function(event) {
        const menu = document.getElementById("logoutMenu");
        const userMenu = document.querySelector(".user-menu");
        const button = document.querySelector(".user-chip");
        if (menu && userMenu && button && !userMenu.contains(event.target)) {
            menu.hidden = true;
            button.setAttribute("aria-expanded", "false");
        }
    });

    document.addEventListener("keydown", function(event) {
        if (event.key !== "Escape") {
            return;
        }
        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");
        if (!menu || !button) {
            return;
        }
        menu.hidden = true;
        button.setAttribute("aria-expanded", "false");
    });

    (function () {
        const toggle = document.getElementById("dashRangeToggle");
        const panel = document.getElementById("dashRangePanel");
        if (toggle && panel) {
            toggle.addEventListener("click", function() {
                panel.hidden = !panel.hidden;
                toggle.setAttribute("aria-expanded", panel.hidden ? "false" : "true");
            });
            document.addEventListener("click", function(event) {
                if (panel.hidden || toggle.contains(event.target) || panel.contains(event.target)) {
                    return;
                }
                panel.hidden = true;
                toggle.setAttribute("aria-expanded", "false");
            });
        }

        if (!window.Chart) {
            return;
        }
        const canvas = document.getElementById("chart-trend");
        if (!canvas) {
            return;
        }

        const labels = [
            <c:forEach var="label" items="${dashboardData.weekLabels}" varStatus="s">
                "<c:out value='${label}'/>"<c:if test="${not s.last}">,</c:if>
            </c:forEach>
        ];
        const metrics = {
            downloads: {
                summary: "<fmt:formatNumber value='${dashboardData.downloadTotal}' groupingUsed='true'/> downloads \u00b7 <fmt:formatNumber value='${dashboardData.downloadSucceeded}' groupingUsed='true'/> succeeded \u00b7 <fmt:formatNumber value='${dashboardData.downloadFailed}' groupingUsed='true'/> failed",
                okLabel: "Succeeded",
                ok: [<c:forEach var="value" items="${dashboardData.downloadSucceededByWeek}" varStatus="s">${value}<c:if test="${not s.last}">,</c:if></c:forEach>],
                bad: [<c:forEach var="value" items="${dashboardData.downloadFailedByWeek}" varStatus="s">${value}<c:if test="${not s.last}">,</c:if></c:forEach>]
            },
            signing: {
                summary: "<fmt:formatNumber value='${dashboardData.signingTotal}' groupingUsed='true'/> requests \u00b7 <fmt:formatNumber value='${dashboardData.signed}' groupingUsed='true'/> signed \u00b7 <fmt:formatNumber value='${dashboardData.signingFailed}' groupingUsed='true'/> failed",
                okLabel: "Signed",
                ok: [<c:forEach var="value" items="${dashboardData.signedByWeek}" varStatus="s">${value}<c:if test="${not s.last}">,</c:if></c:forEach>],
                bad: [<c:forEach var="value" items="${dashboardData.signingFailedByWeek}" varStatus="s">${value}<c:if test="${not s.last}">,</c:if></c:forEach>]
            }
        };

        if (labels.length === 0) {
            return;
        }

        const roundedTop = { topLeft: 4, topRight: 4, bottomLeft: 0, bottomRight: 0 };
        const chart = new Chart(canvas, {
            type: "bar",
            data: {
                labels: labels,
                datasets: [
                    {
                        data: metrics.downloads.ok,
                        backgroundColor: "#005df8",
                        stack: "week",
                        maxBarThickness: 40,
                        borderSkipped: false
                    },
                    {
                        data: metrics.downloads.bad,
                        backgroundColor: "#d2353f",
                        stack: "week",
                        maxBarThickness: 40,
                        borderRadius: roundedTop,
                        borderSkipped: false
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                animation: { duration: 250 },
                plugins: { legend: { display: false }, tooltip: { displayColors: false } },
                scales: {
                    x: {
                        stacked: true,
                        grid: { display: false },
                        ticks: { color: "#5a5f7d", font: { family: "Inter", size: 12 } }
                    },
                    y: {
                        stacked: true,
                        beginAtZero: true,
                        ticks: { color: "#696c80", precision: 0, font: { family: "Inter", size: 12 } },
                        grid: { color: "#e9ebf2" },
                        border: { display: false }
                    }
                }
            }
        });

        const summary = document.getElementById("trend-summary");
        const okLabel = document.getElementById("trend-ok-label");
        document.querySelectorAll("[data-metric]").forEach(function(button) {
            button.addEventListener("click", function() {
                const metric = metrics[button.getAttribute("data-metric")];
                if (!metric) {
                    return;
                }
                chart.data.datasets[0].data = metric.ok;
                chart.data.datasets[1].data = metric.bad;
                chart.update();
                if (summary) {
                    summary.textContent = metric.summary;
                }
                if (okLabel) {
                    okLabel.textContent = metric.okLabel;
                }
                document.querySelectorAll("[data-metric]").forEach(function(item) {
                    const on = item === button;
                    item.classList.toggle("is-active", on);
                    item.setAttribute("aria-pressed", on ? "true" : "false");
                });
            });
        });
    })();
</script>

</body>
</html>
