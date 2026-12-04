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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=12">
</head>
<body>
<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">
        <section class="settings-page">
            <header class="page-head">
                <div>
                    <h1>Account settings</h1>
                    <p>Sign-in history and the alerts shown for this account.</p>
                </div>
            </header>

            <article class="settings-card">
                <h2>Sign-in</h2>
                <dl>
                    <div>
                        <dt>Work email</dt>
                        <dd><c:out value="${empty accountEmail ? '—' : accountEmail}"/></dd>
                    </div>
                </dl>
            </article>

            <article class="settings-card">
                <h2>Recent sign-ins</h2>
                <c:choose>
                    <c:when test="${empty signIns}">
                        <p>No sign-in has been recorded for this account.</p>
                    </c:when>
                    <c:otherwise>
                        <ul>
                            <c:forEach var="signIn" items="${signIns}">
                                <li>
                                    <div>
                                        <strong><c:out value="${signIn.title}"/></strong>
                                        <span><c:out value="${signIn.detail}"/></span>
                                    </div>
                                </li>
                            </c:forEach>
                        </ul>
                    </c:otherwise>
                </c:choose>
            </article>

            <article class="settings-card">
                <h2>Email notifications</h2>
                <ul>
                    <li>
                        <div class="preference-info">
                            <strong>Email alerts</strong>
                            <span>Provisioning failures and DSC download errors</span>
                        </div>
                        <label class="switch">
                            <input type="checkbox" checked aria-label="Email alerts">
                            <span class="switch-slider"></span>
                        </label>
                    </li>
                    <li>
                        <div class="preference-info">
                            <strong>Daily digest</strong>
                            <span>A morning summary of signing activity</span>
                        </div>
                        <label class="switch">
                            <input type="checkbox" aria-label="Daily digest">
                            <span class="switch-slider"></span>
                        </label>
                    </li>
                    <li>
                        <div class="preference-info">
                            <strong>Session lock</strong>
                            <span>Ask for a password again after 15 minutes idle</span>
                        </div>
                        <label class="switch">
                            <input type="checkbox" checked aria-label="Session lock">
                            <span class="switch-slider"></span>
                        </label>
                    </li>
                </ul>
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
