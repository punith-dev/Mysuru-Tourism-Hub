-- ============================================================================
-- Mysuru Tourism Hub - Safe Database Inspection & Setup Script
-- Compatible with MySQL 8.0+
-- ============================================================================
-- IMPORTANT:
-- 1. This script NEVER drops tables or deletes existing records.
-- 2. Sample records are inserted ONLY when a table is completely empty,
--    so your existing places, homestays, guides, and bookings are preserved.
-- 3. All homestay and tour guide contact numbers below are demonstration data
--    for academic project showcase purposes, not verified real businesses.
-- 4. Railway MySQL Note: If importing into Railway's default `railway` database
--    instead of creating `mysuru_tourism`, replace `USE mysuru_tourism;` with
--    `USE railway;` (or set DB_NAME=mysuru_tourism in Railway Variables).
-- ============================================================================

CREATE DATABASE IF NOT EXISTS mysuru_tourism
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE mysuru_tourism;

-- ----------------------------------------------------------------------------
-- Step 1: Inspect existing tables (run these queries in MySQL Workbench / CLI
-- if you want to verify an existing database before importing)
-- ----------------------------------------------------------------------------
-- SHOW TABLES;
-- DESCRIBE places;
-- DESCRIBE homestays;
-- DESCRIBE guides;
-- DESCRIBE bookings;

