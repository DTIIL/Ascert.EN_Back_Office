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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=56">
</head>
<body>
<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">
        <section class="settings-page account-settings">
            <header class="page-head">
                <div>
                    <h1>Account settings</h1>
                    <p>Sign-in, sessions and notifications for your account.</p>
                </div>
            </header>

            <div class="hs-stack">
            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Sign-in &amp; security</h2>
                    <p>How you sign in to the Back Office.</p>
                </header>

                <div class="policy-row">
                    <div>
                        <strong>Sign-in method</strong>
                        <span>SSO via Ascert.en Azure AD. This is the only Back Office login method.</span>
                    </div>
                    <c:if test="${canSettings}">
                        <a class="hs-secondary" href="${pageContext.request.contextPath}/settings">Manage</a>
                    </c:if>
                </div>
            </article>

            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Where you're signed in</h2>
                    <p>Sign out anywhere you don't recognise.</p>
                </header>
                <c:forEach var="sessionRow" items="${accountSessions}">
                    <div class="session-row">
                        <span class="session-icon" aria-hidden="true">
                            <svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/></svg>
                        </span>
                        <div class="session-copy">
                            <strong>
                                <c:out value="${sessionRow.title}"/>
                                <c:if test="${sessionRow.current}"><span class="here-pill">This browser</span></c:if>
                            </strong>
                            <span class="session-meta"><c:out value="${sessionRow.detail}"/></span>
                        </div>
                        <c:choose>
                            <c:when test="${sessionRow.current}">
                                <form method="post" action="${pageContext.request.contextPath}/logout">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button type="submit" class="hs-link">Sign out</button>
                                </form>
                            </c:when>
                            <c:when test="${sessionRow.id != null}">
                                <form method="post" action="${pageContext.request.contextPath}/account/sessions/${sessionRow.id}/sign-out">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button type="submit" class="hs-link">Sign out</button>
                                </form>
                            </c:when>
                        </c:choose>
                    </div>
                </c:forEach>
                <c:if test="${accountHasOtherSessions}">
                    <form method="post" action="${pageContext.request.contextPath}/account/sessions/sign-out-others">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <button type="submit" class="link-danger">Sign out of other sessions</button>
                    </form>
                </c:if>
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
                        <span>One email each morning with failed downloads, signing and provisioning.</span>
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
            </div>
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
