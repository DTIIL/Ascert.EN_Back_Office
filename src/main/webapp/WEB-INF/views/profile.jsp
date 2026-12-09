<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>My profile | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=17">
</head>
<body>
<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">
        <section class="settings-page profile-page">
            <header class="page-head">
                <div>
                    <h1>My profile</h1>
                    <p>Your details and access in the Back Office.</p>
                    <c:if test="${not empty profileSaved}">
                        <p class="settings-success" role="status"><c:out value="${profileSaved}"/></p>
                    </c:if>
                </div>
            </header>

            <article class="settings-card profile-identity">
                <div class="profile-identity-main">
                    <span class="profile-avatar" aria-hidden="true"><c:out value="${profileInitials}"/></span>
                    <div>
                        <strong class="profile-identity-name"><c:out value="${empty profileName ? '—' : profileName}"/></strong>
                        <p class="profile-identity-meta">
                            <c:choose>
                                <c:when test="${not empty profileEmail}">
                                    <c:out value="${profileEmail}"/>
                                </c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                            <c:if test="${not empty profileOrganisation}">
                                <span aria-hidden="true">·</span>
                                <c:out value="${profileOrganisation}"/>
                            </c:if>
                        </p>
                        <c:if test="${not empty profileRole}">
                            <span class="profile-role-pill"><c:out value="${profileRole}"/></span>
                        </c:if>
                    </div>
                </div>
                <a class="btn-edit" href="${pageContext.request.contextPath}/profile?edit=true">
                    <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M4 20h4l10.5-10.5a1.5 1.5 0 0 0 0-2.1L16.6 5.5a1.5 1.5 0 0 0-2.1 0L4 16v4z"/>
                        <path d="M13.5 6.5l4 4"/>
                    </svg>
                    Edit profile
                </a>
            </article>

            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Personal details</h2>
                </header>
                <dl class="detail-table">
                    <div class="detail-row">
                        <dt>Full name</dt>
                        <dd><c:out value="${empty profileName ? '—' : profileName}"/></dd>
                    </div>
                    <div class="detail-row">
                        <dt>Work email</dt>
                        <dd>
                            <c:choose>
                                <c:when test="${not empty profileEmail}">
                                    <a href="mailto:${fn:escapeXml(profileEmail)}"><c:out value="${profileEmail}"/></a>
                                </c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </dd>
                    </div>
                    <div class="detail-row">
                        <dt>Mobile</dt>
                        <dd><c:out value="${empty profileMobile ? '—' : profileMobile}"/></dd>
                    </div>
                </dl>
            </article>

            <article class="settings-card policy-card">
                <header class="policy-card-head">
                    <h2>Access</h2>
                </header>
                <dl class="detail-table">
                    <div class="detail-row">
                        <dt>Role</dt>
                        <dd><c:out value="${empty profileRole ? '—' : profileRole}"/></dd>
                    </div>
                    <div class="detail-row">
                        <dt>Organisation</dt>
                        <dd><c:out value="${empty profileOrganisation ? '—' : profileOrganisation}"/></dd>
                    </div>
                    <div class="detail-row">
                        <dt>Account status</dt>
                        <dd>
                            <c:choose>
                                <c:when test="${not empty profileStatus}">
                                    <span class="status-live tone-${profileStatusTone}"><c:out value="${profileStatus}"/></span>
                                </c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </dd>
                    </div>
                    <div class="detail-row">
                        <dt>Last login</dt>
                        <dd><c:out value="${empty profileLastLogin ? '—' : profileLastLogin}"/></dd>
                    </div>
                    <div class="detail-row">
                        <dt>Member since</dt>
                        <dd><c:out value="${empty profileMemberSince ? '—' : profileMemberSince}"/></dd>
                    </div>
                </dl>
            </article>
        </section>

        <c:if test="${profileFormOpen}">
            <a class="user-drawer-backdrop" href="${pageContext.request.contextPath}/profile" aria-label="Close profile editor"></a>
            <aside class="user-drawer" role="dialog" aria-modal="true" aria-labelledby="profile-drawer-title">
                <div class="user-drawer-head">
                    <div>
                        <h2 id="profile-drawer-title">Edit profile</h2>
                        <p>Update your name and mobile number. Work email stays the same because it is used to sign in.</p>
                    </div>
                    <a class="user-drawer-close" href="${pageContext.request.contextPath}/profile" aria-label="Close">&times;</a>
                </div>
                <form method="post" action="${pageContext.request.contextPath}/profile" autocomplete="off">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <div class="user-drawer-body">
                        <div class="user-field">
                            <label for="profileNameInput">Full name</label>
                            <input id="profileNameInput" name="name" type="text" maxlength="100" autocomplete="off"
                                   value="<c:out value='${enteredName != null ? enteredName : profileName}'/>"
                                   class="${empty fieldErrors.name ? '' : 'is-invalid'}"
                                   aria-describedby="profile-name-error">
                            <span class="field-error" id="profile-name-error" aria-live="polite"><c:out value="${fieldErrors.name}"/></span>
                        </div>
                        <div class="user-field">
                            <label for="profileEmailInput">Work email</label>
                            <input id="profileEmailInput" type="email" value="<c:out value='${profileEmail}'/>" readonly>
                        </div>
                        <div class="user-field">
                            <label for="profileMobileInput">Mobile number</label>
                            <input id="profileMobileInput" name="mobileNumber" type="tel" inputmode="numeric" maxlength="10" autocomplete="off"
                                   placeholder="10-digit mobile number"
                                   value="<c:out value='${enteredMobile != null ? enteredMobile : profileMobileDigits}'/>"
                                   class="${empty fieldErrors.mobile ? '' : 'is-invalid'}"
                                   aria-describedby="profile-mobile-error">
                            <span class="field-error" id="profile-mobile-error" aria-live="polite"><c:out value="${fieldErrors.mobile}"/></span>
                        </div>
                    </div>
                    <div class="user-drawer-foot">
                        <a class="bo-btn" href="${pageContext.request.contextPath}/profile">Cancel</a>
                        <button type="submit" class="bo-btn bo-btn-primary">Save changes</button>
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
</script>
</body>
</html>
