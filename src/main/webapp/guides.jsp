<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.tourism.DBConnection" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    String pageTitle = "Tour Guides";
    String activePage = "guides";

    List<Map<String, String>> guides = new ArrayList<>();
    String dbError = null;

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(
                 "SELECT guide_id, guide_name, experience, language, contact, price FROM guides ORDER BY guide_id ASC");
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            Map<String, String> row = new HashMap<>();
            row.put("id", String.valueOf(rs.getInt("guide_id")));
            row.put("name", rs.getString("guide_name"));
            row.put("experience", rs.getString("experience"));
            row.put("language", rs.getString("language"));
            row.put("contact", rs.getString("contact"));
            row.put("price", rs.getString("price"));
            guides.add(row);
        }
    } catch (SQLException e) {
        dbError = DBConnection.getFriendlyErrorMessage(e);
    }
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<section class="page-banner">
    <div class="container">
        <h1>Local Tour Guides</h1>
        <p>
            Connect with knowledgeable local guides for palaces, heritage walks, and temple tours in Mysuru.
        </p>
    </div>
</section>

<section class="section">
    <div class="container">
        <div class="alert alert-info">
            <strong>Sample Demonstration Listings</strong>
            The tour guide profiles and contact numbers shown below are sample demonstration data for this
            college project showcase, not verified commercial guides.
        </div>

        <% if (dbError != null) { %>
            <div class="alert alert-error">
                <strong>Unable to Load Tour Guides</strong>
                <%= esc(dbError) %>
            </div>
        <% } else { %>
            <div class="toolbar">
                <input type="text" id="cardSearchInput" class="search-input"
                       placeholder="Search guides by name or spoken language...">
                <a href="booking.jsp?serviceType=Tour+Guide" class="btn btn-maroon btn-sm">Request a Tour Guide</a>
            </div>

            <% if (guides.isEmpty()) { %>
                <div class="alert alert-info">
                    <strong>No tour guides found in the database.</strong>
                    Run <code>database.sql</code> to populate sample tour guide records.
                </div>
            <% } else { %>
                <div class="cards-grid-2">
                    <% for (Map<String, String> guide : guides) {
                        String gName = guide.get("name");
                        String gLang = guide.get("language");
                    %>
                    <article class="card" data-search="<%= esc(gName + " " + gLang) %>">
                        <div class="card-body">
                            <div class="card-meta">
                                <span class="meta-pill demo">Sample Listing</span>
                                <span class="meta-pill price">&#8377;<%= formatPrice(guide.get("price")) %> / day</span>
                            </div>
                            <h2 class="card-title"><%= esc(gName) %></h2>
                            <ul class="info-list">
                                <li><span>Experience</span><span><%= formatExperience(guide.get("experience")) %></span></li>
                                <li><span>Languages</span><span><%= esc(gLang) %></span></li>
                                <li><span>Contact Number</span><span><%= esc(guide.get("contact")) %></span></li>
                                <li><span>Guide Fee</span><span>&#8377;<%= formatPrice(guide.get("price")) %> / day</span></li>
                            </ul>
                            <div class="card-footer">
                                <a href="booking.jsp?serviceType=Tour+Guide&serviceId=<%= esc(guide.get("id")) %>"
                                   class="btn btn-maroon btn-sm">Book This Guide</a>
                            </div>
                        </div>
                    </article>
                    <% } %>
                </div>
                <div id="emptySearchMessage" class="alert alert-info" style="display:none; margin-top:20px;">
                    <strong>No matching tour guides found.</strong> Try searching by language such as English, Kannada, or Hindi.
                </div>
            <% } %>
        <% } %>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
