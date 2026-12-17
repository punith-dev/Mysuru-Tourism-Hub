package com.tourism;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Handles session-based administrator login and logout.
 */
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("logout".equalsIgnoreCase(action)) {
            performLogout(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("adminUser") != null) {
            response.sendRedirect("admin.jsp");
            return;
        }
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if ("logout".equalsIgnoreCase(action)) {
            performLogout(request, response);
            return;
        }

        String username = request.getParameter("username") != null
                ? request.getParameter("username").trim() : "";
        String password = request.getParameter("password") != null
                ? request.getParameter("password") : "";

        request.setAttribute("username", username);

        if (username.isEmpty() || password.isEmpty()) {
            request.setAttribute("errorMessage", "Please enter both username and password.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        try {
            String expectedUser = DBConnection.getAdminUsername();
            String expectedPass = DBConnection.getAdminPassword();

            if (expectedUser.equals(username) && expectedPass.equals(password)) {
                HttpSession existing = request.getSession(false);
                if (existing != null) {
                    existing.invalidate();
                }
                HttpSession newSession = request.getSession(true);
                newSession.setAttribute("adminUser", username);
                newSession.setMaxInactiveInterval(30 * 60);

                response.sendRedirect("admin.jsp");
            } else {
                request.setAttribute("errorMessage", "Invalid admin username or password.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            request.setAttribute("errorMessage", DBConnection.getFriendlyErrorMessage(e));
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    private void performLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect("login.jsp?message=You+have+been+logged+out+successfully.");
    }
}