-- ----------------------------------------------------------------------------
-- Step 2: Create missing tables safely without affecting existing ones
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS places (
    place_id INT AUTO_INCREMENT PRIMARY KEY,
    place_name VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    location VARCHAR(150) NOT NULL,
    image VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS homestays (
    homestay_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    location VARCHAR(150) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    contact VARCHAR(30) NOT NULL,
    description TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS guides (
    guide_id INT AUTO_INCREMENT PRIMARY KEY,
    guide_name VARCHAR(150) NOT NULL,
    experience VARCHAR(80) NOT NULL,
    language VARCHAR(150) NOT NULL,
    contact VARCHAR(30) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    service_type VARCHAR(50) NOT NULL,
    service_id INT NOT NULL,
    visit_date DATE NOT NULL,
    persons INT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Pending'
);

-- ----------------------------------------------------------------------------
-- Optional: If an existing table was created earlier without one of the
-- required columns, uncomment and run ONLY the specific ALTER TABLE line
-- needed after checking DESCRIBE output above.
-- ----------------------------------------------------------------------------
-- ALTER TABLE places ADD COLUMN image VARCHAR(255) NOT NULL DEFAULT 'images/mysore_palace.jpg';
-- ALTER TABLE homestays ADD COLUMN description TEXT;
-- ALTER TABLE bookings ADD COLUMN status VARCHAR(30) NOT NULL DEFAULT 'Pending';

-- ----------------------------------------------------------------------------
-- Step 3: Insert sample tourist places ONLY if the places table is empty
-- ----------------------------------------------------------------------------
INSERT INTO places (place_name, description, location, image)
SELECT tmp.place_name, tmp.description, tmp.location, tmp.image
FROM (
    SELECT
        'Mysore Palace' AS place_name,
        'The iconic royal residence of the Wadiyar dynasty, renowned for its Indo-Saracenic architecture, carved rosewood doors, stained-glass ceilings, and dazzling Sunday evening illumination with nearly 100,000 bulbs.' AS description,
        'Sayyaji Rao Road, Mysuru' AS location,
        'images/mysore_palace.jpg' AS image
    UNION ALL
    SELECT
        'Chamundi Hills',
        'A sacred hilltop overlooking Mysuru city, home to the ancient Sri Chamundeshwari Temple, the towering monolithic Nandi bull statue, and scenic sunrise viewpoints along 1,008 stone steps.',
        'Chamundi Hill Road, Mysuru',
        'images/chamundi_hills.jpg'
    UNION ALL
    SELECT
        'Brindavan Gardens',
        'World-famous symmetrical terraced gardens located below the Krishna Raja Sagara (KRS) Dam, celebrated for vibrant flower beds, calm boating ponds, and evening musical fountain light shows.',
        'KRS Dam Road, Mandya-Mysuru Border',
        'images/brindavan_gardens.jpg'
    UNION ALL
    SELECT
        'St. Philomena Church',
        'One of the tallest and grandest Neo-Gothic cathedrals in Asia, featuring twin 175-foot spires, tall stained-glass windows depicting biblical scenes, and serene prayer halls.',
        'Ashoka Road, Lashkar Mohalla, Mysuru',
        'images/st_philomena_church.jpg'
    UNION ALL
    SELECT
        'Mysuru Zoo',
        'Officially Sri Chamarajendra Zoological Gardens, founded in 1892, offering spacious naturalistic habitats for Asian elephants, tigers, giraffes, gorillas, and rich botanical gardens.',
        'Indiranagar, Zoo Road, Mysuru',
        'images/mysuru_zoo.jpg'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM places LIMIT 1);

-- ----------------------------------------------------------------------------
-- Step 4: Insert sample homestays ONLY if the homestays table is empty
-- NOTE: Sample demonstration listings only (fictional contact numbers).
-- ----------------------------------------------------------------------------
INSERT INTO homestays (name, location, price, contact, description)
SELECT tmp.name, tmp.location, tmp.price, tmp.contact, tmp.description
FROM (
    SELECT
        'Wadiyar Heritage Courtyard Stay' AS name,
        'Lakshmipuram, Near Mysore Palace (1.5 km)' AS location,
        2400.00 AS price,
        '+91 90000 11001 (Demo)' AS contact,
        'Traditional Mysuru red-oxide courtyard home with serene veranda, homemade South Indian breakfast, Wi-Fi, and easy cab access to major heritage landmarks.' AS description
    UNION ALL
    SELECT
        'Chamundi Foothills Villa',
        'Siddhartha Layout, Chamundi Foothills',
        3200.00,
        '+91 90000 11002 (Demo)',
        'Spacious family homestay overlooking green hill views with garden seating, air-conditioned rooms, secure parking, and quiet mornings near Chamundi Hills.'
    UNION ALL
    SELECT
        'Gokulam Yoga & Garden Stay',
        'Gokulam 3rd Stage, Mysuru',
        1850.00,
        '+91 90000 11003 (Demo)',
        'Peaceful tree-lined neighborhood homestay ideal for solo travelers and students, featuring airy sunlit rooms, filter coffee mornings, and cycle rentals.'
    UNION ALL
    SELECT
        'KRS Lakeview Homestay',
        'Yelwal - KRS Road, Mysuru',
        2750.00,
        '+91 90000 11004 (Demo)',
        'Relaxing countryside cottage near Brindavan Gardens offering spacious lawns, authentic Mysuru Pak welcome treats, and comfortable family suites.'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM homestays LIMIT 1);

-- ----------------------------------------------------------------------------
-- Step 5: Insert sample tour guides ONLY if the guides table is empty
-- NOTE: Sample demonstration listings only (fictional contact numbers).
-- ----------------------------------------------------------------------------
INSERT INTO guides (guide_name, experience, language, contact, price)
SELECT tmp.guide_name, tmp.experience, tmp.language, tmp.contact, tmp.price
FROM (
    SELECT
        'Raghavendra Rao' AS guide_name,
        '9 years' AS experience,
        'Kannada, English, Hindi' AS language,
        '+91 90000 22001 (Demo)' AS contact,
        1500.00 AS price
    UNION ALL
    SELECT
        'Lakshmi Narasimha',
        '6 years',
        'Kannada, English, Tamil',
        '+91 90000 22002 (Demo)',
        1200.00
    UNION ALL
    SELECT
        'Ananya Deshpande',
        '5 years',
        'English, Kannada, Hindi, Marathi',
        '+91 90000 22003 (Demo)',
        1400.00
    UNION ALL
    SELECT
        'Karthik Gowda',
        '7 years',
        'Kannada, English, Telugu',
        '+91 90000 22004 (Demo)',
        1300.00
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM guides LIMIT 1);
