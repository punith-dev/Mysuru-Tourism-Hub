<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.tourism.DBConnection" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    String pageTitle = "Tourist Places";
    String activePage = "places";

    List<Map<String, String>> places = new ArrayList<>();
    String dbError = null;

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(
                 "SELECT place_id, place_name, description, location, image FROM places ORDER BY place_id ASC");
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            Map<String, String> row = new HashMap<>();
            row.put("id", String.valueOf(rs.getInt("place_id")));
            row.put("name", rs.getString("place_name"));
            row.put("description", rs.getString("description"));
            row.put("location", rs.getString("location"));
            row.put("image", rs.getString("image"));
            places.add(row);
        }
    } catch (SQLException e) {
        dbError = DBConnection.getFriendlyErrorMessage(e);
    }
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<section class="page-banner">
    <div class="container">
        <h1>Tourist Places in Mysuru</h1>
        <p>
            Explore Mysuru District's iconic palaces, temples, gardens, churches, and wildlife attractions.
        </p>
    </div>
</section>

<section class="section">
    <div class="container">
        <% if (dbError != null) { %>
            <div class="alert alert-error">
                <strong>Unable to Load Tourist Places</strong>
                <%= esc(dbError) %>
            </div>
        <% } else { %>
            <div class="toolbar">
                <input type="text" id="cardSearchInput" class="search-input"
                       placeholder="Search tourist places by name or location...">
                <a href="booking.jsp" class="btn btn-primary btn-sm">Plan a Visit &amp; Book</a>
            </div>

            <% if (places.isEmpty()) { %>
                <div class="alert alert-info">
                    <strong>No tourist places found in the database.</strong>
                    Run <code>database.sql</code> to populate the <code>places</code> table safely.
                </div>
            <% } else { %>
                <div class="cards-grid">
                    <% for (Map<String, String> place : places) {
                        String pName = place.get("name");
                        String pLoc = place.get("location");
                        String imgSrc = resolvePlaceImage(place.get("image"), pName);
                        String fallbackImg = fallbackPlaceImage(pName);
                    %>
                    <article class="card" data-search="<%= esc(pName + " " + pLoc) %>">
                        <div class="card-media">
                            <img src="<%= esc(imgSrc) %>"
                                 alt="<%= esc(pName) %>"
                                 onerror="this.onerror=null; this.src='<%= esc(fallbackImg) %>';">
                            <span class="card-badge">&#128205; <%= esc(pLoc) %></span>
                        </div>
                        <div class="card-body">
                            <h2 class="card-title"><%= esc(pName) %></h2>
                            <div class="card-meta">
                                <span class="meta-pill"><%= esc(pLoc) %></span>
                            </div>
                            <p class="card-desc"><%= esc(place.get("description")) %></p>
                            <div class="card-footer">
                                <a href="booking.jsp" class="btn btn-maroon btn-sm">Book Guide / Stay</a>
                            </div>
                        </div>
                    </article>
                    <% } %>
                </div>
                <div id="emptySearchMessage" class="alert alert-info" style="display:none; margin-top:20px;">
                    <strong>No matching places found.</strong> Try searching for Mysore Palace, Chamundi Hills, or Zoo.
                </div>
            <% } %>
        <% } %>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
