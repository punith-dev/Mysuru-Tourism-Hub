<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    if (session != null && session.getAttribute("adminUser") != null) {
        response.sendRedirect("admin.jsp");
        return;
    }

    String pageTitle = "Admin Login";
    String activePage = "login";

    String errorMessage = (String) request.getAttribute("errorMessage");
    if (errorMessage == null || errorMessage.isEmpty()) {
        errorMessage = request.getParameter("error");
    }
    String infoMessage = request.getParameter("message");
    String usernameValue = request.getAttribute("username") != null
            ? (String) request.getAttribute("username") : "";
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<section class="page-banner">
    <div class="container">
        <h1>Administrator Login</h1>
        <p>Sign in to manage customer booking requests for Mysuru Tourism Hub.</p>
    </div>
</section>

<section class="section">
    <div class="container">
        <div class="login-wrapper">
            <div class="form-card">
                <h2>Portal Admin Sign In</h2>
                <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 18px;">
                    Authorized administrators can approve or reject incoming bookings.
                </p>

                <% if (infoMessage != null && !infoMessage.trim().isEmpty()) { %>
                    <div class="alert alert-success">
                        <%= esc(infoMessage) %>
                    </div>
                <% } %>

                <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                    <div class="alert alert-error">
                        <%= esc(errorMessage) %>
                    </div>
                <% } %>

                <form method="post" action="login">
                    <div class="form-group" style="margin-bottom: 16px;">
                        <label for="username">Admin Username</label>
                        <input type="text" id="username" name="username"
                               value="<%= esc(usernameValue) %>"
                               placeholder="Enter admin username" required>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="password">Password</label>
                        <div class="password-row">
                            <input type="password" id="password" name="password"
                                   placeholder="Enter admin password" required>
                            <button type="button" id="togglePasswordBtn" class="toggle-pass-btn">Show</button>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-maroon" style="width: 100%;">
                        Login to Dashboard
                    </button>
                </form>

                <div class="alert alert-info" style="margin-top: 20px; margin-bottom: 0; font-size: 0.84rem;">
                    <strong>Configuration Note</strong>
                    Admin credentials are read from <code>ADMIN_USERNAME</code> and <code>ADMIN_PASSWORD</code>
                    environment variables (or <code>src/main/resources/db.properties</code> for local development).
                </div>
            </div>
        </div>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
