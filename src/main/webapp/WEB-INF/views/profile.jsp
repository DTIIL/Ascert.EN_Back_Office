<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>My profile | Ascert.EN</title>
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
                    <h1>My profile</h1>
                    <p>Personal details for the signed-in Back Office account.</p>
                </div>
            </header>

            <article class="settings-card">
                <h2>Personal details</h2>
                <dl>
                    <div>
                        <dt>Name</dt>
                        <dd><c:out value="${empty profileName ? '—' : profileName}"/></dd>
                    </div>
                    <div>
                        <dt>Work email</dt>
                        <dd><c:out value="${empty profileEmail ? '—' : profileEmail}"/></dd>
                    </div>
                    <div>
                        <dt>Mobile</dt>
                        <dd><c:out value="${empty profileMobile ? '—' : profileMobile}"/></dd>
                    </div>
                </dl>
            </article>

            <article class="settings-card">
                <h2>Access</h2>
                <dl>
                    <div>
                        <dt>Role</dt>
                        <dd><c:out value="${empty profileRole ? '—' : profileRole}"/></dd>
                    </div>
                    <div>
                        <dt>Workspace</dt>
                        <dd>Ascert.en Back Office</dd>
                    </div>
                </dl>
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
