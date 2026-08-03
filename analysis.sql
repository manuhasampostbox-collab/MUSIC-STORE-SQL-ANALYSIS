-- =====================================================================
-- Music Store Sales & Catalog Analysis
-- Dataset: Chinook-style digital music store (customers, invoices,
-- tracks, albums, artists, genres, employees)
-- Author's own queries, written and verified against the loaded
-- SQLite database in this repo.
-- =====================================================================

-- Q1. Top 10 best-selling tracks by total revenue
SELECT t.name AS track_name,
       ar.name AS artist_name,
       ROUND(SUM(il.unit_price * il.quantity), 2) AS revenue,
       SUM(il.quantity) AS units_sold
FROM invoice_line il
JOIN track t  ON t.track_id = il.track_id
JOIN album al ON al.album_id = t.album_id
JOIN artist ar ON ar.artist_id = al.artist_id
GROUP BY t.track_id
ORDER BY revenue DESC
LIMIT 10;

-- Q2. Revenue and order count by country, ranked
SELECT billing_country AS country,
       COUNT(DISTINCT invoice_id) AS orders,
       ROUND(SUM(total), 2) AS revenue,
       ROUND(SUM(total) * 1.0 / COUNT(DISTINCT invoice_id), 2) AS avg_order_value
FROM invoice
GROUP BY billing_country
ORDER BY revenue DESC;

-- Q3. Top 5 genres by revenue, with % share of total revenue
SELECT g.name AS genre,
       ROUND(SUM(il.unit_price * il.quantity), 2) AS revenue,
       ROUND(100.0 * SUM(il.unit_price * il.quantity) /
             (SELECT SUM(unit_price * quantity) FROM invoice_line), 2) AS pct_of_total_revenue
FROM invoice_line il
JOIN track t ON t.track_id = il.track_id
JOIN genre g ON g.genre_id = t.genre_id
GROUP BY g.genre_id
ORDER BY revenue DESC
LIMIT 5;

-- Q4. Monthly revenue trend (year-month) across the whole dataset
SELECT strftime('%Y-%m', invoice_date) AS year_month,
       ROUND(SUM(total), 2) AS revenue,
       COUNT(*) AS orders
FROM invoice
GROUP BY year_month
ORDER BY year_month;

-- Q5. Customer segmentation: total spend per customer, ranked into
-- quartile-style buckets using SQLite's NTILE-equivalent (window function)
SELECT customer_id,
       ROUND(total_spend, 2) AS total_spend,
       NTILE(4) OVER (ORDER BY total_spend DESC) AS spend_quartile
FROM (
    SELECT c.customer_id, SUM(i.total) AS total_spend
    FROM customer c
    JOIN invoice i ON i.customer_id = c.customer_id
    GROUP BY c.customer_id
) t
ORDER BY total_spend DESC
LIMIT 15;

-- Q6. Top-earning sales support employee, by total revenue of the
-- customers they support (join through customer -> invoice)
SELECT e.employee_id,
       e.first_name || ' ' || e.last_name AS employee_name,
       e.title,
       ROUND(SUM(i.total), 2) AS revenue_supported
FROM employee e
JOIN customer c ON c.support_rep_id = e.employee_id
JOIN invoice i ON i.customer_id = c.customer_id
GROUP BY e.employee_id
ORDER BY revenue_supported DESC;

-- Q7. Average track length (minutes) and revenue per genre, to see if
-- longer tracks correlate with higher per-track revenue
SELECT g.name AS genre,
       ROUND(AVG(t.milliseconds) / 60000.0, 2) AS avg_length_minutes,
       ROUND(AVG(il.unit_price * il.quantity), 2) AS avg_revenue_per_sale
FROM track t
JOIN genre g ON g.genre_id = t.genre_id
JOIN invoice_line il ON il.track_id = t.track_id
GROUP BY g.genre_id
ORDER BY avg_revenue_per_sale DESC
LIMIT 10;

-- Q8. Customers who have not purchased in the most recent 2 calendar
-- years present in the dataset (simple churn-risk flag)
WITH last_purchase AS (
    SELECT customer_id, MAX(invoice_date) AS last_date
    FROM invoice
    GROUP BY customer_id
),
max_date AS (
    SELECT MAX(invoice_date) AS overall_max FROM invoice
)
SELECT lp.customer_id, lp.last_date
FROM last_purchase lp, max_date md
WHERE lp.last_date < date(md.overall_max, '-2 years')
ORDER BY lp.last_date;

-- Q9. Playlist composition: number of distinct genres represented in
-- each playlist (variety score)
SELECT p.name AS playlist_name,
       COUNT(DISTINCT t.genre_id) AS distinct_genres,
       COUNT(*) AS total_tracks
FROM playlist p
JOIN playlist_track pt ON pt.playlist_id = p.playlist_id
JOIN track t ON t.track_id = pt.track_id
GROUP BY p.playlist_id
ORDER BY distinct_genres DESC;

-- Q10. Running cumulative revenue over time (month by month),
-- useful for a growth-trend chart
SELECT year_month,
       revenue,
       SUM(revenue) OVER (ORDER BY year_month) AS cumulative_revenue
FROM (
    SELECT strftime('%Y-%m', invoice_date) AS year_month,
           SUM(total) AS revenue
    FROM invoice
    GROUP BY year_month
) monthly
ORDER BY year_month;
