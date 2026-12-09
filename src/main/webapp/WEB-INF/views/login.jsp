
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
                For DTII operations staff. Use your organisation account.
            </p>
        </div>

        <c:if test="${param.error == 'sso_rejected'}">
            <div class="login-error" role="alert">
                Your Microsoft account is not authorized to access this application.
                Please contact your administrator.
            </div>
        </c:if>

        <c:if test="${param.error != null && param.error != 'sso_rejected'}">
            <div class="login-error" role="alert">
                Microsoft sign-in failed. Please try again.
            </div>
        </c:if>

        <button class="sso-button"
                type="button"
                onclick="window.location.href='${pageContext.request.contextPath}/oauth2/authorization/sso'">
            <svg viewBox="0 0 24 24" aria-hidden="true">
                <path fill="currentColor"
                      d="M22.5 19.5H21V9c0-.398-.158-.78-.439-1.061A1.5 1.5 0 0 0 19.5 7.5H13.5V3a1.5 1.5 0 0 0-.213-.771 1.5 1.5 0 0 0-.579-.552 1.5 1.5 0 0 0-.78-.176 1.5 1.5 0 0 0-.76.25L3.668 6.75a1.5 1.5 0 0 0-.491.541 1.5 1.5 0 0 0-.177.71V19.5H1.5a.75.75 0 0 0 0 1.5h21a.75.75 0 0 0 0-1.5ZM19.5 9v10.5H13.5V9H19.5ZM4.5 8.001 12 3v16.5H4.5V8.001ZM10.5 10.5V12a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Zm-3 0V12a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Zm0 5.25v1.5a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Zm3 0v1.5a.75.75 0 0 1-1.5 0v-1.5a.75.75 0 0 1 1.5 0Z"/>
            </svg>
            Continue with SSO
        </button>

        <div class="divider">
            <span></span>
            <p>or use email</p>
            <span></span>
        </div>

        <form class="login-form"
              id="loginForm"
              action="${pageContext.request.contextPath}/login"
              method="post"
              novalidate>

            <div class="login-fields">
                <div class="form-group">
                    <label class="field-label" for="emailId">Work email</label>
                    <label class="login-field" for="emailId">
                        <input type="email"
                               id="emailId"
                               name="emailId"
                               placeholder="name@company.com"
                               autocomplete="email"
                               value="<c:out value='${enteredEmail}'/>"
                               aria-describedby="emailError"
                               required>
                    </label>
                    <span class="field-error" id="emailError">
                        <c:out value="${emailError}"/>
                    </span>
                </div>

                <div class="form-group">
                    <label class="field-label" for="password">Password</label>
                    <label class="login-field" for="password">
                        <input type="password"
                               id="password"
                               name="password"
                               placeholder="Enter password"
                               autocomplete="current-password"
                               aria-describedby="passwordError"
                               required>
                        <button class="password-toggle"
                                type="button"
                                id="passwordToggle"
                                aria-label="Show password"
                                onclick="togglePassword()">
                            <svg id="eyeOpen" viewBox="0 0 24 24" aria-hidden="true">
                                <path d="M2 12.5C3.7 8.1 8 5 12 5s8.3 3.1 10 7.5C20.3 16.9 16 20 12 20S3.7 16.9 2 12.5z"/>
                                <circle cx="12" cy="12.5" r="2.5"/>
                            </svg>
                            <svg id="eyeShut" viewBox="0 0 24 24" aria-hidden="true" hidden>
                                <path d="M3 3l18 18"/>
                                <path d="M10.6 10.6A2 2 0 0 0 12 14a2 2 0 0 0 1.4-.6"/>
                                <path d="M9.9 5.2A10.8 10.8 0 0 1 12 5c5 0 9.3 3.1 11 7.5a11.6 11.6 0 0 1-4.1 5.2"/>
                                <path d="M6.1 6.1C3.8 7.6 2.1 9.8 1 12.5 2.7 16.9 7 20 12 20c1.2 0 2.3-.2 3.4-.5"/>
                            </svg>
                        </button>
                    </label>
                    <span class="field-error" id="passwordError">
                        <c:out value="${passwordError}"/>
                    </span>
                </div>
            </div>

            <p class="field-error" id="loginError">
                <c:out value="${loginError}"/>
            </p>

            <div class="form-options">
                <label class="remember-me">
                    <input type="checkbox" name="rememberMe">
                    <span>Keep me signed in</span>
                </label>

                <a href="#" onclick="return false;">Forgot password?</a>
            </div>

            <input type="hidden"
                   name="${_csrf.parameterName}"
                   value="${_csrf.token}">

            <button class="signin-button" type="submit">
                Sign in with email
            </button>

        </form>
    </section>
