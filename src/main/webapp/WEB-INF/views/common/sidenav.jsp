<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<script>
    (function () {
        try {
            if (localStorage.getItem("sidenavCollapsed") === "1") {
                document.documentElement.classList.add("sidenav-collapsed");
            }
        } catch (e) { /* storage unavailable: stay expanded */ }
    })();
</script>
<nav class="sidenav" id="sidenav" aria-label="Main">

    <button type="button" class="sidenav-toggle" id="sidenavToggle"
            aria-controls="sidenav" aria-expanded="true" aria-label="Collapse sidebar" title="Collapse sidebar">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m14 7-5 5 5 5"/></svg>
    </button>

    <div class="sidenav-brand">
        <span class="sidenav-mark" aria-hidden="true">A</span>
        <span class="sidenav-logo">Ascert.en</span>
        <span class="sidenav-product">Back office</span>
    </div>

    <ul class="sidenav-list">

        <c:if test="${canDashboard}">
            <li>
                <a href="${pageContext.request.contextPath}/dashboard"
                   class="sidenav-link${activeModule eq 'DASHBOARD' ? ' active' : ''}"
                   <c:if test="${activeModule eq 'DASHBOARD'}">aria-current="page"</c:if>>
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <rect x="3" y="3" width="7" height="7" rx="1"/>
                        <rect x="14" y="3" width="7" height="7" rx="1"/>
                        <rect x="14" y="14" width="7" height="7" rx="1"/>
                        <rect x="3" y="14" width="7" height="7" rx="1"/>
                    </svg>
                    <span>Dashboard</span>
                </a>
            </li>
        </c:if>

        <c:if test="${canQdsd}">
            <li>
                <a href="${pageContext.request.contextPath}/qdsdmanager"
                   class="sidenav-link${activeModule eq 'QDSD_MANAGER' ? ' active' : ''}"
                   <c:if test="${activeModule eq 'QDSD_MANAGER'}">aria-current="page"</c:if>>
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 3v5h5"/>
                        <path d="M9 15.5 14 10.5"/>
                        <path d="M11 10.5h3v3"/>
                    </svg>
                    <span>QDSD Manager</span>
                </a>
            </li>
        </c:if>

        <c:if test="${canFactory}">
            <li>
                <a href="${pageContext.request.contextPath}/factoryprovising"
                   class="sidenav-link${activeModule eq 'FACTORY_PROVISIONING' ? ' active' : ''}"
                   <c:if test="${activeModule eq 'FACTORY_PROVISIONING'}">aria-current="page"</c:if>>
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M2 20a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V8l-7 5V8l-7 5V4a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/>
                        <path d="M17 18h1M12 18h1M7 18h1"/>
                    </svg>
                    <span>Factory provisioning</span>
                </a>
            </li>
        </c:if>

        <c:if test="${canUsers}">
            <li>
                <a href="${pageContext.request.contextPath}/user"
                   class="sidenav-link${activeModule eq 'USERS' ? ' active' : ''}"
                   <c:if test="${activeModule eq 'USERS'}">aria-current="page"</c:if>>
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <circle cx="12" cy="8" r="4"/>
                        <path d="M5 20v-1a5 5 0 0 1 5-5h4a5 5 0 0 1 5 5v1"/>
                    </svg>
                    <span>Users</span>
                </a>
            </li>
        </c:if>

        <c:if test="${canReports}">
            <li>
                <a href="${pageContext.request.contextPath}/report"
                   class="sidenav-link${activeModule eq 'REPORTS' ? ' active' : ''}"
                   <c:if test="${activeModule eq 'REPORTS'}">aria-current="page"</c:if>>
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <rect x="8" y="2" width="8" height="4" rx="1"/>
                        <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/>
                        <path d="M12 11h4M12 16h4M8 11h.01M8 16h.01"/>
                    </svg>
                    <span>Reports</span>
                </a>
            </li>
        </c:if>

        <c:if test="${canSettings}">
            <li>
                <a href="${pageContext.request.contextPath}/settings"
                   class="sidenav-link${activeModule eq 'SETTINGS' ? ' active' : ''}"
                   <c:if test="${activeModule eq 'SETTINGS'}">aria-current="page"</c:if>>
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"/>
                        <circle cx="12" cy="12" r="3"/>
                    </svg>
                    <span>Settings</span>
                </a>
            </li>
        </c:if>

    </ul>

    <div class="sidenav-foot">
        <div class="sidenav-rule"></div>
        <div class="user-menu">
            <button type="button"
                    class="account-button user-chip"
                    onclick="toggleUserMenu()"
                    aria-expanded="false"
                    aria-haspopup="menu"
                    aria-controls="logoutMenu">
                <c:set var="avatar" value="?"/>
                <c:if test="${not empty userName}">
                    <c:set var="nameParts" value="${fn:split(fn:trim(userName), ' ')}"/>
                    <c:set var="avatar" value="${fn:toUpperCase(fn:substring(nameParts[0], 0, 1))}"/>
                    <c:if test="${fn:length(nameParts) gt 1 and not empty nameParts[1]}">
                        <c:set var="avatar" value="${avatar}${fn:toUpperCase(fn:substring(nameParts[1], 0, 1))}"/>
                    </c:if>
                </c:if>
                <span class="account-avatar" aria-hidden="true"><c:out value="${avatar}"/></span>
                <span class="account-text">
                    <span class="account-name"><c:out value="${userName}"/></span>
                    <span class="account-role"><c:out value="${userRole}"/></span>
                </span>
                <svg class="account-caret" viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M6 9l6 6 6-6"/>
                </svg>
            </button>
            <div class="logout-container account-menu" id="logoutMenu" hidden role="menu">
                <div class="account-menu-head">
                    <strong><c:out value="${userName}"/></strong>
                    <span><c:out value="${userEmail}"/></span>
                </div>
                <a class="account-menu-link" role="menuitem" href="${pageContext.request.contextPath}/profile">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="3.2"/><path d="M5.5 19.2c.7-3.2 3-4.7 6.5-4.7s5.8 1.5 6.5 4.7"/></svg>
                    My profile
                </a>
                <a class="account-menu-link" role="menuitem" href="${pageContext.request.contextPath}/account">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="3"/><path d="M12 3.5v2.2M12 18.3v2.2M4.8 6.2l1.6 1.6M17.6 16.2l1.6 1.6M3.5 12h2.2M18.3 12h2.2M4.8 17.8l1.6-1.6M17.6 7.8l1.6-1.6"/></svg>
                    Account settings
                </a>
                <form method="post" action="${pageContext.request.contextPath}/logout">
                    <input type="hidden"
                           name="${_csrf.parameterName}"
                           value="${_csrf.token}">
                    <button type="submit" class="account-menu-link is-danger" role="menuitem">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M10 7V5.5A1.5 1.5 0 0 1 11.5 4h7A1.5 1.5 0 0 1 20 5.5v13a1.5 1.5 0 0 1-1.5 1.5h-7A1.5 1.5 0 0 1 10 18.5V17"/><path d="M4 12h10M11 8l4 4-4 4"/></svg>
                        Sign out
                    </button>
                </form>
            </div>
        </div>
    </div>

</nav>
<script>
    (function () {
        var root = document.documentElement;
        var toggle = document.getElementById("sidenavToggle");
        var links = document.querySelectorAll("#sidenav .sidenav-link");

        function sync() {
            var collapsed = root.classList.contains("sidenav-collapsed");
            var label = collapsed ? "Expand sidebar" : "Collapse sidebar";
            toggle.setAttribute("aria-expanded", collapsed ? "false" : "true");
            toggle.setAttribute("aria-label", label);
            toggle.setAttribute("title", label);
            links.forEach(function (link) {
                var text = link.querySelector("span");
                if (collapsed && text) {
                    link.setAttribute("title", text.textContent.trim());
                } else {
                    link.removeAttribute("title");
                }
            });
        }

        toggle.addEventListener("click", function () {
            var collapsed = root.classList.toggle("sidenav-collapsed");
            try {
                localStorage.setItem("sidenavCollapsed", collapsed ? "1" : "0");
            } catch (e) { /* ignore */ }
            sync();
        });

        sync();
        // Enable the width animation only after the first paint, so a saved state doesn't animate on load.
        requestAnimationFrame(function () {
            root.classList.add("sidenav-ready");
        });
    })();
</script>
