package com.tourism;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

/**
 * Handles administrative actions such as approving or rejecting bookings.
 * Requires an active admin session set by LoginServlet.
 */
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminUser") == null) {
            response.sendRedirect("login.jsp?error=Please+login+to+access+the+admin+dashboard.");
            return;
        }
        response.sendRedirect("admin.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminUser") == null) {
            response.sendRedirect("login.jsp?error=Session+expired.+Please+login+again.");
            return;
        }

        String bookingIdParam = request.getParameter("booking_id");
        String newStatus = request.getParameter("status");

        int bookingId;
        try {
            bookingId = Integer.parseInt(bookingIdParam != null ? bookingIdParam.trim() : "");
            if (bookingId <= 0) {
                throw new NumberFormatException("Invalid booking ID");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("adminError", "Invalid booking ID received.");
            response.sendRedirect("admin.jsp");
            return;
        }

        if (!"Approved".equals(newStatus) && !"Rejected".equals(newStatus)) {
            session.setAttribute("adminError", "Status can only be updated to Approved or Rejected.");
            response.sendRedirect("admin.jsp");
            return;
        }

        String updateSql = "UPDATE bookings SET status = ? WHERE booking_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(updateSql)) {

            ps.setString(1, newStatus);
            ps.setInt(2, bookingId);

            int updated = ps.executeUpdate();
            if (updated > 0) {
                session.setAttribute("adminMessage",
                        "Booking #" + bookingId + " has been marked as " + newStatus + ".");
            } else {
                session.setAttribute("adminError",
                        "Booking #" + bookingId + " was not found.");
            }
        } catch (SQLException e) {
            session.setAttribute("adminError", DBConnection.getFriendlyErrorMessage(e));
        }

        response.sendRedirect("admin.jsp");
    }
}
