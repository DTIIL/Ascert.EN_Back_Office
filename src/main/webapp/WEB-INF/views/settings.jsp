<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Settings | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=56">
</head>
<body>
<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">
        <section class="settings-page org-settings">
            <header class="page-head">
                <div>
                    <h1>Settings</h1>
                    <p>Organisation-wide rules for Ascert.en (DTII). Changes apply to every user and are recorded in the audit log.</p>
                </div>
                <span class="hs-admin">Admin only</span>
            </header>

            <div class="hs-stack">
            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Sign-in policy</h2>
                    <p>Applies to every Back Office user in Ascert.en (DTII).</p>
                </header>

                <div class="policy-row">
                    <div>
                        <strong>Require SSO</strong>
                        <span>Users must sign in with the organisation identity provider.</span>
                    </div>
                    <label class="policy-switch">
                        <input type="checkbox" checked disabled aria-label="Require SSO">
                        <span></span>
                    </label>
                </div>

                <div class="policy-row">
                    <div id="idle-timeout-label">
                        <strong>Sign out idle users after</strong>
                        <span>Users are signed out after this much inactivity.</span>
                    </div>
                    <select class="policy-select" aria-labelledby="idle-timeout-label">
                        <option>15 minutes</option>
                        <option selected>30 minutes</option>
                        <option>1 hour</option>
                        <option>4 hours</option>
                        <option>8 hours</option>
                    </select>
                </div>
            </article>

            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Alerts to admins</h2>
                    <p>Who hears about failures, and when.</p>
                </header>

                <div class="policy-row">
                    <div>
                        <strong>Email all admins on provisioning failure</strong>
                        <span>Sent as soon as a stage fails.</span>
                    </div>
                    <label class="policy-switch">
                        <input type="checkbox"
                               <c:if test="${emailAlerts}">checked</c:if>
                               aria-label="Email all admins on provisioning failure">
                        <span></span>
                    </label>
                </div>

                <div class="policy-row">
                    <div>
                        <strong>Email all admins on 3rd failed DSC download</strong>
                        <span>Sent when a QDSD moves to Download Failed.</span>
                    </div>
                    <label class="policy-switch">
                        <input type="checkbox" checked aria-label="Email all admins on 3rd failed DSC download">
                        <span></span>
                    </label>
                </div>
            </article>
            </div>
        </section>
    </main>
</section>

<script>
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");
        if (!menu) {
            return;
        }
        menu.hidden = !menu.hidden;
        if (button) {
            button.setAttribute("aria-expanded", String(!menu.hidden));
        }
    }

    document.addEventListener("click", function(event) {
        const menu = document.getElementById("logoutMenu");
        const userMenu = document.querySelector(".user-menu");
        if (menu && userMenu && !userMenu.contains(event.target)) {
            menu.hidden = true;
            const button = userMenu.querySelector(".user-chip");
            if (button) {
                button.setAttribute("aria-expanded", "false");
            }
        }
    });
</script>
</body>
</html>
