<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.tourism.DBConnection" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    String pageTitle = "Homestays";
    String activePage = "homestays";

    List<Map<String, String>> homestays = new ArrayList<>();
    String dbError = null;

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(
                 "SELECT homestay_id, name, location, price, contact, description FROM homestays ORDER BY homestay_id ASC");
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            Map<String, String> row = new HashMap<>();
            row.put("id", String.valueOf(rs.getInt("homestay_id")));
            row.put("name", rs.getString("name"));
            row.put("location", rs.getString("location"));
            row.put("price", rs.getString("price"));
            row.put("contact", rs.getString("contact"));
            row.put("description", rs.getString("description"));
            homestays.add(row);
        }
    } catch (SQLException e) {
        dbError = DBConnection.getFriendlyErrorMessage(e);
    }
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<section class="page-banner">
    <div class="container">
        <h1>Mysuru Homestays</h1>
        <p>
            Browse warm, comfortable homestays across Mysuru District and request your stay online.
        </p>
    </div>
</section>

<section class="section">
    <div class="container">
        <div class="alert alert-info">
            <strong>Sample Demonstration Listings</strong>
            The homestay records and contact numbers shown below are demonstration data for this
            academic project showcase, not verified commercial businesses.
        </div>

        <% if (dbError != null) { %>
            <div class="alert alert-error">
                <strong>Unable to Load Homestays</strong>
                <%= esc(dbError) %>
            </div>
        <% } else { %>
            <div class="toolbar">
                <input type="text" id="cardSearchInput" class="search-input"
                       placeholder="Search homestays by name or area...">
                <a href="booking.jsp?serviceType=Homestay" class="btn btn-primary btn-sm">Request Homestay Booking</a>
            </div>

            <% if (homestays.isEmpty()) { %>
                <div class="alert alert-info">
                    <strong>No homestays found in the database.</strong>
                    Run <code>database.sql</code> to populate sample homestay records.
                </div>
            <% } else { %>
                <div class="cards-grid-2">
                    <% for (Map<String, String> stay : homestays) {
                        String name = stay.get("name");
                        String loc = stay.get("location");
                    %>
                    <article class="card" data-search="<%= esc(name + " " + loc) %>">
                        <div class="card-body">
                            <div class="card-meta">
                                <span class="meta-pill demo">Sample Listing</span>
                                <span class="meta-pill price">&#8377;<%= formatPrice(stay.get("price")) %> / night</span>
                            </div>
                            <h2 class="card-title"><%= esc(name) %></h2>
                            <p class="card-desc"><%= esc(stay.get("description")) %></p>
                            <ul class="info-list">
                                <li><span>Location</span><span><%= esc(loc) %></span></li>
                                <li><span>Price per Night</span><span>&#8377;<%= formatPrice(stay.get("price")) %></span></li>
                                <li><span>Contact Number</span><span><%= esc(stay.get("contact")) %></span></li>
                            </ul>
                            <div class="card-footer">
                                <a href="booking.jsp?serviceType=Homestay&serviceId=<%= esc(stay.get("id")) %>"
                                   class="btn btn-primary btn-sm">Book This Homestay</a>
                            </div>
                        </div>
                    </article>
                    <% } %>
                </div>
                <div id="emptySearchMessage" class="alert alert-info" style="display:none; margin-top:20px;">
                    <strong>No matching homestays found.</strong> Try another area or name.
                </div>
            <% } %>
        <% } %>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
