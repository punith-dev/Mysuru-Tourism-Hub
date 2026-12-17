<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.tourism.DBConnection" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    String pageTitle = "Book Stay or Guide";
    String activePage = "booking";

    List<Map<String, String>> homestayOptions = new ArrayList<>();
    List<Map<String, String>> guideOptions = new ArrayList<>();
    String dbError = null;

    try (Connection conn = DBConnection.getConnection()) {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT homestay_id, name, location, price FROM homestays ORDER BY homestay_id ASC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("id", String.valueOf(rs.getInt("homestay_id")));
                row.put("label", rs.getString("name") + " - " + rs.getString("location")
                        + " (Rs. " + formatPrice(rs.getString("price")) + "/night)");
                homestayOptions.add(row);
            }
        }

        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT guide_id, guide_name, language, price FROM guides ORDER BY guide_id ASC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("id", String.valueOf(rs.getInt("guide_id")));
                row.put("label", rs.getString("guide_name") + " (" + rs.getString("language")
                        + " - Rs. " + formatPrice(rs.getString("price")) + "/day)");
                guideOptions.add(row);
            }
        }
    } catch (SQLException e) {
        dbError = DBConnection.getFriendlyErrorMessage(e);
    }

    String errorMessage = (String) request.getAttribute("errorMessage");
    boolean isSuccess = "1".equals(request.getParameter("success"));
    String bookingIdParam = request.getParameter("bookingId");

    String valName = request.getAttribute("customer_name") != null
            ? (String) request.getAttribute("customer_name") : "";
    String valEmail = request.getAttribute("email") != null
            ? (String) request.getAttribute("email") : "";
    String valPhone = request.getAttribute("phone") != null
            ? (String) request.getAttribute("phone") : "";
    String valServiceType = request.getAttribute("service_type") != null
            ? (String) request.getAttribute("service_type")
            : (request.getParameter("serviceType") != null ? request.getParameter("serviceType") : "Homestay");
    if (!"Homestay".equals(valServiceType) && !"Tour Guide".equals(valServiceType)) {
        valServiceType = "Homestay";
    }
    String valServiceId = request.getAttribute("service_id") != null
            ? (String) request.getAttribute("service_id")
            : (request.getParameter("serviceId") != null ? request.getParameter("serviceId") : "");
    String valVisitDate = request.getAttribute("visit_date") != null
            ? (String) request.getAttribute("visit_date") : "";
    String valPersons = request.getAttribute("persons") != null
            ? (String) request.getAttribute("persons") : "2";
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<section class="page-banner">
    <div class="container">
        <h1>Book a Homestay or Tour Guide</h1>
        <p>
            Submit your Mysuru travel request below. All bookings are saved safely with status Pending for admin review.
        </p>
    </div>
</section>

