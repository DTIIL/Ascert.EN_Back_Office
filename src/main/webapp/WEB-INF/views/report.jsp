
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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=8">

</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section>
                <header class="page-head">
                    <div>
                        <h1>Reports</h1>
                        <p>QDSDs, devices, and the exceptions that need a look.</p>
                    </div>
                </header>
                <div class="report-groups">
                    <section>
                        <h2>QDSDs and DSCs</h2>
                        <div class="report-grid">
                            <a class="report-card" href="${pageContext.request.contextPath}/report/qdsd-usage">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 7h6M9 11h6M9 15h3"/></svg>
                                    QDSD usage
                                </span>
                                <span class="report-content">View QDSD usage and activity information.</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/dsc-download">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12"/><path d="M7 10l5 5 5-5"/><path d="M5 21h14"/></svg>
                                    DSC downloads
                                </span>
                                <span class="report-content">View DSC download information.</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/signing">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4z"/></svg>
                                    Signing
                                </span>
                                <span class="report-content">View document signing information.</span>
                            </a>
                        </div>
                    </section>
                    <section>
                        <h2>Devices</h2>
                        <div class="report-grid">
                            <a class="report-card" href="${pageContext.request.contextPath}/report/provisioning">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4h16v16H4z"/><path d="M8 8h8M8 12h8M8 16h5"/></svg>
                                    Provisioning
                                </span>
                                <span class="report-content">View device provisioning and QDSD status information.</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/device">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="7" y="2" width="10" height="20" rx="2"/><path d="M10 5h4M11 18h2"/></svg>
                                    Devices
                                </span>
                                <span class="report-content">View registered device information.</span>
                            </a>
                            <a class="report-card" href="${pageContext.request.contextPath}/report/failure">
                                <span class="report-icon">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3 22 20H2L12 3z"/><path d="M12 9v5M12 17h.01"/></svg>
                                    Failures
                                </span>
                                <span class="report-content">View failure and error information.</span>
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
