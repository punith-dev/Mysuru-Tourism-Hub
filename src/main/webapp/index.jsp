<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.tourism.DBConnection" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    String pageTitle = "Home";
    String activePage = "home";

    List<Map<String, String>> featuredPlaces = new ArrayList<>();
    List<Map<String, String>> featuredHomestays = new ArrayList<>();
    List<Map<String, String>> featuredGuides = new ArrayList<>();
    String dbError = null;

    try (Connection conn = DBConnection.getConnection()) {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT place_id, place_name, description, location, image FROM places ORDER BY place_id ASC LIMIT 3");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("name", rs.getString("place_name"));
                row.put("description", rs.getString("description"));
                row.put("location", rs.getString("location"));
                row.put("image", rs.getString("image"));
                featuredPlaces.add(row);
            }
        }

        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT homestay_id, name, location, price, contact, description FROM homestays ORDER BY homestay_id ASC LIMIT 3");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("id", String.valueOf(rs.getInt("homestay_id")));
                row.put("name", rs.getString("name"));
                row.put("location", rs.getString("location"));
                row.put("price", rs.getString("price"));
                row.put("contact", rs.getString("contact"));
                row.put("description", rs.getString("description"));
                featuredHomestays.add(row);
            }
        }

        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT guide_id, guide_name, experience, language, contact, price FROM guides ORDER BY guide_id ASC LIMIT 3");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("id", String.valueOf(rs.getInt("guide_id")));
                row.put("name", rs.getString("guide_name"));
                row.put("experience", rs.getString("experience"));
                row.put("language", rs.getString("language"));
                row.put("contact", rs.getString("contact"));
                row.put("price", rs.getString("price"));
                featuredGuides.add(row);
            }
        }
    } catch (SQLException e) {
        dbError = DBConnection.getFriendlyErrorMessage(e);
    }
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<!-- Hero Section: Mysore Palace -->
<section class="hero">
    <img src="images/mysore_palace.jpg" alt="Mysore Palace illuminated at dusk" class="hero-bg">
    <div class="hero-overlay"></div>
    <div class="container hero-content">
        <span class="hero-pill">Cultural Capital of Karnataka &bull; Mysuru District</span>
        <h1>Experience the Royal Heritage of Mysuru</h1>
        <p>
            Explore centuries-old palaces, sacred hilltops, musical gardens, welcoming homestays,
            and experienced local tour guides across Mysuru District in one smart portal.
        </p>
        <div class="hero-actions">
            <a href="places.jsp" class="btn btn-primary">Explore Tourist Places</a>
            <a href="booking.jsp" class="btn btn-secondary">Book Stay or Tour Guide</a>
        </div>
    </div>
</section>

<!-- Quick Highlights Strip -->
<section class="stats-strip">
    <div class="container stats-grid">
        <div class="stat-item">
            <div class="stat-icon">&#127984;</div>
            <div>
                <strong>Iconic Attractions</strong>
                <span>Palaces, Hills, Gardens &amp; Zoo</span>
            </div>
        </div>
        <div class="stat-item">
            <div class="stat-icon">&#127969;</div>
            <div>
                <strong>Local Homestays</strong>
                <span>Comfortable Mysuru sample stays</span>
            </div>
        </div>
        <div class="stat-item">
            <div class="stat-icon">&#129517;</div>
            <div>
                <strong>Tour Guides</strong>
                <span>Multilingual local storytellers</span>
            </div>
        </div>
        <div class="stat-item">
            <div class="stat-icon">&#128197;</div>
            <div>
                <strong>Easy Booking</strong>
                <span>Direct request &amp; status tracking</span>
            </div>
        </div>
    </div>
</section>

<% if (dbError != null) { %>
<div class="container" style="margin-top: 28px;">
    <div class="alert alert-error">
        <strong>Database Connection Notice</strong>
        <%= esc(dbError) %>
    </div>
</div>
<% } %>

<!-- Introduction to Mysuru Tourism -->
<section class="section">
    <div class="container intro-grid">
        <div>
            <span class="section-kicker">Welcome to Mysuru</span>
            <h2 style="font-family: var(--font-display); font-size: clamp(1.65rem, 3vw, 2.25rem); color: var(--royal-maroon); margin-bottom: 14px;">
                Where Royal Splendor Meets Warm Local Hospitality
            </h2>
            <p style="color: var(--text-muted); margin-bottom: 14px;">
                Nestled at the foot of Chamundi Hills in southern Karnataka, Mysuru (formerly Mysore)
                is celebrated worldwide for its grand Wadiyar palaces, Mysore silk, fragrant sandalwood,
                classical yoga traditions, and vibrant Dasara festivities.
            </p>
            <p style="color: var(--text-muted);">
                <strong>Mysuru Tourism Hub</strong> connects travelers with key tourist attractions
                and lets visitors request bookings for local homestays and knowledgeable guides seamlessly.
            </p>

            <div class="intro-highlights">
                <div class="highlight-box">
                    <strong>Heritage Architecture</strong>
                    <span>Indo-Saracenic palaces &amp; Neo-Gothic cathedrals</span>
                </div>
                <div class="highlight-box">
                    <strong>Nature &amp; Wildlife</strong>
                    <span>Chamundi Hills, KRS Gardens &amp; Mysuru Zoo</span>
                </div>
                <div class="highlight-box">
                    <strong>Authentic Stays</strong>
                    <span>Courtyard homestays close to city landmarks</span>
                </div>
                <div class="highlight-box">
                    <strong>Guided Tours</strong>
                    <span>History walks in Kannada, English &amp; Hindi</span>
                </div>
            </div>
        </div>

        <div class="intro-image-card">
            <img src="images/mysore_palace.jpg" alt="Amba Vilas Mysore Palace">
            <div class="intro-image-caption">
                <strong>Amba Vilas (Mysore Palace)</strong> &mdash; Heart of Mysuru's royal legacy and illuminated landmark.
            </div>
        </div>
    </div>
