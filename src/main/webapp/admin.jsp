<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.tourism.DBConnection" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    if (session == null || session.getAttribute("adminUser") == null) {
        response.sendRedirect("login.jsp?error=Please+login+to+access+the+admin+dashboard.");
        return;
    }
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    String pageTitle = "Admin Dashboard";
    String activePage = "admin";
    String adminUser = (String) session.getAttribute("adminUser");

    String adminMessage = (String) session.getAttribute("adminMessage");
    String adminError = (String) session.getAttribute("adminError");
    session.removeAttribute("adminMessage");
    session.removeAttribute("adminError");

    List<Map<String, String>> bookings = new ArrayList<>();
    String dbError = null;
    int totalCount = 0;
    int pendingCount = 0;
    int approvedCount = 0;
    int rejectedCount = 0;

    String querySql =
            "SELECT b.booking_id, b.customer_name, b.email, b.phone, "
          + "b.service_type, b.service_id, b.visit_date, b.persons, b.status, "
          + "CASE "
          + "  WHEN b.service_type = 'Homestay' THEN h.name "
          + "  WHEN b.service_type = 'Tour Guide' THEN g.guide_name "
          + "  ELSE NULL "
          + "END AS service_name "
          + "FROM bookings b "
          + "LEFT JOIN homestays h ON b.service_type = 'Homestay' AND b.service_id = h.homestay_id "
          + "LEFT JOIN guides g ON b.service_type = 'Tour Guide' AND b.service_id = g.guide_id "
          + "ORDER BY b.booking_id DESC";

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(querySql);
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            Map<String, String> row = new HashMap<>();
            String status = rs.getString("status");
            if (status == null || status.trim().isEmpty()) {
                status = "Pending";
            }
            String svcName = rs.getString("service_name");
            if (svcName == null || svcName.trim().isEmpty()) {
                svcName = "Service #" + rs.getInt("service_id");
            }

            row.put("id", String.valueOf(rs.getInt("booking_id")));
            row.put("customerName", rs.getString("customer_name"));
            row.put("email", rs.getString("email"));
            row.put("phone", rs.getString("phone"));
            row.put("serviceType", rs.getString("service_type"));
            row.put("serviceName", svcName);
            row.put("visitDate", rs.getString("visit_date"));
            row.put("persons", String.valueOf(rs.getInt("persons")));
            row.put("status", status);
            bookings.add(row);

            totalCount++;
            if ("Approved".equalsIgnoreCase(status)) {
                approvedCount++;
            } else if ("Rejected".equalsIgnoreCase(status)) {
                rejectedCount++;
            } else {
                pendingCount++;
            }
        }
    } catch (SQLException e) {
        dbError = DBConnection.getFriendlyErrorMessage(e);
    }
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<section class="page-banner">
    <div class="container" style="display:flex; flex-wrap:wrap; align-items:center; justify-content:space-between; gap:16px;">
        <div>
            <h1>Admin Booking Dashboard</h1>
            <p>Signed in as <strong><%= esc(adminUser) %></strong> &mdash; Manage homestay and guide booking requests.</p>
        </div>
        <a href="login?action=logout" class="btn btn-secondary btn-sm">Logout</a>
    </div>
</section>

<section class="section">
    <div class="container">
        <% if (adminMessage != null) { %>
            <div class="alert alert-success"><%= esc(adminMessage) %></div>
        <% } %>

        <% if (adminError != null) { %>
            <div class="alert alert-error"><%= esc(adminError) %></div>
        <% } %>

        <% if (dbError != null) { %>
            <div class="alert alert-error">
                <strong>Database Connection Error</strong>
                <%= esc(dbError) %>
            </div>
        <% } else { %>
            <!-- KPI Cards -->
            <div class="kpi-grid">
                <div class="kpi-card">
                    <span>Total Bookings</span>
                    <strong><%= totalCount %></strong>
                </div>
                <div class="kpi-card">
                    <span>Pending Review</span>
                    <strong style="color: #b45309;"><%= pendingCount %></strong>
                </div>
                <div class="kpi-card">
                    <span>Approved</span>
                    <strong style="color: #166534;"><%= approvedCount %></strong>
                </div>
                <div class="kpi-card">
                    <span>Rejected</span>
                    <strong style="color: #991b1b;"><%= rejectedCount %></strong>
                </div>
            </div>

            <div class="toolbar">
                <div class="filter-tabs">
                    <button type="button" class="filter-btn active" data-status-filter="All">All (<%= totalCount %>)</button>
                    <button type="button" class="filter-btn" data-status-filter="Pending">Pending (<%= pendingCount %>)</button>
                    <button type="button" class="filter-btn" data-status-filter="Approved">Approved (<%= approvedCount %>)</button>
                    <button type="button" class="filter-btn" data-status-filter="Rejected">Rejected (<%= rejectedCount %>)</button>
                </div>
            </div>

            <% if (bookings.isEmpty()) { %>
                <div class="alert alert-info">
                    <strong>No bookings received yet.</strong>
                    Once visitors submit requests via <a href="booking.jsp" style="text-decoration:underline;">booking.jsp</a>, they will appear here.
                </div>
            <% } else { %>
                <div class="table-card">
                    <div class="table-responsive">
                        <table>
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Customer Details</th>
                                    <th>Service</th>
                                    <th>Visit Date &amp; Guests</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, String> b : bookings) {
                                    String st = b.get("status");
                                    String badgeClass = "status-pending";
                                    if ("Approved".equalsIgnoreCase(st)) {
                                        badgeClass = "status-approved";
                                    } else if ("Rejected".equalsIgnoreCase(st)) {
                                        badgeClass = "status-rejected";
                                    }
                                %>
                                <tr data-booking-status="<%= esc(st) %>">
                                    <td><strong>#<%= esc(b.get("id")) %></strong></td>
                                    <td>
                                        <strong><%= esc(b.get("customerName")) %></strong><br>
                                        <span style="color: var(--text-muted); font-size: 0.84rem;">
                                            <%= esc(b.get("email")) %><br>
                                            <%= esc(b.get("phone")) %>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="meta-pill" style="margin-bottom:4px;"><%= esc(b.get("serviceType")) %></span><br>
                                        <strong><%= esc(b.get("serviceName")) %></strong>
                                    </td>
                                    <td>
                                        <strong><%= esc(b.get("visitDate")) %></strong><br>
                                        <span style="color: var(--text-muted); font-size: 0.84rem;">
                                            <%= esc(b.get("persons")) %> person(s)
                                        </span>
                                    </td>
                                    <td>
                                        <span class="status-badge <%= badgeClass %>"><%= esc(st) %></span>
                                    </td>
                                    <td>
                                        <div class="action-forms">
                                            <form method="post" action="admin">
                                                <input type="hidden" name="booking_id" value="<%= esc(b.get("id")) %>">
                                                <input type="hidden" name="status" value="Approved">
                                                <button type="submit" class="btn btn-approve"
                                                        <%= "Approved".equalsIgnoreCase(st) ? "disabled style='opacity:0.5;cursor:not-allowed;'" : "" %>>
                                                    Approve
                                                </button>
                                            </form>
                                            <form method="post" action="admin">
                                                <input type="hidden" name="booking_id" value="<%= esc(b.get("id")) %>">
                                                <input type="hidden" name="status" value="Rejected">
                                                <button type="submit" class="btn btn-reject"
                                                        <%= "Rejected".equalsIgnoreCase(st) ? "disabled style='opacity:0.5;cursor:not-allowed;'" : "" %>>
                                                    Reject
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            <% } %>
        <% } %>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