</main>

<script>

    const loginForm = document.getElementById("loginForm");

    const emailInput = document.getElementById("emailId");
    const passwordInput = document.getElementById("password");

    const emailError = document.getElementById("emailError");
    const passwordError = document.getElementById("passwordError");
    const loginError = document.getElementById("loginError");

    // Show or remove invalid field styling
    function setFieldError(input, errorElement, message) {

        errorElement.textContent = message;

        const field = input.closest(".login-field");

        if (message !== "") {
            input.classList.add("input-invalid");
            if (field) {
                field.classList.add("is-invalid");
            }
            input.setAttribute("aria-invalid", "true");
        } else {
            input.classList.remove("input-invalid");
            if (field) {
                field.classList.remove("is-invalid");
            }
            input.setAttribute("aria-invalid", "false");
        }
    }

    // Email validation
    function validateEmail() {

        const email = emailInput.value.trim();

        if (email === "") {
            setFieldError(
                emailInput,
                emailError,
                "Please enter your email address."
            );
            return false;
        }

        const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (!emailPattern.test(email)) {
            setFieldError(
                emailInput,
                emailError,
                "Please enter a valid email address."
            );
            return false;
        }

        setFieldError(emailInput, emailError, "");
        return true;
    }

    // Password validation
    function validatePassword() {

        const password = passwordInput.value;

        if (password.trim() === "") {
            setFieldError(
                passwordInput,
                passwordError,
                "Please enter your password."
            );
            return false;
        }

        setFieldError(passwordInput, passwordError, "");
        return true;
    }

    // Validate while typing
    emailInput.addEventListener("input", function() {
        validateEmail();
        loginError.textContent = "";
    });

    passwordInput.addEventListener("input", function() {
        validatePassword();
        loginError.textContent = "";
    });

    // Validate before submitting
    loginForm.addEventListener("submit", function(event) {

        const isEmailValid = validateEmail();
        const isPasswordValid = validatePassword();

        if (!isEmailValid || !isPasswordValid) {
            event.preventDefault();
        }
    });

    // Display red borders for backend validation errors
    if (emailError.textContent.trim() !== "") {
        emailInput.classList.add("input-invalid");
        emailInput.closest(".login-field").classList.add("is-invalid");
        emailInput.setAttribute("aria-invalid", "true");
    }

    if (passwordError.textContent.trim() !== "") {
        passwordInput.classList.add("input-invalid");
        passwordInput.closest(".login-field").classList.add("is-invalid");
        passwordInput.setAttribute("aria-invalid", "true");
    }

    function togglePassword() {

        const toggleButton = document.getElementById("passwordToggle");
        const eyeOpen = document.getElementById("eyeOpen");
        const eyeShut = document.getElementById("eyeShut");
        const showing = passwordInput.type === "password";

        passwordInput.type = showing ? "text" : "password";
        eyeOpen.hidden = showing;
        eyeShut.hidden = !showing;
        toggleButton.setAttribute("aria-label", showing ? "Hide password" : "Show password");
    }

</script>

</body>
</html>
