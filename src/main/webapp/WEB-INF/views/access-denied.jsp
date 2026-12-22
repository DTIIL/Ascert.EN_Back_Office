<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Access denied | Ascert.EN</title>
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

            <section class="dashboard-section">

                <header class="page-head">

                    <div>
                        <h1>Access denied</h1>

                        <p>
                            Your role does not include that page.
                            Use the menu to open a page you can access.
                        </p>
                    </div>

                </header>

            </section>

        </main>
</section>

<script>
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");
        const open = menu.hasAttribute("hidden");

        if (open) {
            menu.removeAttribute("hidden");
            button.setAttribute("aria-expanded", "true");
        } else {
            menu.setAttribute("hidden", "");
            button.setAttribute("aria-expanded", "false");
        }
    }
</script>

</body>
</html>
