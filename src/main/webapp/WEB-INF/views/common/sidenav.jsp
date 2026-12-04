<nav class="sidenav" aria-label="Main">

    <div class="sidenav-brand">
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
                        <rect x="3" y="3" width="8" height="8" rx="1.5"/>
                        <rect x="13" y="3" width="8" height="5" rx="1.5"/>
                        <rect x="13" y="10" width="8" height="11" rx="1.5"/>
                        <rect x="3" y="13" width="8" height="8" rx="1.5"/>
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
                        <rect x="6" y="3" width="12" height="18" rx="2"/>
                        <path d="M10 7h4M10 11h4M10 15h2"/>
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
                        <path d="M3 20V10l5 3V10l5 3V8l8 4v8H3z"/>
                        <path d="M7 20v-3h3v3M14 20v-3h3v3"/>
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
                        <circle cx="9" cy="8" r="3"/>
                        <path d="M3.5 19c.6-3 2.8-4.5 5.5-4.5s4.9 1.5 5.5 4.5"/>
                        <circle cx="17" cy="9" r="2.2"/>
                        <path d="M16.2 14.6c2 .4 3.5 1.6 4.3 4.4"/>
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
                        <path d="M6 3h8l4 4v14H6z"/>
                        <path d="M14 3v5h5M9 13h6M9 17h4"/>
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
                        <circle cx="12" cy="12" r="3"/>
                        <path d="M12 3.5v2.2M12 18.3v2.2M4.8 6.2l1.6 1.6M17.6 16.2l1.6 1.6M3.5 12h2.2M18.3 12h2.2M4.8 17.8l1.6-1.6M17.6 7.8l1.6-1.6"/>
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
                <span class="account-avatar" aria-hidden="true"><c:out value="${empty userName ? '?' : userName.substring(0, 1).toUpperCase()}"/></span>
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
                    <span><c:out value="${userRole}"/></span>
                </div>
                <a class="account-menu-link" role="menuitem" href="${pageContext.request.contextPath}/profile">
                    My profile
                </a>
                <a class="account-menu-link" role="menuitem" href="${pageContext.request.contextPath}/account">
                    Account settings
                </a>
                <form method="post" action="${pageContext.request.contextPath}/logout">
                    <input type="hidden"
                           name="${_csrf.parameterName}"
                           value="${_csrf.token}">
                    <button type="submit" class="logout-btn-minimal" role="menuitem">
                        Sign out
                    </button>
                </form>
            </div>
        </div>
    </div>

</nav>
