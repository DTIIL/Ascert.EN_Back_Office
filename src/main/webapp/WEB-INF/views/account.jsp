<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Account settings | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=16">
</head>
<body>
<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">
        <section class="settings-page account-settings">
            <header class="page-head">
                <div>
                    <h1>Account settings</h1>
                    <p>Sign-in and notifications for your account.</p>
                </div>
            </header>

            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Sign-in &amp; security</h2>
                    <p>How you sign in to the Back Office.</p>
                </header>

                <div class="policy-row">
                    <div>
                        <strong>Sign-in method</strong>
                        <span>SSO via Ascert.en Azure AD. Email and password is also enabled for your account.</span>
                    </div>
                    <%-- Settings remains available in code. This link is hidden with the sidebar item. --%>
                    <c:if test="${canSettings and false}">
                        <a class="btn-quiet" href="${pageContext.request.contextPath}/settings">Manage</a>
                    </c:if>
                </div>

                <div class="policy-row">
                    <div>
                        <strong>Password</strong>
                        <span>Use at least 12 characters.</span>
                    </div>
                    <button type="button" class="btn-quiet">Change password</button>
                </div>
            </article>

            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Email notifications</h2>
                    <p>Sent to <c:out value="${empty accountEmail ? 'your work email' : accountEmail}"/>.</p>
                </header>

                <div class="policy-row">
                    <div>
                        <strong>Provisioning failures</strong>
                        <span>Email me when a device fails a provisioning stage.</span>
                    </div>
                    <label class="policy-switch">
                        <input type="checkbox" checked aria-label="Provisioning failures">
                        <span></span>
                    </label>
                </div>
                <div class="policy-row">
                    <div>
                        <strong>Daily failure digest</strong>
                        <span>Email me each morning with failed downloads, signing and provisioning.</span>
                    </div>
                    <label class="policy-switch">
                        <input type="checkbox" checked aria-label="Daily failure digest">
                        <span></span>
                    </label>
                </div>
                <div class="policy-row">
                    <div>
                        <strong>Weekly usage summary</strong>
                        <span>QDSD usage and success rates for the past week.</span>
                    </div>
                    <label class="policy-switch">
                        <input type="checkbox" aria-label="Weekly usage summary">
                        <span></span>
                    </label>
                </div>
            </article>
        </section>
    </main>
</section>

<script>
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");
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
