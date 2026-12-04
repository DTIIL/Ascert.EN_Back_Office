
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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=8">

</head>

<body>
<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="settings-page">

                <header class="page-head">
                    <div>
                        <h1>Organisation settings</h1>
                        <p>Account details and how this workspace notifies you.</p>
                    </div>
                </header>

                <div class="settings-grid">

                    <!-- Profile -->
                    <article class="settings-card">

                        <h2>Profile</h2>

                        <dl>
                            <div>
                                <dt>Name</dt>
                                <dd><c:out value="${userName}"/></dd>
                            </div>

                            <div>
                                <dt>Role</dt>
                                <dd><c:out value="${userRole}"/></dd>
                            </div>

                            <div>
                                <dt>Workspace</dt>
                                <dd>Ascert.en Back Office</dd>
                            </div>
                        </dl>

                    </article>

                    <!-- Preferences -->
                    <article class="settings-card">

                        <h2>Preferences</h2>

                        <form action="${pageContext.request.contextPath}/settings/preferences"
                              method="post">

                              <input type="hidden"
                                     name="${_csrf.parameterName}"
                                     value="${_csrf.token}">

                            <ul>

                                <li>
                                    <div class="preference-info">
                                        <strong>Email alerts</strong>
                                        <span>Provisioning failures and DSC download errors</span>
                                    </div>

                                    <label class="switch">
                                        <input type="checkbox"
                                               name="emailAlerts"
                                               value="true"
                                               <c:if test="${emailAlerts}">checked</c:if>>
                                        <span class="switch-slider"></span>
                                    </label>
                                </li>

                                <li>
                                    <div class="preference-info">
                                        <strong>Daily digest</strong>
                                        <span>A morning summary of signing activity</span>
                                    </div>

                                    <label class="switch">
                                        <input type="checkbox"
                                               name="dailyDigest"
                                               value="true"
                                               <c:if test="${dailyDigest}">checked</c:if>>
                                        <span class="switch-slider"></span>
                                    </label>
                                </li>

                                <li>
                                    <div class="preference-info">
                                        <strong>Session lock</strong>
                                        <span>Ask for a password again after 15 minutes idle</span>
                                    </div>

                                    <label class="switch">
                                        <input type="checkbox"
                                               name="sessionLockEnabled"
                                               value="true"
                                               <c:if test="${sessionLockEnabled}">checked</c:if>>
                                        <span class="switch-slider"></span>
                                    </label>
                                </li>

                            </ul>

                            <button type="submit" class="btn btn-primary">
                                Save preferences
                            </button>

                            <c:if test="${not empty successMessage}">
                                <p class="settings-success">${successMessage}</p>
                            </c:if>

                            <c:if test="${not empty errorMessage}">
                                <p class="settings-error"><c:out value="${errorMessage}"/></p>
                            </c:if>

                        </form>

                    </article>

                </div>

            </section>

        </main>
</section>

<script>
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
</script>

</body>
</html>
