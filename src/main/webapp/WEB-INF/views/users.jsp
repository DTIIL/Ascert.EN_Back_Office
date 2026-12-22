<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html>
<head>
    <title>Users | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/assets/css/globals.css?v=56">
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

        <c:if test="${not empty success}">
            <div class="users-snack" role="status"><c:out value="${success}"/></div>
        </c:if>

        <c:if test="${not empty error}">
            <div class="users-message error">
                <c:out value="${error}"/>
            </div>
        </c:if>

        <section class="users-page fixed-table-page">
            <header class="users-bar">
                <div>
                    <h1>Users</h1>
                    <p>Manage who can use the Back Office and what they can do.</p>
                </div>
                <a class="users-add" href="${ctx}/user?showForm=true">+ Add user</a>
            </header>

            <div class="users-chips" id="userChips" data-chip-filter="#user-grid">
                <button class="bo-chip${empty selectedStatus ? ' is-on' : ''}" type="button" data-value="">All <c:out value="${statusCounts['all']}"/></button>
                <button class="bo-chip${selectedStatus eq 'Active' ? ' is-on' : ''}" type="button" data-value="Active">Active <c:out value="${statusCounts['Active']}"/></button>
                <button class="bo-chip${selectedStatus eq 'Invited' ? ' is-on' : ''}" type="button" data-value="Invited">Invited <c:out value="${statusCounts['Invited']}"/></button>
                <button class="bo-chip${selectedStatus eq 'Suspended' ? ' is-on' : ''}" type="button" data-value="Suspended">Suspended <c:out value="${statusCounts['Suspended']}"/></button>
            </div>

            <div class="data-grid fixed-table-card" id="user-grid">
                <form class="toolbar" id="userFilterForm" method="get" action="${ctx}/user">
                    <input type="hidden" name="status" id="userStatusField" value="<c:out value='${selectedStatus}'/>">
                    <input type="hidden" name="size" value="<c:out value='${pageSize}'/>">
                    <input class="custom-input"
                           type="search"
                           id="userSearch"
                           name="search"
                           value="<c:out value='${searchTerm}'/>"
                           placeholder="Search name, email or mobile"
                           aria-label="Search users"
                           autocomplete="off">
                    <select id="roleFilter" name="role" aria-label="Role">
                        <option value="">Role</option>
                        <c:forEach var="option" items="${roleOptions}">
                            <option value="<c:out value='${option}'/>" ${selectedRole eq option ? 'selected' : ''}>
                                <c:out value="${option}"/>
                            </option>
                        </c:forEach>
                    </select>
                    <select id="userSort" name="sort" aria-label="Sort">
                        <option value="name" ${selectedSort eq 'name' ? 'selected' : ''}>Sort: Name</option>
                        <option value="role" ${selectedSort eq 'role' ? 'selected' : ''}>Sort: Role</option>
                    </select>
                </form>

                <div class="fixed-table-scroll">
                <table class="data-table" id="usersTable">
                    <thead>
                        <tr>
                            <th class="col-user" data-nosort>User</th>
                            <th class="col-email" data-nosort>Email</th>
                            <th class="col-mobile" data-nosort>Mobile</th>
                            <th class="col-role" data-nosort>Role</th>
                            <th class="col-status" data-nosort>Status</th>
                            <th class="col-login" data-nosort>Last login</th>
                            <th class="col-menu" data-nosort>Action</th>
                        </tr>
                    </thead>
                    <tbody id="usersTableBody">
                        <c:forEach var="user" items="${users}">
                            <c:set var="assignedRole" value="${rolesById[user.userRole]}"/>
                            <c:set var="statusLabel" value="Unknown"/>
                            <c:set var="statusTone" value="neutral"/>
                            <c:choose>
                                <c:when test="${user.status == 1}">
                                    <c:set var="statusLabel" value="Active"/>
                                    <c:set var="statusTone" value="success"/>
                                </c:when>
                                <c:when test="${user.status == 2}">
                                    <c:set var="statusLabel" value="Suspended"/>
                                    <c:set var="statusTone" value="warning"/>
                                </c:when>
                                <c:when test="${user.status == 3}">
                                    <c:set var="statusLabel" value="Invited"/>
                                    <c:set var="statusTone" value="info"/>
                                </c:when>
                            </c:choose>
                            <tr class="data-row"
                                data-href="${ctx}/user?editId=${user.id}"
                                data-filter="${statusLabel}"
                                data-role="<c:out value='${assignedRole.userRole}'/>"
                                data-user-id="${user.id}"
                                data-search="<c:out value='${user.name} ${user.emailId} ${user.mobileNumber}'/>">
                                <td class="users-name">
                                    <div class="cell-title"><c:out value="${user.name}" default="—"/></div>
                                </td>
                                <td class="users-email"><c:out value="${empty user.emailId ? '—' : pii.email(user.emailId)}"/></td>
                                <td><c:out value="${empty user.mobileNumber ? '—' : pii.mobile(user.mobileNumber)}"/></td>
                                <td data-role-cell>
                                    <c:out value="${assignedRole.userRole}" default="—"/>
                                    <c:if test="${not empty assignedRole && assignedRole.active != 1}"> (inactive)</c:if>
                                </td>
                                <td>
                                    <span class="qdsd-pill is-${statusTone}"><i></i><c:out value="${statusLabel}"/></span>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty lastLoginByUserId[user.id]}">
                                            <c:out value="${lastLoginByUserId[user.id]}"/>
                                        </c:when>
                                        <c:when test="${user.status == 3}">Never</c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="col-menu" data-search-ignore>
                                    <div class="row-menu" data-row-menu>
                                        <button class="row-menu-toggle"
                                                type="button"
                                                data-row-menu-toggle
                                                aria-label="Actions for <c:out value='${user.name}'/>"
                                                aria-expanded="false"
                                                aria-haspopup="menu">&#8942;</button>
                                        <div class="row-menu-panel" data-row-menu-panel role="menu" hidden>
                                            <a role="menuitem" href="${ctx}/user?editId=${user.id}">Edit user</a>
                                            <form method="post" action="${ctx}/user/update">
                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                <input type="hidden" name="id" value="${user.id}">
                                                <input type="hidden" name="name" value="<c:out value='${user.name}'/>">
                                                <input type="hidden" name="emailId" value="<c:out value='${user.emailId}'/>">
                                                <input type="hidden" name="mobileNumber" value="<c:out value='${user.mobileNumber}'/>">
                                                <input type="hidden" name="userRole" value="${user.userRole}">
                                                <c:choose>
                                                    <c:when test="${user.status == 2}">
                                                        <input type="hidden" name="status" value="1">
                                                        <button class="is-danger" type="submit" role="menuitem">Activate user</button>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <input type="hidden" name="status" value="2">
                                                        <button class="is-danger" type="submit" role="menuitem">Suspend user</button>
                                                    </c:otherwise>
                                                </c:choose>
                                            </form>
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty users}">
                            <tr>
                                <td colspan="7" class="users-empty">
                                    <c:choose>
                                        <c:when test="${not empty searchTerm or not empty selectedStatus or not empty selectedRole}">
                                            No users match the current search or filters.
                                        </c:when>
                                        <c:otherwise>No users found.</c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
                </div>

                <c:if test="${totalRecords > 0}">
                <c:set var="pagerPages" value="${totalPages > 0 ? totalPages : 1}"/>
                <c:set var="rangeStart" value="${(currentPage - 1) * pageSize + 1}"/>
                <c:set var="rangeEnd" value="${currentPage * pageSize > totalRecords ? totalRecords : currentPage * pageSize}"/>
                <div class="grid-pager users-pagination">
                    <div class="pagination-left">
                        <label class="pager-size" for="pageSize">Rows
                            <select id="pageSize" class="grid-page-size">
                                <c:forEach var="sizeOption" items="${pageSizeOptions}">
                                    <option value="${sizeOption}" ${sizeOption == pageSize ? 'selected' : ''}>${sizeOption}</option>
                                </c:forEach>
                            </select>
                        </label>
                        <span class="grid-pager-info" id="recordInfo">
                            Showing <c:out value="${rangeStart}"/>–<c:out value="${rangeEnd}"/> of <c:out value="${totalRecords}"/> records
                        </span>
                    </div>
                    <nav class="page-nav" id="pageNav" aria-label="Pagination"
                         data-current="${currentPage}"
                         data-total="${pagerPages}"></nav>
                </div>
                </c:if>
            </div>
        </section>

        <c:if test="${showForm}">
            <a class="user-drawer-backdrop" href="${ctx}/user" aria-label="Close user panel"></a>
            <aside class="user-drawer" role="dialog" aria-modal="true" aria-labelledby="user-drawer-title">
                <div class="user-drawer-head">
                    <div>
                        <h2 id="user-drawer-title">
                            <c:out value="${editMode ? 'Edit user' : 'Add user'}"/>
                        </h2>
                        <p id="user-drawer-sub">
                            <c:choose>
                                <c:when test="${editMode}"><c:out value="${editingUser.name}"/></c:when>
                                <c:otherwise>They'll get an email invitation to set up access.</c:otherwise>
                            </c:choose>
                        </p>
                    </div>
                    <a class="user-drawer-close" href="${ctx}/user" aria-label="Close">&times;</a>
                </div>

                <form id="userForm" method="post" action="${ctx}${editMode ? '/user/update' : '/user/add'}" data-editing-id="${editMode ? editingUser.id : ''}" autocomplete="off" novalidate>
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                    <div class="user-drawer-body">
                    <c:if test="${editMode}">
                        <input type="hidden" name="id" value="${editingUser.id}">
                    </c:if>

                    <c:if test="${not editMode}">
                        <input type="hidden" name="platform" id="platform" value="${empty platform ? 'backoffice' : platform}">
                        <input class="user-platform-radio" type="radio" name="userPlatformUi" id="userPlatformBack" value="backoffice" ${empty platform || platform == 'backoffice' ? 'checked="checked"' : ''}>
                        <input class="user-platform-radio" type="radio" name="userPlatformUi" id="userPlatformFactory" value="factory" ${platform == 'factory' ? 'checked="checked"' : ''}>
                        <div class="user-platform-pick" role="group" aria-label="Platform">
                            <label class="user-platform-card" for="userPlatformBack">
                                <strong>Back Office</strong>
                                <span>Signs in here with their Microsoft 365 account.</span>
                            </label>
                            <label class="user-platform-card" for="userPlatformFactory">
                                <strong>Factory provision</strong>
                                <span>Runs the Factory Desktop Tool at an assigned station.</span>
                            </label>
                        </div>
                    </c:if>

                    <div class="user-form-panel user-form-panel--backoffice" data-user-panel="backoffice">
                        <div class="user-field">
                            <label for="fullName">Full name</label>
                            <input id="fullName" name="name" type="text" placeholder="Enter full name" autocomplete="off" value="<c:out value='${editingUser.name}'/>" class="${empty fieldErrors.fullName ? '' : 'is-invalid'}" aria-describedby="fullName-error">
                            <span class="field-error" id="fullName-error" aria-live="polite"><c:out value="${fieldErrors.fullName}"/></span>
                        </div>
                        <div class="user-field">
                            <label for="email">Work email</label>
                            <input id="email" name="emailId" type="email" placeholder="name@company.com" autocomplete="off" value="<c:out value='${editingUser.emailId}'/>" ${editMode ? 'readonly' : ''} class="${empty fieldErrors.email ? '' : 'is-invalid'}" aria-describedby="email-error">
                            <span class="field-error" id="email-error" aria-live="polite"><c:out value="${fieldErrors.email}"/></span>
                        </div>
                        <div class="user-field">
                            <label for="mobile">Mobile number</label>
                            <input id="mobile" name="mobileNumber" type="tel" placeholder="Enter mobile number" autocomplete="off" value="<c:out value='${editingUser.mobileNumber}'/>" class="${empty fieldErrors.mobile ? '' : 'is-invalid'}" aria-describedby="mobile-error">
                            <span class="field-error" id="mobile-error" aria-live="polite"><c:out value="${fieldErrors.mobile}"/></span>
                        </div>
                        <div class="user-field">
                            <span id="role-label">Role</span>
                            <div class="users-roles" role="radiogroup" aria-labelledby="role-label">
                                <c:forEach var="role" items="${roles}">
                                    <c:set var="roleKey" value="${fn:toLowerCase(role.userRole)}"/>
                                    <label class="users-role">
                                        <input type="radio" name="roleChoice" value="${role.id}" ${editMode && editingUser.userRole == role.id ? 'checked' : ''}>
                                        <span>
                                            <strong><c:out value="${role.userRole}"/></strong>
                                            <em>
                                                <c:choose>
                                                    <c:when test="${fn:contains(roleKey, 'admin')}">Everything, including users and organisation settings.</c:when>
                                                    <c:when test="${fn:contains(roleKey, 'view')}">Read-only access to the dashboard, records and reports.</c:when>
                                                    <c:otherwise>Monitors QDSDs and provisioning.</c:otherwise>
                                                </c:choose>
                                            </em>
                                        </span>
                                    </label>
                                </c:forEach>
                            </div>
                            <select id="role" name="userRole" class="users-role-select ${empty fieldErrors.role ? '' : 'is-invalid'}" aria-describedby="role-error">
                                <option value="" ${empty editingUser.userRole ? 'selected' : ''}>Select role</option>
                                <c:forEach var="role" items="${roles}">
                                    <option value="${role.id}" <c:if test="${editMode && editingUser.userRole == role.id}">selected</c:if>>
                                        <c:out value="${role.userRole}"/><c:if test="${role.active != 1}"> (inactive)</c:if>
                                    </option>
                                </c:forEach>
                            </select>
                            <span class="field-error" id="role-error" aria-live="polite"><c:out value="${fieldErrors.role}"/></span>
                        </div>
                        <c:choose>
                            <c:when test="${editMode}">
                                <div class="user-toggle-row">
                                    <div>
                                        <strong>Account active</strong>
                                        <span>Turn off to suspend. They're signed out immediately and can't sign in until reactivated.</span>
                                    </div>
                                    <button type="button" class="switch${editingUser.status == 1 ? ' on' : ''}" id="accountActive" aria-pressed="${editingUser.status == 1}">
                                        <span></span>
                                    </button>
                                </div>
                                <input type="hidden" id="status" name="status" value="${editingUser.status}">
                                <span class="field-error" id="status-error" aria-live="polite"><c:out value="${fieldErrors.status}"/></span>
                            </c:when>
                            <c:otherwise>
                                <input type="hidden" id="status" name="status" value="3">
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <c:if test="${not editMode}">
                        <div class="user-form-panel user-form-panel--factory" data-user-panel="factory">
                            <div class="user-field">
                                <label for="operatorName">Operator name</label>
                                <input id="operatorName" name="operatorName" type="text" placeholder="Enter operator name" autocomplete="off" value="<c:out value='${operatorName}'/>" class="${empty fieldErrors.operatorName ? '' : 'is-invalid'}" aria-describedby="operatorName-error">
                                <span class="field-error" id="operatorName-error" aria-live="polite"><c:out value="${fieldErrors.operatorName}"/></span>
                            </div>
                            <div class="user-field">
                                <label for="operatorId">Operator ID</label>
                                <input id="operatorId" name="operatorId" type="text" placeholder="OP-1042" autocomplete="off" value="<c:out value='${operatorId}'/>" class="${empty fieldErrors.operatorId ? '' : 'is-invalid'}" aria-describedby="operatorId-error">
                                <span class="field-error" id="operatorId-error" aria-live="polite"><c:out value="${fieldErrors.operatorId}"/></span>
                            </div>
                            <div class="user-field">
                                <label for="factoryId">Factory</label>
                                <select id="factoryId" name="factoryId" class="${empty fieldErrors.factoryId ? '' : 'is-invalid'}" aria-describedby="factoryId-error">
                                    <option value="" ${empty factoryId ? 'selected' : ''}>Select factory</option>
                                    <c:forEach var="factory" items="${factories}">
                                        <option value="${factory.id}" ${factoryId == factory.id ? 'selected' : ''}><c:out value="${factory.name}"/></option>
                                    </c:forEach>
                                </select>
                                <span class="field-error" id="factoryId-error" aria-live="polite"><c:out value="${fieldErrors.factoryId}"/></span>
                            </div>
                            <div class="user-field">
                                <label for="operatorStatus">Status</label>
                                <c:set var="defaultOperatorStatus" value=""/>
                                <c:forEach var="statusOption" items="${operatorStatuses}">
                                    <c:if test="${empty defaultOperatorStatus && fn:toLowerCase(statusOption.name) == 'active'}">
                                        <c:set var="defaultOperatorStatus" value="${statusOption.id}"/>
                                    </c:if>
                                </c:forEach>
                                <c:if test="${empty defaultOperatorStatus && not empty operatorStatuses}">
                                    <c:set var="defaultOperatorStatus" value="${operatorStatuses[0].id}"/>
                                </c:if>
                                <c:set var="selectedOperatorStatus" value="${empty operatorStatus ? defaultOperatorStatus : operatorStatus}"/>
                                <select id="operatorStatus" name="operatorStatus" class="${empty fieldErrors.operatorStatus ? '' : 'is-invalid'}" aria-describedby="operatorStatus-error">
                                    <option value="" ${empty selectedOperatorStatus ? 'selected' : ''}>Select status</option>
                                    <c:forEach var="statusOption" items="${operatorStatuses}">
                                        <option value="${statusOption.id}" ${selectedOperatorStatus == statusOption.id ? 'selected' : ''}><c:out value="${statusOption.name}"/></option>
                                    </c:forEach>
                                </select>
                                <span class="field-error" id="operatorStatus-error" aria-live="polite"><c:out value="${fieldErrors.operatorStatus}"/></span>
                            </div>
                            <div class="user-field" id="stationField" hidden>
                                <span class="user-field-label" id="stations-label">Station</span>
                                <div class="user-checklist" id="stationList" role="radiogroup" aria-labelledby="stations-label"></div>
                                <p class="user-field-hint" id="stationEmpty" hidden>No enrolled station is available for the selected factory.</p>
                                <span class="user-field-hint">Only stations enrolled for the selected factory. The station certificate stays in the station.</span>
                                <span class="field-error" id="stations-error" aria-live="polite"><c:out value="${fieldErrors.station}"/></span>
                            </div>
                            <div id="stationSource" hidden>
                                <c:forEach var="stationOption" items="${stations}">
                                    <span data-station-id="${stationOption.id}"
                                          data-factory-id="${stationOption.factoryId}"
                                          data-station-name="<c:out value='${stationOption.name}'/>"></span>
                                </c:forEach>
                            </div>
                            <div class="callout user-factory-note">This person does not sign in to the Back Office and is not given a Back Office role. There is no password and no factory-wipe permission on this form.</div>
                        </div>
                    </c:if>
                    </div>

                    <div class="user-drawer-foot">
                        <a class="bo-btn" href="${ctx}/user">Cancel</a>
                        <button type="submit" class="bo-btn bo-btn-primary" id="userSubmitBtn">
                            <c:choose>
                                <c:when test="${editMode}">Save changes</c:when>
                                <c:when test="${platform == 'factory'}">Create operator</c:when>
                                <c:otherwise>Send invite</c:otherwise>
                            </c:choose>
                        </button>
                    </div>
                </form>
            </aside>
        </c:if>

    </main>
