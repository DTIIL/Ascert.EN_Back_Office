
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html>
<head>
    <title>Reports | Ascert.EN</title>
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

            <section class="reports-home">
                <header class="page-head">
                    <div>
                        <h1>Reports</h1>
                        <p>Pick a report, filter it, and export to Excel.</p>
                    </div>
                </header>
                <div class="report-groups">
                    <section>
                        <h2>QDSDs &amp; DSCs</h2>
                        <div class="report-grid">
                            <a class="report-card" href="${pageContext.request.contextPath}/report/qdsd-usage">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 7h6M9 11h6M9 15h3"/></svg>
                                    QDSD usage report
                                </span>
                                <span class="report-content">Operations, successes and failures per QDSD.<small>Filter by date, Subscriber, status · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/dsc-download">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="M7 10l5 5 5-5"/><path d="M5 21h14"/></svg>
                                    DSC download report
                                </span>
                                <span class="report-content">Every DSC download attempt with its result and error.<small>Filter by date, status, CA · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/signing">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4z"/></svg>
                                    Signing report
                                </span>
                                <span class="report-content">Signing requests with result and error details.<small>Filter by date, status, Subscriber · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                        </div>
                    </section>
                    <section>
                        <h2>Devices</h2>
                        <div class="report-grid">
                            <a class="report-card" href="${pageContext.request.contextPath}/report/provisioning">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4h16v16H4z"/><path d="M8 8h8M8 12h8M8 16h5"/></svg>
                                    Provisioning report
                                </span>
                                <span class="report-content">Where every device is in factory provisioning.<small>Filter by date, factory, status · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/device">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="7" y="2" width="10" height="20" rx="2"/><path d="M10 5h4M11 18h2"/></svg>
                                    Device inventory report
                                </span>
                                <span class="report-content">Devices, serials and who they're assigned to.<small>Filter by factory, state · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                        </div>
                    </section>
                    <section>
                        <h2>Users &amp; audit</h2>
                        <div class="report-grid">
                            <a class="report-card" href="${pageContext.request.contextPath}/report/user">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="9" cy="8" r="3"/><path d="M3.5 19c.6-3 2.8-4.5 5.5-4.5s4.9 1.5 5.5 4.5"/></svg>
                                    User report
                                </span>
                                <span class="report-content">Back Office users, roles and last login.<small>Filter by role, status · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/audit">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 3h8l4 4v14H6z"/><path d="M14 3v5h5M9 13h6M9 17h4"/></svg>
                                    Audit report
                                </span>
                                <span class="report-content">Who did what, when — admin, system and Subscriber events.<small>Filter by date, actor, action · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                        </div>
                    </section>
                    <section>
                        <h2>Exceptions &amp; files</h2>
                        <div class="report-grid">
                            <a class="report-card" href="${pageContext.request.contextPath}/report/failure">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3 22 20H2L12 3z"/><path d="M12 9v5M12 17h.01"/></svg>
                                    Failure report
                                </span>
                                <span class="report-content">Failed provisioning, DSC downloads and signing in one place.<small>Filter by date, type · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/file-download">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="M7 10l5 5 5-5"/><path d="M5 21h14"/></svg>
                                    File download report
                                </span>
                                <span class="report-content">Guides, certificates, firmware and exports downloaded from the platform.<small>Filter by date, file type, user · Excel</small></span>
                                <span class="report-chevron" aria-hidden="true">›</span>
                            </a>
                        </div>
                    </section>
                </div>
            </section>

        </main>
</section>

<script>
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        menu.hidden = !menu.hidden;
    }
</script>

</body>
</html>
