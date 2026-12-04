<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="countAll" value="0" />
<c:set var="countActive" value="0" />
<c:set var="countInactive" value="0" />
<c:set var="countPending" value="0" />
<c:forEach var="row" items="${users}">
    <c:set var="countAll" value="${countAll + 1}" />
    <c:if test="${row.status == 1}"><c:set var="countActive" value="${countActive + 1}" /></c:if>
    <c:if test="${row.status == 2}"><c:set var="countInactive" value="${countInactive + 1}" /></c:if>
    <c:if test="${row.status == 3}"><c:set var="countPending" value="${countPending + 1}" /></c:if>
</c:forEach>

<!DOCTYPE html>
<html>
<head>
    <title>Users | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/assets/css/globals.css?v=9">
</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

        <c:if test="${not empty success}">
            <div class="users-message success">
                <c:out value="${success}"/>
            </div>
        </c:if>

        <c:if test="${not empty generatedPassword}">
            <div class="users-message success">
                <strong>Generated Password:</strong>
                <c:out value="${generatedPassword}"/>
            </div>
        </c:if>

        <c:if test="${not empty error}">
            <div class="users-message error">
                <c:out value="${error}"/>
            </div>
        </c:if>

        <section>
            <header class="page-head">
                <div>
                    <h1>Users</h1>
                    <p class="page-subtitle">Add and edit people from the side panel.</p>
                </div>
                <a class="bo-btn bo-btn-primary" href="${ctx}/user?showForm=true">Add user</a>
            </header>

            <div class="bo-chips" data-chip-filter="#user-grid">
                <button class="bo-chip is-on" type="button" data-value="">All ${countAll}</button>
                <button class="bo-chip" type="button" data-value="Active">Active ${countActive}</button>
                <button class="bo-chip" type="button" data-value="Inactive">Inactive ${countInactive}</button>
                <button class="bo-chip" type="button" data-value="Pending">Pending ${countPending}</button>
            </div>

            <div class="data-grid" id="user-grid">
                <div class="toolbar">
                    <input class="custom-input"
                           type="search"
                           id="userSearch"
                           placeholder="Search name, username, email, or role"
                           aria-label="Search users">
                </div>

                <table class="data-table" id="usersTable">
                    <thead>
                        <tr>
                            <th>User</th>
                            <th>Role</th>
                            <th>Mobile</th>
                            <th>Status</th>
                            <th data-nosort></th>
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
                                    <c:set var="statusLabel" value="Inactive"/>
                                    <c:set var="statusTone" value="neutral"/>
                                </c:when>
                                <c:when test="${user.status == 3}">
                                    <c:set var="statusLabel" value="Pending"/>
                                    <c:set var="statusTone" value="warning"/>
                                </c:when>
                            </c:choose>
                            <tr class="data-row"
                                data-href="${ctx}/user?editId=${user.id}"
                                data-filter="${statusLabel}"
                                data-user-id="${user.id}"
                                data-username="<c:out value='${user.username}'/>">
                                <td>
                                    <div class="cell-title"><c:out value="${user.name}" default="—"/></div>
                                    <div class="cell-sub">
                                        <c:out value="${user.username}" default="—"/>
                                        ·
                                        <c:out value="${user.emailId}" default="—"/>
                                    </div>
                                </td>
                                <td>
                                    <c:out value="${assignedRole.userRole}" default="—"/>
                                    <c:if test="${not empty assignedRole && assignedRole.active != 1}"> (inactive)</c:if>
                                </td>
                                <td><c:out value="${user.mobileNumber}" default="—"/></td>
                                <td>
                                    <span class="status-pill tone-${statusTone}"><c:out value="${statusLabel}"/></span>
                                </td>
                                <td data-search-ignore>
                                    <div class="row-menu" data-row-menu>
                                        <button class="row-menu-toggle"
                                                type="button"
                                                data-row-menu-toggle
                                                aria-label="Actions for <c:out value='${user.name}'/>"
                                                aria-expanded="false"
                                                aria-haspopup="menu">&#8942;</button>
                                        <div class="row-menu-panel" data-row-menu-panel role="menu" hidden>
                                            <a role="menuitem" href="${ctx}/user?editId=${user.id}">Edit</a>
                                            <form method="post" action="${ctx}/user/update">
                                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                <input type="hidden" name="id" value="${user.id}">
                                                <input type="hidden" name="name" value="<c:out value='${user.name}'/>">
                                                <input type="hidden" name="username" value="<c:out value='${user.username}'/>">
                                                <input type="hidden" name="emailId" value="<c:out value='${user.emailId}'/>">
                                                <input type="hidden" name="mobileNumber" value="<c:out value='${user.mobileNumber}'/>">
                                                <input type="hidden" name="userRole" value="${user.userRole}">
                                                <c:choose>
                                                    <c:when test="${user.status == 2}">
                                                        <input type="hidden" name="status" value="1">
                                                        <button class="is-danger" type="submit" role="menuitem">Activate</button>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <input type="hidden" name="status" value="2">
                                                        <button class="is-danger" type="submit" role="menuitem">Suspend</button>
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
                                <td colspan="5" class="users-empty">No users found.</td>
                            </tr>
                        </c:if>
                        <tr class="grid-empty" hidden>
                            <td colspan="5">No users match the current search or filters.</td>
                        </tr>
                    </tbody>
                </table>

                <div class="grid-pager users-pagination">
                    <div class="pagination-left">
                        <label for="pageSize">Rows</label>
                        <select id="pageSize" class="grid-page-size">
                            <option value="10" selected>10</option>
                            <option value="25">25</option>
                            <option value="50">50</option>
                        </select>
                        <span class="grid-pager-info" id="recordInfo">0 to 0 of 0</span>
                    </div>
                    <div class="pagination-right">
                        <button type="button" id="firstPage" aria-label="First page">|‹</button>
                        <button type="button" id="previousPage" aria-label="Previous page">‹</button>
                        <span>Page</span>
                        <input type="number" id="currentPage" min="1" value="1">
                        <span id="totalPages">of 1</span>
                        <button type="button" id="nextPage" aria-label="Next page">›</button>
                        <button type="button" id="lastPage" aria-label="Last page">›|</button>
                    </div>
                </div>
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
                                <c:when test="${editMode}">Work email cannot be changed. Account active suspends or restores access.</c:when>
                                <c:otherwise>Choose the platform first. The fields below follow that choice.</c:otherwise>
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
                            <label for="username">Username</label>
                            <input id="username" name="username" type="text" placeholder="Enter username" maxlength="25" autocomplete="one-time-code" autocapitalize="off" spellcheck="false" value="<c:out value='${enteredUsername != null ? enteredUsername : editingUser.username}'/>" class="${empty fieldErrors.username ? '' : 'is-invalid'}" aria-describedby="username-error">
                            <span class="field-error" id="username-error" aria-live="polite"><c:out value="${fieldErrors.username}"/></span>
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
                            <label for="role">Role</label>
                            <select id="role" name="userRole" class="${empty fieldErrors.role ? '' : 'is-invalid'}" aria-describedby="role-error">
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
                                        <span>Off suspends the account.</span>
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
                                    <option value="FACT-001" ${factoryId == 'FACT-001' ? 'selected' : ''}>Factory 1</option>
                                    <option value="FACT-002" ${factoryId == 'FACT-002' ? 'selected' : ''}>Factory 2</option>
                                </select>
                                <span class="field-error" id="factoryId-error" aria-live="polite"><c:out value="${fieldErrors.factoryId}"/></span>
                            </div>
                            <div class="user-field">
                                <label for="operatorStatus">Status</label>
                                <select id="operatorStatus" name="operatorStatus" class="${empty fieldErrors.operatorStatus ? '' : 'is-invalid'}" aria-describedby="operatorStatus-error">
                                    <option value="Active" ${empty operatorStatus || operatorStatus == 'Active' ? 'selected' : ''}>Active</option>
                                    <option value="Suspended" ${operatorStatus == 'Suspended' ? 'selected' : ''}>Suspended</option>
                                </select>
                                <span class="field-error" id="operatorStatus-error" aria-live="polite"><c:out value="${fieldErrors.operatorStatus}"/></span>
                            </div>
                            <div class="user-field">
                                <span class="user-field-label" id="stations-label">Stations</span>
                                <div class="user-checklist" role="group" aria-labelledby="stations-label">
                                    <label class="user-check-item">
                                        <input type="checkbox" name="stations" value="Station 1">
                                        Station 1
                                    </label>
                                    <label class="user-check-item">
                                        <input type="checkbox" name="stations" value="Station 2" checked="checked">
                                        Station 2
                                    </label>
                                    <label class="user-check-item">
                                        <input type="checkbox" name="stations" value="Station 3">
                                        Station 3
                                    </label>
                                </div>
                                <span class="user-field-hint">Only stations enrolled for the selected factory. The station certificate stays in the station.</span>
                                <span class="field-error" id="stations-error" aria-live="polite"><c:out value="${fieldErrors.stations}"/></span>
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

    const tableBody = document.getElementById("usersTableBody");
    const searchInput = document.getElementById("userSearch");
    const pageSizeSelect = document.getElementById("pageSize");
    const currentPageInput = document.getElementById("currentPage");
    const recordInfo = document.getElementById("recordInfo");
    const totalPagesText = document.getElementById("totalPages");
    const firstPageButton = document.getElementById("firstPage");
    const previousPageButton = document.getElementById("previousPage");
    const nextPageButton = document.getElementById("nextPage");
    const lastPageButton = document.getElementById("lastPage");
    const emptyRow = tableBody.querySelector(".grid-empty");
    const allRows = Array.from(tableBody.querySelectorAll("tr.data-row"));
    const chips = document.querySelectorAll("[data-chip-filter] .bo-chip");

    let currentPage = 1;
    let statusFilter = "";

    function getFilteredRows() {
        const searchValue = searchInput.value.trim().toLowerCase();
        return allRows.filter(function(row) {
            const matchesStatus = statusFilter === "" || row.dataset.filter === statusFilter;
            const matchesSearch = row.textContent.toLowerCase().includes(searchValue);
            return matchesStatus && matchesSearch;
        });
    }

    function renderUsers() {
        const filteredRows = getFilteredRows();
        const pageSize = Number(pageSizeSelect.value);
        const totalRecords = filteredRows.length;
        const totalPages = Math.max(1, Math.ceil(totalRecords / pageSize) || 1);

        currentPage = Math.min(Math.max(currentPage, 1), totalPages);

        const startIndex = (currentPage - 1) * pageSize;
        const endIndex = Math.min(startIndex + pageSize, totalRecords);

        allRows.forEach(function(row) {
            row.hidden = true;
        });

        filteredRows.slice(startIndex, endIndex).forEach(function(row) {
            row.hidden = false;
        });

        if (emptyRow) {
            emptyRow.hidden = totalRecords !== 0 || allRows.length === 0;
        }

        recordInfo.textContent = totalRecords === 0
            ? "0 to 0 of 0"
            : (startIndex + 1) + " to " + endIndex + " of " + totalRecords;

        currentPageInput.value = currentPage;
        currentPageInput.max = totalPages;
        totalPagesText.textContent = "of " + totalPages;

        firstPageButton.disabled = currentPage === 1;
        previousPageButton.disabled = currentPage === 1;
        nextPageButton.disabled = currentPage === totalPages || totalRecords === 0;
        lastPageButton.disabled = currentPage === totalPages || totalRecords === 0;
    }

    searchInput.addEventListener("input", function() {
        currentPage = 1;
        renderUsers();
    });

    pageSizeSelect.addEventListener("change", function() {
        currentPage = 1;
        renderUsers();
    });

    firstPageButton.addEventListener("click", function() {
        currentPage = 1;
        renderUsers();
    });

    previousPageButton.addEventListener("click", function() {
        currentPage--;
        renderUsers();
    });

    nextPageButton.addEventListener("click", function() {
        currentPage++;
        renderUsers();
    });

    lastPageButton.addEventListener("click", function() {
        currentPage = Math.ceil(getFilteredRows().length / Number(pageSizeSelect.value)) || 1;
        renderUsers();
    });

    currentPageInput.addEventListener("change", function() {
        const requestedPage = Number(currentPageInput.value);
        if (Number.isInteger(requestedPage)) {
            currentPage = requestedPage;
        }
        renderUsers();
    });

    chips.forEach(function(chip) {
        chip.addEventListener("click", function() {
            chips.forEach(function(other) {
                other.classList.toggle("is-on", other === chip);
            });
            statusFilter = chip.dataset.value || "";
            currentPage = 1;
            renderUsers();
        });
    });

    document.querySelectorAll("tr[data-href]").forEach(function(row) {
        row.addEventListener("click", function(event) {
            if (event.target.closest("a, button, form, .row-menu")) {
                return;
            }
            window.location.href = row.dataset.href;
        });
    });

    document.querySelectorAll("[data-row-menu]").forEach(function(menu) {
        const toggle = menu.querySelector("[data-row-menu-toggle]");
        const panel = menu.querySelector("[data-row-menu-panel]");
        toggle.addEventListener("click", function(event) {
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
        });
    });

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
    if (userForm && factoryChoice && backChoice && userSubmitBtn) {
        const setUserAction = function() {
            const factory = factoryChoice.checked;
            userSubmitBtn.textContent = factory ? "Create operator" : "Send invite";
            if (platformInput) {
                platformInput.value = factory ? "factory" : "backoffice";
            }
        };
        factoryChoice.addEventListener("change", setUserAction);
        backChoice.addEventListener("change", setUserAction);
        setUserAction();
    }

    const usernameInput = document.getElementById("username");
    const usernameError = document.getElementById("username-error");

    function usernameTaken(value) {
        const editingId = userForm ? (userForm.dataset.editingId || "") : "";
        const normalized = value.trim().toLowerCase();
        return allRows.some(function(row) {
            const existing = (row.dataset.username || "").trim().toLowerCase();
            if (existing === "" || existing !== normalized) {
                return false;
            }
            return String(row.dataset.userId || "") !== String(editingId);
        });
    }

    function validateUsername() {
        if (!usernameInput) {
            return "";
        }
        const value = usernameInput.value.trim();
        if (value === "") {
            return "Please enter a username.";
        }
        if (!/^[A-Za-z0-9._-]{1,25}$/.test(value)) {
            return "Username can contain only letters, numbers, dots, underscores, and hyphens, up to 25 characters.";
        }
        if (usernameTaken(value)) {
            return "A user with this username already exists.";
        }
        return "";
    }

    function showUsernameError(message) {
        if (!usernameInput || !usernameError) {
            return;
        }
        usernameError.textContent = message;
        usernameInput.classList.toggle("is-invalid", message !== "");
    }

    if (usernameInput) {
        usernameInput.addEventListener("input", function() {
            if (usernameError && usernameError.textContent !== "") {
                showUsernameError(validateUsername());
            }
        });
    }

    if (userForm) {
        userForm.addEventListener("submit", function(event) {
            if (factoryChoice && factoryChoice.checked) {
                event.preventDefault();
                return;
            }
            const message = validateUsername();
            if (message !== "") {
                event.preventDefault();
                showUsernameError(message);
                usernameInput.focus();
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

    renderUsers();
</script>

</body>
</html>
