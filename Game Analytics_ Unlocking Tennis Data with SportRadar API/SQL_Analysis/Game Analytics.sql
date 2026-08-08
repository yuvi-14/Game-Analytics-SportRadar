#DATABASE
CREATE DATABASE game_analytics_db;
USE game_analytics_db;

#TABLES
/*1. Categories Table*/
CREATE TABLE categories(
	category_id VARCHAR(50) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

/*2.Competitions Table*/
CREATE TABLE competitions(
	competition_id VARCHAR(50) PRIMARY KEY,
    competition_name VARCHAR(100) NOT NULL,
    parent_id VARCHAR(50),
    type VARCHAR(20) NOT NULL,
    gender VARCHAR(10),
    level VARCHAR(100),
    category_id VARCHAR(50), 
    FOREIGN KEY(category_id) REFERENCES categories(category_id)
);

/*3.Complexes Table*/
CREATE TABLE complexes(
	complex_id VARCHAR(50) PRIMARY KEY,
    complex_name VARCHAR(100) NOT NULL
); 

/*4.Venues Table*/
CREATE TABLE venues(
	venue_id VARCHAR(50) PRIMARY KEY,
	venue_name VARCHAR(100) NOT NULL,
    city_id VARCHAR(50) NOT NULL,
    city_name VARCHAR(100) NOT NULL,
    country_name VARCHAR(100) NOT NULL,
    country_code CHAR(3) NOT NULL,
    timezone VARCHAR(100) NOT NULL,
    complex_id VARCHAR(50),
    FOREIGN KEY(complex_id) REFERENCES complexes(complex_id)
);

/*5.Competitors Table*/
CREATE TABLE competitors(
	competitor_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    country_code CHAR(3) NOT NULL,
    abbreviation VARCHAR(10) NOT NULL
);

/*6.Competitor_Rankings Table*/
CREATE TABLE competitor_rankings(
	rank_id INT AUTO_INCREMENT PRIMARY KEY,
    `rank` INT NOT NULL,
    movement INT NOT NULL,
    points INT NOT NULL,
	competitions_played INT NOT NULL,
    competitor_id VARCHAR(50),
	ranking_name VARCHAR(100),
    ranking_year INT,
    ranking_week INT,
    gender VARCHAR(20),
    FOREIGN KEY(competitor_id) REFERENCES competitors(competitor_id)
);
SHOW TABLES;

#Data Validation
/*Data Import Verification*/
SELECT * FROM categories LIMIT 5;
SELECT * FROM competitions LIMIT 5;
SELECT * FROM complexes LIMIT 5;
SELECT * FROM venues LIMIT 5;
SELECT * FROM competitors LIMIT 5;
SELECT * FROM competitor_rankings LIMIT 5;

/*Record Count Validation*/
SELECT COUNT(*) FROM categories;
SELECT COUNT(*) FROM competitions;
SELECT COUNT(*) FROM complexes;
SELECT COUNT(*) FROM venues;
SELECT COUNT(*) FROM competitors;
SELECT COUNT(*) FROM competitor_rankings;

/*NULL Values Check*/
SELECT *
FROM categories
WHERE category_id IS NULL;

/*Duplicate Records Check*/
SELECT category_id, COUNT(*)
FROM categories
GROUP BY category_id
HAVING COUNT(*) > 1;

/*Foreign Key Validation*/
SELECT *
FROM competitions c
LEFT JOIN categories ca
ON c.category_id = ca.category_id
WHERE ca.category_id IS NULL;

#SQL QUERIES
/*1.List all competitions along with their category name*/
SELECT c.competition_name, ca.category_name
FROM competitions c
JOIN categories ca
on c.category_id = ca.category_id;

/*2.Count the number of competitions in each category*/
SELECT category_name, COUNT(*)
FROM categories
GROUP BY category_name;

/*3.Find all competitions of type 'doubles'*/
SELECT competition_name
FROM competitions
WHERE type ='doubles';

/*4.Get competitions that belong to a specific category (e.g., ITF Men)*/
SELECT c.competition_name
FROM competitions c
JOIN categories ca
on c.category_id = ca.category_id
WHERE ca.category_name = 'ITF Men';

/*5. Identify parent competitions and their sub-competitions*/
SELECT
    p.competition_name AS parent_competition,
    c.competition_name AS sub_competition
FROM competitions c
JOIN competitions p
ON c.parent_id = p.competition_id;

/*6. Analyze the distribution of competition types by category*/
SELECT 
	ca.category_name,
    c.type,
    COUNT(*) AS total_competitions
FROM competitions c
JOIN categories ca
ON c.category_id = ca.category_id
GROUP BY ca.category_name, c.type
ORDER BY ca.category_name, total_competitions DESC;

/*7.List all competitions with no parent (top-level competitions)*/
SELECT competition_name
FROM competitions
WHERE parent_id IS NULL;

/*8.List all venues along with their associated complex name*/
SELECT v.venue_name, c.complex_name
FROM venues v
JOIN complexes c
ON v.complex_id = c.complex_id;

/*9.Count the number of venues in each complex*/
SELECT c.complex_name, COUNT(v.venue_id) AS total_venues
FROM venues v
JOIN complexes c
ON v.complex_id = c.complex_id
GROUP BY c.complex_name
ORDER BY total_venues DESC;

/*10.Get details of venues in a specific country (e.g., Chile)*/
SELECT * 
FROM venues
WHERE country_name = 'Chile';

/*11.Identify all venues and their timezones*/
SELECT venue_name, timezone
FROM venues;

/*12.Find complexes that have more than one venue*/
SELECT 
	c.complex_name, 
    COUNT(v.venue_id) AS total_venues
FROM complexes c
JOIN venues v
ON c.complex_id = v.complex_id
GROUP BY c.complex_name
HAVING COUNT(v.venue_id) > 1;

/*13. List venues grouped by country*/
SELECT
    country_name,
    COUNT(venue_id) AS total_venues
FROM venues
GROUP BY country_name
ORDER BY country_name;

/*14.Find all venues for a specific complex (e.g., Nacional)*/
SELECT 
	c.complex_name,
    v.venue_name
FROM complexes c
JOIN venues v
ON c.complex_id = v.complex_id
WHERE c.complex_name = 'Nacional';

/*15.Get all competitors with their rank and points*/
SELECT c.name, cr.`rank`,cr.points
FROM competitors c
JOIN competitor_rankings cr
ON c.competitor_id = cr.competitor_id
ORDER BY cr.`rank`;

/*16.Find competitors ranked in the top 5*/
SELECT c.name, cr.`rank`
FROM competitors c
JOIN competitor_rankings cr
ON c.competitor_id = cr.competitor_id
WHERE cr.`rank` <=5
ORDER BY cr.`rank`;

/*17.List competitors with no rank movement (stable rank)*/
SELECT c.name, cr.`rank`, cr.movement
FROM competitors c
JOIN competitor_rankings cr
ON c.competitor_id = cr.competitor_id
WHERE cr.movement = 0
ORDER BY cr.`rank`;

/*18.Get the total points of competitors from a specific country (e.g., Croatia)*/
SELECT 
	c.name,
    SUM(cr.points) AS total_points
FROM competitors c
JOIN competitor_rankings cr
ON c.competitor_id = cr.competitor_id
WHERE c.country ='Croatia'
GROUP BY c.name
ORDER BY total_points DESC;

/*19.Count the number of competitors per country*/
SELECT 
	country,
    COUNT(competitor_id) AS total_competitors
FROM competitors
GROUP BY country
ORDER BY total_competitors DESC;

/*20.Find competitors with the highest points in the current week*/
SELECT
    c.name,
    cr.points,
    cr.ranking_week
FROM competitors c
JOIN competitor_rankings cr
ON c.competitor_id = cr.competitor_id
WHERE cr.ranking_week = (
    SELECT MAX(ranking_week)
    FROM competitor_rankings
)
AND cr.points = (
    SELECT MAX(points)
    FROM competitor_rankings
    WHERE ranking_week = (
        SELECT MAX(ranking_week)
        FROM competitor_rankings
    )
);