</section>

<!-- Popular Tourist Attractions -->
<section class="section section-warm">
    <div class="container">
        <div class="section-header">
            <div>
                <span class="section-kicker">Must-Visit Landmarks</span>
                <h2>Popular Tourist Attractions</h2>
                <p class="section-subtitle">
                    Discover the most loved heritage monuments, gardens, and wildlife destinations in Mysuru.
                </p>
            </div>
            <a href="places.jsp" class="btn btn-outline">View All Places</a>
        </div>

        <% if (featuredPlaces.isEmpty()) { %>
            <div class="alert alert-info">
                <strong>No tourist places loaded yet.</strong>
                Ensure MySQL is configured in <code>db.properties</code> and sample data from <code>database.sql</code> is present.
            </div>
        <% } else { %>
            <div class="cards-grid">
                <% for (Map<String, String> place : featuredPlaces) {
                    String pName = place.get("name");
                    String imgSrc = resolvePlaceImage(place.get("image"), pName);
                    String fallbackImg = fallbackPlaceImage(pName);
                %>
                <article class="card">
                    <div class="card-media">
                        <img src="<%= esc(imgSrc) %>"
                             alt="<%= esc(pName) %>"
                             onerror="this.onerror=null; this.src='<%= esc(fallbackImg) %>';">
                        <span class="card-badge">&#128205; <%= esc(place.get("location")) %></span>
                    </div>
                    <div class="card-body">
                        <h3 class="card-title"><%= esc(pName) %></h3>
                        <p class="card-desc"><%= esc(place.get("description")) %></p>
                        <div class="card-footer">
                            <a href="places.jsp" class="btn btn-maroon btn-sm">Explore Details</a>
                        </div>
                    </div>
                </article>
                <% } %>
            </div>
        <% } %>
    </div>
</section>

<!-- Homestays Section -->
<section class="section">
    <div class="container">
        <div class="section-header">
            <div>
                <span class="section-kicker">Stay Like a Local</span>
                <h2>Featured Homestays</h2>
                <p class="section-subtitle">
                    Comfortable, family-friendly homestays across Mysuru.
                    <em>(Sample demonstration listings for academic showcase.)</em>
                </p>
            </div>
            <a href="homestays.jsp" class="btn btn-outline">Browse All Homestays</a>
        </div>

        <% if (featuredHomestays.isEmpty()) { %>
            <div class="alert alert-info">
                <strong>No homestay records loaded yet.</strong>
                Check your MySQL connection or run <code>database.sql</code> to insert sample homestays.
            </div>
        <% } else { %>
            <div class="cards-grid">
                <% for (Map<String, String> stay : featuredHomestays) { %>
                <article class="card">
                    <div class="card-body">
                        <div class="card-meta">
                            <span class="meta-pill demo">Sample Listing</span>
                            <span class="meta-pill price">&#8377;<%= formatPrice(stay.get("price")) %> / night</span>
                        </div>
                        <h3 class="card-title"><%= esc(stay.get("name")) %></h3>
                        <p class="card-desc"><%= esc(stay.get("description")) %></p>
                        <ul class="info-list">
                            <li><span>Location</span><span><%= esc(stay.get("location")) %></span></li>
                            <li><span>Contact</span><span><%= esc(stay.get("contact")) %></span></li>
                        </ul>
                        <div class="card-footer">
                            <a href="booking.jsp?serviceType=Homestay&serviceId=<%= esc(stay.get("id")) %>"
                               class="btn btn-primary btn-sm">Book Homestay</a>
                        </div>
                    </div>
                </article>
                <% } %>
            </div>
        <% } %>
    </div>
</section>

<!-- Tour Guides Section -->
<section class="section section-warm">
    <div class="container">
        <div class="section-header">
            <div>
                <span class="section-kicker">Guided Experiences</span>
                <h2>Local Tour Guides</h2>
                <p class="section-subtitle">
                    Explore palaces and temples with experienced guides fluent in multiple languages.
                    <em>(Sample demonstration listings for academic showcase.)</em>
                </p>
            </div>
            <a href="guides.jsp" class="btn btn-outline">Meet All Guides</a>
        </div>

        <% if (featuredGuides.isEmpty()) { %>
            <div class="alert alert-info">
                <strong>No tour guide records loaded yet.</strong>
                Check your MySQL connection or run <code>database.sql</code> to insert sample tour guides.
            </div>
        <% } else { %>
            <div class="cards-grid">
                <% for (Map<String, String> guide : featuredGuides) { %>
                <article class="card">
                    <div class="card-body">
                        <div class="card-meta">
                            <span class="meta-pill demo">Sample Listing</span>
                            <span class="meta-pill price">&#8377;<%= formatPrice(guide.get("price")) %> / day</span>
                        </div>
                        <h3 class="card-title"><%= esc(guide.get("name")) %></h3>
                        <ul class="info-list">
                            <li><span>Experience</span><span><%= formatExperience(guide.get("experience")) %></span></li>
                            <li><span>Languages</span><span><%= esc(guide.get("language")) %></span></li>
                            <li><span>Contact</span><span><%= esc(guide.get("contact")) %></span></li>
                        </ul>
                        <div class="card-footer">
                            <a href="booking.jsp?serviceType=Tour+Guide&serviceId=<%= esc(guide.get("id")) %>"
                               class="btn btn-maroon btn-sm">Book Guide</a>
                        </div>
                    </div>
                </article>
                <% } %>
            </div>
        <% } %>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