</section>

<script src="${ctx}/js/ui-persist.js"></script>
<script src="${ctx}/js/table-pager.js"></script>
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

    const filterForm = document.getElementById("userFilterForm");
    const searchInput = document.getElementById("userSearch");
    const statusField = document.getElementById("userStatusField");
    let searchTimer = null;
    let searchRequestId = 0;
    let lastSearchedValue = searchInput ? searchInput.value : "";

    function buildUserUrl(overrides) {
        const action = filterForm.getAttribute("action") || window.location.pathname;
        const url = new URL(action, window.location.origin);
        const params = new URLSearchParams(new FormData(filterForm));
        if (overrides) {
            Object.keys(overrides).forEach(function(key) {
                const value = overrides[key];
                if (value === null || value === undefined || value === "") {
                    params.delete(key);
                } else {
                    params.set(key, String(value));
                }
            });
        }
        url.search = params.toString();
        return url;
    }

    function bindRowMenus() {
        document.querySelectorAll("[data-row-menu]").forEach(function(menu) {
            const toggle = menu.querySelector("[data-row-menu-toggle]");
            const panel = menu.querySelector("[data-row-menu-panel]");
            if (!toggle || !panel) {
                return;
            }
            toggle.onclick = function(event) {
                event.stopPropagation();
                const willOpen = panel.hidden;
                document.querySelectorAll("[data-row-menu-panel]").forEach(function(other) {
                    other.hidden = true;
                });
                document.querySelectorAll("[data-row-menu-toggle]").forEach(function(other) {
                    other.setAttribute("aria-expanded", "false");
                });
                panel.hidden = !willOpen;
                toggle.setAttribute("aria-expanded", willOpen ? "true" : "false");
            };
        });
    }

    function bindRowClicks() {
        document.querySelectorAll("tr[data-href]").forEach(function(row) {
            row.onclick = function(event) {
                if (event.target.closest("a, button, form, .row-menu")) {
                    return;
                }
                window.location.href = row.dataset.href;
            };
        });
    }

    function bindPageSize() {
        const pageSizeSelect = document.getElementById("pageSize");
        if (!pageSizeSelect) {
            return;
        }
        pageSizeSelect.onchange = function() {
            const sizeField = filterForm.querySelector('input[name="size"]');
            if (sizeField) {
                sizeField.value = this.value;
            }
            window.location.href = buildUserUrl({ size: this.value, page: "1" }).toString();
        };
    }

    function bindPager() {
        const pageNav = document.getElementById("pageNav");
        if (!pageNav || !window.TablePager) {
            return;
        }
        window.TablePager.render(
            pageNav,
            Number(pageNav.dataset.current) || 1,
            Number(pageNav.dataset.total) || 1,
            function (page) {
                window.location.href = buildUserUrl({ page: String(page) }).toString();
            }
        );
    }

    function restoreSearchFocus() {
        if (!searchInput) {
            return;
        }
        searchInput.focus();
        try {
            const end = searchInput.value.length;
            searchInput.setSelectionRange(end, end);
        } catch (e) {
            // ignore
        }
    }

    function refreshUserResults(searchValue) {
        const requestId = ++searchRequestId;
        const url = buildUserUrl({
            search: searchValue == null ? "" : searchValue,
            page: "1"
        });
        return fetch(url.toString(), {
            credentials: "same-origin",
            headers: {
                "X-Requested-With": "XMLHttpRequest",
                "Accept": "text/html"
            }
        }).then(function(response) {
            if (requestId !== searchRequestId) {
                return null;
            }
            if (response.redirected && /\/login(\?|$)/i.test(response.url)) {
                window.location.href = response.url;
                return null;
            }
            if (!response.ok) {
                throw new Error("User search failed");
            }
            return response.text();
        }).then(function(html) {
            if (html == null || requestId !== searchRequestId) {
                return;
            }
            const doc = new DOMParser().parseFromString(html, "text/html");
            const newChips = doc.querySelector("#userChips");
            const currentChips = document.querySelector("#userChips");
            if (newChips && currentChips) {
                currentChips.replaceWith(newChips);
                bindChips();
            }
            const newGrid = doc.querySelector("#user-grid");
            const currentGrid = document.querySelector("#user-grid");
            if (!newGrid || !currentGrid) {
                window.location.href = url.toString();
                return;
            }
            // Keep the live search input; only replace table + pager.
            const newTable = newGrid.querySelector("#usersTable");
            const currentTable = currentGrid.querySelector("#usersTable");
            if (newTable && currentTable) {
                currentTable.replaceWith(newTable);
            }
            const newPager = newGrid.querySelector(".grid-pager");
            const currentPager = currentGrid.querySelector(".grid-pager");
            if (newPager && currentPager) {
                currentPager.replaceWith(newPager);
            } else if (newPager && !currentPager) {
                currentGrid.appendChild(newPager);
            } else if (!newPager && currentPager) {
                currentPager.remove();
            }
            lastSearchedValue = searchValue == null ? "" : searchValue;
            history.replaceState(null, "", url.pathname + url.search);
            bindRowMenus();
            bindRowClicks();
            bindPageSize();
            bindPager();
            restoreSearchFocus();
        }).catch(function() {
            if (requestId === searchRequestId) {
                filterForm.submit();
            }
        });
    }

    function bindChips() {
        document.querySelectorAll("#userChips .bo-chip").forEach(function(chip) {
            chip.onclick = function() {
                if (statusField) {
                    statusField.value = chip.dataset.value || "";
                }
                if (window.UiPersist) {
                    window.UiPersist.set("status", statusField ? statusField.value : null);
                }
                window.location.href = buildUserUrl({
                    status: statusField ? statusField.value : "",
                    page: "1"
                }).toString();
            };
        });
    }

    bindChips();
    bindRowMenus();
    bindRowClicks();
    bindPageSize();
    bindPager();

    document.querySelectorAll(".users-role input").forEach(function(radio) {
        radio.addEventListener("change", function() {
            const roleSelect = document.getElementById("role");
            if (roleSelect) roleSelect.value = radio.value;
        });
    });

    const roleFilter = document.getElementById("roleFilter");
    if (roleFilter) {
        roleFilter.addEventListener("change", function() {
            window.location.href = buildUserUrl({ role: roleFilter.value, page: "1" }).toString();
        });
    }
    const userSort = document.getElementById("userSort");
    if (userSort) {
        userSort.addEventListener("change", function() {
            window.location.href = buildUserUrl({ sort: userSort.value, page: "1" }).toString();
        });
    }
    if (searchInput) {
        searchInput.addEventListener("input", function() {
            window.clearTimeout(searchTimer);
            searchTimer = window.setTimeout(function() {
                const nextValue = searchInput.value;
                if (nextValue === lastSearchedValue) {
                    return;
                }
                refreshUserResults(nextValue);
            }, 350);
        });
        searchInput.addEventListener("keydown", function(event) {
            if (event.key === "Enter") {
                event.preventDefault();
                window.clearTimeout(searchTimer);
                refreshUserResults(searchInput.value);
            }
        });
    }

    document.addEventListener("click", function(event) {
        if (event.target.closest("[data-row-menu]")) {
            return;
        }
        document.querySelectorAll("[data-row-menu-panel]").forEach(function(panel) {
            panel.hidden = true;
        });
        document.querySelectorAll("[data-row-menu-toggle]").forEach(function(toggle) {
            toggle.setAttribute("aria-expanded", "false");
        });
    });

    const userForm = document.getElementById("userForm");
    const factoryChoice = document.getElementById("userPlatformFactory");
    const backChoice = document.getElementById("userPlatformBack");
    const userSubmitBtn = document.getElementById("userSubmitBtn");
    const platformInput = document.getElementById("platform");
    const factorySelect = document.getElementById("factoryId");
    const stationField = document.getElementById("stationField");
    const stationList = document.getElementById("stationList");
    const stationEmpty = document.getElementById("stationEmpty");
    const stationSource = document.getElementById("stationSource");
    const restoredStation = "${station}";
    const backOfficeAction = userForm ? userForm.getAttribute("action") : "";
    const operatorAction = "${ctx}/user/operator";

    function stationsForFactory(factoryId) {
        if (!stationSource || !factoryId) {
            return [];
        }
        return Array.from(stationSource.querySelectorAll("[data-station-id]")).filter(function(item) {
            return item.getAttribute("data-factory-id") === factoryId;
        });
    }

    function renderStations(keepSelection) {
        if (!stationField || !stationList || !factorySelect) {
            return;
        }
        const factoryId = factorySelect.value;
        stationList.replaceChildren();
        if (!factoryId) {
            stationField.hidden = true;
            if (stationEmpty) {
                stationEmpty.hidden = true;
            }
            return;
        }
        stationField.hidden = false;
        const stations = stationsForFactory(factoryId);
        if (stationEmpty) {
            stationEmpty.hidden = stations.length !== 0;
        }
        stations.forEach(function(item) {
            const stationId = item.getAttribute("data-station-id");
            const label = document.createElement("label");
            label.className = "user-check-item";
            const radio = document.createElement("input");
            radio.type = "radio";
            radio.name = "station";
            radio.value = stationId;
            if (keepSelection && restoredStation && restoredStation === stationId) {
                radio.checked = true;
            }
            label.appendChild(radio);
            label.appendChild(document.createTextNode(item.getAttribute("data-station-name") || ""));
            stationList.appendChild(label);
        });
    }

    if (factorySelect) {
        factorySelect.addEventListener("change", function() {
            renderStations(false);
        });
        renderStations(true);
    }

    if (userForm && factoryChoice && backChoice && userSubmitBtn) {
        const setUserAction = function() {
            const factory = factoryChoice.checked;
            userSubmitBtn.textContent = factory ? "Create operator" : "Send invite";
            if (platformInput) {
                platformInput.value = factory ? "factory" : "backoffice";
            }
            userForm.setAttribute("action", factory ? operatorAction : backOfficeAction);
        };
        factoryChoice.addEventListener("change", setUserAction);
        backChoice.addEventListener("change", setUserAction);
        setUserAction();
    }

    if (userForm) {
        userForm.addEventListener("submit", function() {
            const chosen = userForm.querySelector(".users-role input:checked");
            const roleSelect = document.getElementById("role");
            if (chosen && roleSelect) {
                roleSelect.value = chosen.value;
            }
        });
    }

    const accountActive = document.getElementById("accountActive");
    const statusInput = document.getElementById("status");
    if (accountActive && statusInput) {
        accountActive.addEventListener("click", function() {
            const on = !accountActive.classList.contains("on");
            accountActive.classList.toggle("on", on);
            accountActive.setAttribute("aria-pressed", on ? "true" : "false");
            statusInput.value = on ? "1" : "2";
        });
    }

</script>

</body>
</html>
