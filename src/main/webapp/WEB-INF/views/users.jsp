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
    <link rel="stylesheet" href="${ctx}/assets/css/globals.css">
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
                                data-filter="${statusLabel}">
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
                        <p>
                            <c:choose>
                                <c:when test="${editMode}">Update the selected user details.</c:when>
                                <c:otherwise>Enter the details to add a new user.</c:otherwise>
                            </c:choose>
                        </p>
                    </div>
                    <a class="user-drawer-close" href="${ctx}/user" aria-label="Close">&times;</a>
                </div>

                <form id="addUserForm"
                      method="post"
                      action="${ctx}${editMode ? '/user/update' : '/user/add'}">

                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                    <c:if test="${editMode}">
                        <input type="hidden" name="id" value="${editingUser.id}">
                    </c:if>

                    <div class="user-field">
                        <label for="fullName">Full name</label>
                        <input id="fullName"
                               name="name"
                               type="text"
                               placeholder="Enter full name"
                               maxlength="100"
                               value="<c:out value='${editingUser.name}'/>"
                               required>
                    </div>

                    <div class="user-field">
                        <label for="username">Username</label>
                        <input id="username"
                               name="username"
                               type="text"
                               placeholder="Enter username"
                               maxlength="25"
                               pattern="[A-Za-z0-9._-]{1,25}"
                               title="Letters, numbers, dots, underscores, and hyphens, up to 25 characters"
                               value="<c:out value='${editingUser.username}'/>"
                               required>
                    </div>

                    <div class="user-field">
                        <label for="emailId">Work email</label>
                        <input id="emailId"
                               name="emailId"
                               type="email"
                               placeholder="name@company.com"
                               maxlength="150"
                               value="<c:out value='${editingUser.emailId}'/>"
                               required>
                    </div>

                    <div class="user-field">
                        <label for="mobileNumber">Mobile number</label>
                        <input id="mobileNumber"
                               name="mobileNumber"
                               type="tel"
                               placeholder="Enter mobile number"
                               pattern="[0-9]{10}"
                               minlength="10"
                               maxlength="10"
                               value="${editingUser.mobileNumber}"
                               required>
                    </div>

                    <div class="user-field">
                        <label for="userRole">Role</label>
                        <select id="userRole" name="userRole" required>
                            <option value="">Select role</option>
                            <c:forEach var="role" items="${roles}">
                                <option value="${role.id}"
                                    <c:if test="${role.active != 1}">data-inactive-role="true"</c:if>
                                    <c:if test="${editMode && editingUser.userRole == role.id}">selected</c:if>>
                                    <c:out value="${role.userRole}"/><c:if test="${role.active != 1}"> (inactive)</c:if>
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="user-field">
                        <label for="status">Status</label>
                        <select id="status" name="status" required>
                            <option value="1" <c:if test="${not editMode || editingUser.status == 1}">selected</c:if>>Active</option>
                            <option value="2" <c:if test="${editMode && editingUser.status == 2}">selected</c:if>>Inactive</option>
                            <option value="3" <c:if test="${editMode && editingUser.status == 3}">selected</c:if>>Pending</option>
                        </select>
                    </div>

                    <div class="user-drawer-foot">
                        <a class="bo-btn" href="${ctx}/user">Cancel</a>
                        <button type="submit" class="bo-btn bo-btn-primary">
                            <c:out value="${editMode ? 'Save changes' : 'Create user'}"/>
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

    renderUsers();
</script>

</body>
</html>
