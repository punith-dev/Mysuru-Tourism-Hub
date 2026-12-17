package com.tourism;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.regex.Pattern;

/**
 * Handles customer booking form submissions, validates inputs,
 * verifies the chosen service exists in MySQL, and inserts the
 * booking with initial status 'Pending'.
 */
public class BookingServlet extends HttpServlet {

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("booking.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String customerName = trimParam(request.getParameter("customer_name"));
        String email = trimParam(request.getParameter("email"));
        String phone = trimParam(request.getParameter("phone"));
        String serviceType = trimParam(request.getParameter("service_type"));
        String serviceIdStr = trimParam(request.getParameter("service_id"));
        String visitDateStr = trimParam(request.getParameter("visit_date"));
        String personsStr = trimParam(request.getParameter("persons"));

        // Preserve user inputs in case validation fails and we forward back
        request.setAttribute("customer_name", customerName);
        request.setAttribute("email", email);
        request.setAttribute("phone", phone);
        request.setAttribute("service_type", serviceType);
        request.setAttribute("service_id", serviceIdStr);
        request.setAttribute("visit_date", visitDateStr);
        request.setAttribute("persons", personsStr);

        String validationError = validateInputs(
                customerName, email, phone, serviceType, serviceIdStr, visitDateStr, personsStr
        );
        if (validationError != null) {
            request.setAttribute("errorMessage", validationError);
            request.getRequestDispatcher("/booking.jsp").forward(request, response);
            return;
        }

        int serviceId = Integer.parseInt(serviceIdStr);
        int persons = Integer.parseInt(personsStr);
        Date visitDate = Date.valueOf(visitDateStr);

        try (Connection conn = DBConnection.getConnection()) {
            if (!serviceExists(conn, serviceType, serviceId)) {
                request.setAttribute("errorMessage",
                        "The selected service could not be found. Please choose a valid option.");
                request.getRequestDispatcher("/booking.jsp").forward(request, response);
                return;
            }

            String insertSql = "INSERT INTO bookings "
                    + "(customer_name, email, phone, service_type, service_id, visit_date, persons, status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

            int generatedId = 0;
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, customerName);
                ps.setString(2, email);
                ps.setString(3, phone);
                ps.setString(4, serviceType);
                ps.setInt(5, serviceId);
                ps.setDate(6, visitDate);
                ps.setInt(7, persons);
                ps.setString(8, "Pending");

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            generatedId = keys.getInt(1);
                        }
                    }
                }
            }

            // Redirect after POST (PRG pattern) to avoid duplicate submissions on refresh
            response.sendRedirect("booking.jsp?success=1&bookingId=" + generatedId);

        } catch (SQLException e) {
            request.setAttribute("errorMessage", DBConnection.getFriendlyErrorMessage(e));
            request.getRequestDispatcher("/booking.jsp").forward(request, response);
        }
    }

    private String validateInputs(String customerName, String email, String phone,
                                  String serviceType, String serviceIdStr,
                                  String visitDateStr, String personsStr) {
        if (customerName.length() < 2 || customerName.length() > 100) {
            return "Please enter your full name (at least 2 characters).";
        }
        if (!EMAIL_PATTERN.matcher(email).matches()) {
            return "Please enter a valid email address.";
        }
        String digitsOnly = phone.replaceAll("[\\s\\-()+]", "");
        if (!digitsOnly.matches("\\d{10,15}")) {
            return "Please enter a valid 10 to 15 digit phone number.";
        }
        if (!"Homestay".equals(serviceType) && !"Tour Guide".equals(serviceType)) {
            return "Please select a valid service type (Homestay or Tour Guide).";
        }
        try {
            int serviceId = Integer.parseInt(serviceIdStr);
            if (serviceId <= 0) {
                return "Please choose a specific homestay or tour guide.";
            }
        } catch (NumberFormatException e) {
            return "Please choose a specific homestay or tour guide.";
        }
        try {
            LocalDate visitDate = LocalDate.parse(visitDateStr);
            if (visitDate.isBefore(LocalDate.now())) {
                return "Visit date cannot be in the past.";
            }
        } catch (DateTimeParseException e) {
            return "Please select a valid visit date.";
        }
        try {
            int persons = Integer.parseInt(personsStr);
            if (persons < 1 || persons > 50) {
                return "Number of persons must be between 1 and 50.";
            }
        } catch (NumberFormatException e) {
            return "Please enter a valid number of persons.";
        }
        return null;
    }

    private boolean serviceExists(Connection conn, String serviceType, int serviceId) throws SQLException {
        String sql = "Homestay".equals(serviceType)
                ? "SELECT 1 FROM homestays WHERE homestay_id = ?"
                : "SELECT 1 FROM guides WHERE guide_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, serviceId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private String trimParam(String value) {
        return value == null ? "" : value.trim();
    }
}