<section class="section">
    <div class="container">
        <% if (isSuccess) { %>
            <div class="alert alert-success">
                <strong>Booking Request Submitted Successfully!</strong>
                Your booking request
                <% if (bookingIdParam != null && !bookingIdParam.trim().isEmpty() && !"0".equals(bookingIdParam)) { %>
                    (Reference ID: <strong>#<%= esc(bookingIdParam) %></strong>)
                <% } %>
                has been saved to MySQL with status <strong>Pending</strong>.
                An administrator can review and approve your request in the Admin Dashboard.
            </div>
        <% } %>

        <% if (errorMessage != null) { %>
            <div class="alert alert-error">
                <strong>Could Not Submit Booking</strong>
                <%= esc(errorMessage) %>
            </div>
        <% } %>

        <% if (dbError != null) { %>
            <div class="alert alert-error">
                <strong>Database Connection Notice</strong>
                <%= esc(dbError) %>
            </div>
        <% } %>

        <div class="booking-layout">
            <div class="form-card">
                <h2>Booking Request Form</h2>
                <p style="color: var(--text-muted); font-size: 0.92rem;">
                    Fill in your contact details, select a service, and choose your preferred visit date.
                </p>

                <form id="bookingForm" method="post" action="booking" novalidate>
                    <div class="form-grid">
                        <div class="form-group full">
                            <label for="customer_name">Customer Name *</label>
                            <input type="text" id="customer_name" name="customer_name"
                                   value="<%= esc(valName) %>"
                                   placeholder="Enter your full name" required>
                            <span class="field-error" id="customer_name_error"></span>
                        </div>

                        <div class="form-group">
                            <label for="email">Email Address *</label>
                            <input type="email" id="email" name="email"
                                   value="<%= esc(valEmail) %>"
                                   placeholder="you@example.com" required>
                            <span class="field-error" id="email_error"></span>
                        </div>

                        <div class="form-group">
                            <label for="phone">Phone Number *</label>
                            <input type="tel" id="phone" name="phone"
                                   value="<%= esc(valPhone) %>"
                                   placeholder="e.g. 9876543210" required>
                            <span class="field-error" id="phone_error"></span>
                        </div>

                        <div class="form-group">
                            <label for="service_type">Service Type *</label>
                            <select id="service_type" name="service_type" required>
                                <option value="Homestay" <%= "Homestay".equals(valServiceType) ? "selected" : "" %>>Homestay</option>
                                <option value="Tour Guide" <%= "Tour Guide".equals(valServiceType) ? "selected" : "" %>>Tour Guide</option>
                            </select>
                            <span class="field-error" id="service_type_error"></span>
                        </div>

                        <div class="form-group">
                            <label for="service_id">Select Service *</label>
                            <select id="service_id" name="service_id" data-selected="<%= esc(valServiceId) %>" required>
                                <option value="">-- Select a Service --</option>
                            </select>
                            <span class="field-error" id="service_id_error"></span>
                        </div>

                        <div class="form-group">
                            <label for="visit_date">Visit Date *</label>
                            <input type="date" id="visit_date" name="visit_date"
                                   value="<%= esc(valVisitDate) %>" required>
                            <span class="field-error" id="visit_date_error"></span>
                        </div>

                        <div class="form-group">
                            <label for="persons">Number of Persons *</label>
                            <input type="number" id="persons" name="persons"
                                   value="<%= esc(valPersons) %>"
                                   min="1" max="50" required>
                            <span class="field-error" id="persons_error"></span>
                        </div>

                        <div class="form-group full" style="margin-top: 6px;">
                            <button type="submit" class="btn btn-primary">Submit Booking Request</button>
                        </div>
                    </div>
                </form>
            </div>

            <aside class="info-panel">
                <h3>How Your Booking Works</h3>
                <ul class="steps-list">
                    <li>
                        <span class="step-num">1</span>
                        <span>Choose whether you want to book a <strong>Homestay</strong> or a <strong>Tour Guide</strong>.</span>
                    </li>
                    <li>
                        <span class="step-num">2</span>
                        <span>Select your preferred listing from the live MySQL catalog and pick your visit date.</span>
                    </li>
                    <li>
                        <span class="step-num">3</span>
                        <span>Your request is validated by <code>BookingServlet</code> and stored with status <strong>Pending</strong>.</span>
                    </li>
                    <li>
                        <span class="step-num">4</span>
                        <span>The portal administrator reviews and updates your status to <strong>Approved</strong> or <strong>Rejected</strong>.</span>
                    </li>
                </ul>

                <div class="alert alert-info" style="margin-bottom: 0;">
                    <strong>Sample Data Notice</strong>
                    Listings represent demonstration entries created for academic testing.
                </div>
            </aside>
        </div>
    </div>
</section>

<script>
    const BOOKING_SERVICES = {
        "Homestay": [
            <% for (int i = 0; i < homestayOptions.size(); i++) {
                Map<String, String> h = homestayOptions.get(i);
            %>
            { id: "<%= escJs(h.get("id")) %>", label: "<%= escJs(h.get("label")) %>" }<%= (i < homestayOptions.size() - 1) ? "," : "" %>
            <% } %>
        ],
        "Tour Guide": [
            <% for (int i = 0; i < guideOptions.size(); i++) {
                Map<String, String> g = guideOptions.get(i);
            %>
            { id: "<%= escJs(g.get("id")) %>", label: "<%= escJs(g.get("label")) %>" }<%= (i < guideOptions.size() - 1) ? "," : "" %>
            <% } %>
        ]
    };
</script>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
