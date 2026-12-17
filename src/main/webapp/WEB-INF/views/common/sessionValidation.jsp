<%@ page session="false" %>
<%
    jakarta.servlet.http.HttpSession currentSession =
            request.getSession(false);

    if (currentSession == null ||
        currentSession.getAttribute("loggedInUserId") == null) {

        if (currentSession != null) {
            currentSession.invalidate();
        }

        response.sendRedirect(request.getContextPath() + "/login?error=session_expired");
        return;
    }

    Object authMethod = currentSession.getAttribute("authMethod");
    if (!"MICROSOFT_SSO".equals(authMethod)) {
        currentSession.invalidate();
        response.sendRedirect(request.getContextPath() + "/login?error=sso_required");
        return;
    }
%>
