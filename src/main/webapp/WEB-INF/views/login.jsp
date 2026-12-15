<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html>
<head>
    <title>Ascert.en | Sign In</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=16">

    <link rel="icon" type="image/svg+xml"
          href="${pageContext.request.contextPath}/assets/Icon_logo.svg">
</head>

<body>

<main class="login-page">

    <section class="login-card">

        <div class="brand">
            <span class="brand-name">Ascert.en</span>
        </div>

        <div class="login-heading">
            <h1>Sign in to Back Office</h1>
            <p class="login-description">
                For DTII operations staff. Sign in with your organisation Microsoft account.
            </p>
        </div>

        <c:choose>
            <c:when test="${param.error == 'sso_identity_missing'}">
                <div class="login-error" role="alert">
                    Microsoft did not provide an email for this account. Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'not_registered'}">
                <div class="login-error" role="alert">
                    Your Microsoft account is not registered for this Back Office. Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'account_pending'}">
                <div class="login-error" role="alert">
                    Your account is pending activation. Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'account_inactive'}">
                <div class="login-error" role="alert">
                    Your account is inactive. Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'role_inactive'}">
                <div class="login-error" role="alert">
                    Your assigned role is inactive. Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'role_unsupported'}">
                <div class="login-error" role="alert">
                    Your role is not supported for Back Office access. Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'sso_rejected'}">
                <div class="login-error" role="alert">
                    Your Microsoft account is not authorized to access this application.
                    Please contact your administrator.
                </div>
            </c:when>
            <c:when test="${param.error == 'sso_session_ended'}">
                <div class="login-error" role="alert">
                    Your Microsoft session ended. Please sign in again.
                </div>
            </c:when>
            <c:when test="${param.error == 'session_expired'}">
                <div class="login-error" role="alert">
                    Your session expired. Please sign in again with SSO.
                </div>
            </c:when>
            <c:when test="${param.error == 'sign_in_failed'}">
                <div class="login-error" role="alert">
                    Sign-in could not be completed. Please try again.
                </div>
            </c:when>
            <c:when test="${param.error == 'password_disabled'}">
                <div class="login-error" role="alert">
                    Email and password sign-in is disabled. Please continue with SSO.
                </div>
            </c:when>
            <c:when test="${param.error == 'microsoft_failed'}">
                <div class="login-error" role="alert">
                    Microsoft sign-in failed or was cancelled. Please try again.
                </div>
            </c:when>
            <c:when test="${param.error != null}">
                <div class="login-error" role="alert">
                    Microsoft sign-in failed. Please try again.
                </div>
            </c:when>
        </c:choose>

        <button class="sso-button"
                type="button"
                onclick="window.location.href='${pageContext.request.contextPath}/oauth2/authorization/sso'">
            <svg viewBox="0 0 24 24" aria-hidden="true">
                <path fill="currentColor"
                      d="M22.5 19.5H21V9c0-.398-.158-.78-.439-1.061A1.5 1.5 0 0 0 19.5 7.5H13.5V3a1.5 1.5 0 0 0-.213-.771 1.5 1.5 0 0 0-.579-.552 1.5 1.5 0 0 0-.78-.176 1.5 1.5 0 0 0-.76.25L3.668 6.75a1.5 1.5 0 0 0-.491.541 1.5 1.5 0 0 0-.177.71V19.5H1.5a.75.75 0 0 0 0 1.5h21a.75.75 0 0 0 0-1.5ZM19.5 9v10.5H13.5V9H19.5ZM4.5 8.001 12 3v16.5H4.5V8.001ZM10.5 10.5V12a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Zm-3 0V12a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Zm0 5.25v1.5a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Zm3 0v1.5a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Z"/>
            </svg>
            Continue with SSO
        </button>

    </section>
</main>

</body>
</html>
