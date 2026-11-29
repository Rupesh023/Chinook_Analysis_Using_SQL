/* =====================================================================
   CHINOOK MUSIC STORE — STUDENT ANSWER TEMPLATE
   ===================================================================== */

 USE chinook;


/* =====================================================================
   OBJECTIVE QUESTIONS
   ===================================================================== */

-- O1.
-- Does any table have missing values or duplicates? If yes how would you
-- handle it ?

SELECT customer_id, COUNT(*) AS cnt
FROM customer
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT
  SUM(CASE WHEN company IS NULL THEN 1 ELSE 0 END)     AS null_company,
  SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END)       AS null_state,
  SUM(CASE WHEN postal_code IS NULL THEN 1 ELSE 0 END) AS null_postal_code,
  SUM(CASE WHEN phone IS NULL THEN 1 ELSE 0 END)       AS null_phone,
  SUM(CASE WHEN fax IS NULL THEN 1 ELSE 0 END)         AS null_fax
FROM customer;


SELECT
  SUM(CASE WHEN composer IS NULL THEN 1 ELSE 0 END)  AS null_composer,
  SUM(CASE WHEN album_id IS NULL THEN 1 ELSE 0 END)  AS null_album_id,
  SUM(CASE WHEN genre_id IS NULL THEN 1 ELSE 0 END)  AS null_genre_id
FROM track;

-- O2.
-- Find the top-selling tracks and top artist in the USA and identify their
-- most famous genres.
SELECT
  t.name  AS track_name,
  ar.name AS artist_name,
  g.name  AS genre_name,
  ROUND(SUM(il.unit_price * il.quantity), 2) AS revenue,
  SUM(il.quantity) AS units_sold
FROM invoice_line il
JOIN invoice i      ON i.invoice_id = il.invoice_id
JOIN track t        ON t.track_id = il.track_id
LEFT JOIN album al  ON al.album_id = t.album_id
LEFT JOIN artist ar ON ar.artist_id = al.artist_id
LEFT JOIN genre g   ON g.genre_id = t.genre_id
WHERE i.billing_country = 'USA'
GROUP BY t.track_id, t.name, ar.name, g.name
ORDER BY revenue DESC, units_sold DESC
LIMIT 5;

SELECT
  ar.name AS artist_name,
  ROUND(SUM(il.unit_price * il.quantity), 2) AS revenue,
  SUM(il.quantity) AS units_sold
FROM invoice_line il
JOIN invoice i      ON i.invoice_id = il.invoice_id
JOIN track t        ON t.track_id = il.track_id
LEFT JOIN album al  ON al.album_id = t.album_id
LEFT JOIN artist ar ON ar.artist_id = al.artist_id
WHERE i.billing_country = 'USA'
GROUP BY ar.artist_id, ar.name
ORDER BY revenue DESC, units_sold DESC
LIMIT 5;

-- O3.
-- What is the customer demographic breakdown (age, gender, location) of
-- Chinook's customer base?

SELECT country, state, city, COUNT(*) AS customer_count
FROM customer
GROUP BY country, state, city
ORDER BY country, state, city;

SELECT country, COUNT(*) AS customer_count
FROM customer
GROUP BY country
ORDER BY customer_count DESC;

-- O4.
-- Calculate the total revenue and number of invoices for each country, state,
-- and city:

SELECT
  i.billing_country AS country,
  i.billing_state   AS state,
  i.billing_city    AS city,
  COUNT(DISTINCT i.invoice_id) AS num_invoices,
  ROUND(SUM(il.unit_price * il.quantity), 2) AS total_revenue
FROM invoice i
JOIN invoice_line il ON il.invoice_id = i.invoice_id
GROUP BY i.billing_country, i.billing_state, i.billing_city
ORDER BY country, state, city;

-- O5.
-- Find the top 5 customers by total revenue in each country
WITH cust_rev AS (
  SELECT
    c.customer_id,
    c.country,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    ROUND(SUM(il.unit_price * il.quantity), 2) AS total_revenue
  FROM customer c
  JOIN invoice i      ON i.customer_id = c.customer_id
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY c.customer_id, c.country, c.first_name, c.last_name
),
ranked AS (
  SELECT
    country,
    customer_name,
    total_revenue,
    ROW_NUMBER() OVER (PARTITION BY country ORDER BY total_revenue DESC, customer_name) AS rnk
  FROM cust_rev
)
SELECT country, customer_name, total_revenue, rnk
FROM ranked
WHERE rnk <= 5
ORDER BY country;

-- O6.
-- Identify the top-selling track for each customer

WITH cust_track AS (
  SELECT
    i.customer_id,
    t.track_id,
    t.name AS track_name,
    SUM(il.quantity) AS units
  FROM invoice_line il
  JOIN invoice i ON i.invoice_id = il.invoice_id
  JOIN track t   ON t.track_id = il.track_id
  GROUP BY i.customer_id, t.track_id, t.name
),
ranked AS (
  SELECT
    customer_id, track_name, units,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY units DESC, track_id) AS rn
  FROM cust_track
)
SELECT customer_id, track_name, units
FROM ranked
WHERE rn = 1
ORDER BY customer_id;

-- O7.
-- Are there any patterns or trends in customer purchasing behavior (e.g.,
-- frequency of purchases, preferred payment methods, average order value)?

WITH inv_rev AS (
  SELECT i.invoice_id, i.customer_id,
         SUM(il.unit_price * il.quantity) AS inv_rev,
         SUM(il.quantity) AS inv_tracks
  FROM invoice i
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY i.invoice_id, i.customer_id
)
SELECT
  ROUND(AVG(inv_rev), 2) AS avg_order_value,
  ROUND((SELECT COUNT(*) FROM invoice) / (SELECT COUNT(*) FROM customer), 2) AS avg_invoices_per_customer,
  ROUND(AVG(inv_tracks), 2) AS avg_tracks_per_invoice
FROM inv_rev;

WITH inv_rev AS (
  SELECT i.invoice_id, i.customer_id, i.invoice_date,
         SUM(il.unit_price * il.quantity) AS inv_rev
  FROM invoice i
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY i.invoice_id, i.customer_id, i.invoice_date
)
SELECT
  c.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  COUNT(ir.invoice_id) AS num_orders,
  ROUND(AVG(ir.inv_rev), 2) AS avg_order_value,
  ROUND(SUM(ir.inv_rev), 2) AS total_spend,
  DATEDIFF(MAX(ir.invoice_date), MIN(ir.invoice_date)) AS tenure_days
FROM customer c
JOIN inv_rev ir ON ir.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY c.customer_id;

-- O8.
-- What is the customer churn rate?

WITH last_purchase AS (
  SELECT c.customer_id, MAX(i.invoice_date) AS last_date
  FROM customer c
  LEFT JOIN invoice i ON i.customer_id = c.customer_id
  GROUP BY c.customer_id
),
ref AS (SELECT MAX(invoice_date) AS ref_date FROM invoice)
SELECT
  (SELECT COUNT(*) FROM customer) AS total_customers,
  (SELECT COUNT(*) FROM last_purchase lp, ref
   WHERE lp.last_date IS NULL
      OR lp.last_date < DATE_SUB(ref.ref_date, INTERVAL 3 MONTH)) AS churned_customers,
  ROUND(
    (SELECT COUNT(*) FROM last_purchase lp, ref
     WHERE lp.last_date IS NULL
        OR lp.last_date < DATE_SUB(ref.ref_date, INTERVAL 3 MONTH)) * 100.0
    / (SELECT COUNT(*) FROM customer), 2
  ) AS churn_rate_pct;

-- O9.
-- Calculate the percentage of total sales contributed by each genre in the
-- USA and identify the best-selling genres and artists.

WITH usa_genre AS (
  SELECT g.name AS genre, SUM(il.unit_price * il.quantity) AS genre_revenue
  FROM invoice_line il
  JOIN invoice i    ON i.invoice_id = il.invoice_id
  JOIN track t      ON t.track_id = il.track_id
  LEFT JOIN genre g ON g.genre_id = t.genre_id
  WHERE i.billing_country = 'USA'
  GROUP BY g.name
),
tot AS (SELECT SUM(genre_revenue) AS total_rev FROM usa_genre)
SELECT
  genre,
  ROUND(genre_revenue, 2) AS genre_revenue,
  ROUND(genre_revenue * 100.0 / tot.total_rev, 2) AS pct_of_usa_sales
FROM usa_genre, tot
ORDER BY genre_revenue DESC;

-- O10.
-- Find customers who have purchased tracks from at least 3 different genres
SELECT
  c.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  COUNT(DISTINCT t.genre_id) AS distinct_genres
FROM customer c
JOIN invoice i       ON i.customer_id = c.customer_id
JOIN invoice_line il ON il.invoice_id = i.invoice_id
JOIN track t          ON t.track_id = il.track_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(DISTINCT t.genre_id) >= 3
ORDER BY c.customer_id;

-- O11.
-- Rank genres based on their sales performance in the USA
WITH usa_genre AS (
  SELECT g.name AS genre, SUM(il.unit_price * il.quantity) AS revenue
  FROM invoice_line il
  JOIN invoice i    ON i.invoice_id = il.invoice_id
  JOIN track t      ON t.track_id = il.track_id
  LEFT JOIN genre g ON g.genre_id = t.genre_id
  WHERE i.billing_country = 'USA'
  GROUP BY g.name
)
SELECT
  genre,
  ROUND(revenue, 2) AS revenue,
  RANK() OVER (ORDER BY revenue DESC) AS sales_rank
FROM usa_genre
ORDER BY sales_rank;

-- O12.
-- Identify customers who have not made a purchase in the last 3 months

WITH last_purchase AS (
  SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.country,
    MAX(i.invoice_date) AS last_purchase_date
  FROM customer c
  JOIN invoice i ON i.customer_id = c.customer_id
  GROUP BY c.customer_id, c.first_name, c.last_name, c.country
),
ref AS (SELECT MAX(invoice_date) AS ref_date FROM invoice)
SELECT lp.customer_id, lp.customer_name, lp.country, lp.last_purchase_date
FROM last_purchase lp, ref
WHERE lp.last_purchase_date < DATE_SUB(ref.ref_date, INTERVAL 3 MONTH)
ORDER BY lp.last_purchase_date;


/* =====================================================================
   SUBJECTIVE QUESTIONS
   ===================================================================== */

-- S1.
-- Recommend the three albums from the new record label that should be
-- prioritised for advertising and promotion in the USA based on genre
-- sales analysis.
SELECT
  g.name   AS top_genre,
  ROUND(SUM(il.unit_price * il.quantity), 2) AS album_revenue
FROM invoice_line il
JOIN invoice i    ON i.invoice_id = il.invoice_id
JOIN track t      ON t.track_id = il.track_id
JOIN album al     ON al.album_id = t.album_id
JOIN artist ar    ON ar.artist_id = al.artist_id
LEFT JOIN genre g ON g.genre_id = t.genre_id
WHERE i.billing_country = 'USA'
GROUP BY 
g.name
ORDER BY album_revenue DESC;

-- S2.
-- Determine the top-selling genres in countries other than the USA and
-- identify any commonalities or differences.
SELECT g.name AS genre, ROUND(SUM(il.unit_price * il.quantity), 2) AS revenue
FROM invoice_line il
JOIN invoice i    ON i.invoice_id = il.invoice_id
JOIN track t      ON t.track_id = il.track_id
LEFT JOIN genre g ON g.genre_id = t.genre_id
WHERE i.billing_country <> 'USA'
GROUP BY g.name
ORDER BY revenue DESC
LIMIT 10;

-- S3.
-- Customer Purchasing Behavior Analysis: How do the purchasing habits
-- (frequency, basket size, spending amount) of long-term customers differ
-- from those of new customers? What insights can these patterns provide
-- about customer loyalty and retention strategies?
WITH cust_agg AS (
  SELECT
    c.customer_id,
    DATEDIFF('2020-12-30', MIN(i.invoice_date)) AS days_since_first,
    COUNT(DISTINCT i.invoice_id) AS num_orders,
    SUM(il.quantity) AS total_tracks,
    SUM(il.unit_price * il.quantity) AS total_spend
  FROM customer c
  JOIN invoice i       ON i.customer_id = c.customer_id
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY c.customer_id
)
SELECT
  CASE WHEN days_since_first >= 1095 THEN 'Long-term (3+ yrs)' ELSE 'Newer (<3 yrs)' END AS segment,
  COUNT(*) AS num_customers,
  ROUND(AVG(num_orders), 2) AS avg_orders,
  ROUND(AVG(total_tracks / num_orders), 2) AS avg_basket_size,
  ROUND(AVG(total_spend), 2) AS avg_total_spend
FROM cust_agg
GROUP BY segment;

-- S4.
-- Product Affinity Analysis: Which music genres, artists, or albums are
-- frequently purchased together by customers? How can this information
-- guide product recommendations and cross-selling initiatives?
WITH inv_genre AS (
  SELECT DISTINCT i.invoice_id, g.name AS genre
  FROM invoice_line il
  JOIN invoice i    ON i.invoice_id = il.invoice_id
  JOIN track t      ON t.track_id = il.track_id
  LEFT JOIN genre g ON g.genre_id = t.genre_id
)
SELECT a.genre AS genre_a, b.genre AS genre_b, COUNT(*) AS co_purchase_count
FROM inv_genre a
JOIN inv_genre b ON a.invoice_id = b.invoice_id AND a.genre < b.genre
GROUP BY a.genre, b.genre
ORDER BY co_purchase_count DESC
LIMIT 10;

-- S5.
-- Regional Market Analysis: Do customer purchasing behaviors and churn rates
-- vary across different geographic regions or store locations? How might
-- these correlate with local demographic or economic factors?
WITH last_purchase AS (
  SELECT c.customer_id, c.country, MAX(i.invoice_date) AS last_date
  FROM customer c
  JOIN invoice i ON i.customer_id = c.customer_id
  GROUP BY c.customer_id, c.country
),
ref AS (SELECT MAX(invoice_date) AS ref_date FROM invoice)
SELECT
  lp.country,
  COUNT(*) AS num_customers,
  SUM(CASE WHEN lp.last_date < DATE_SUB(ref.ref_date, INTERVAL 3 MONTH) THEN 1 ELSE 0 END) AS churned,
  ROUND(SUM(CASE WHEN lp.last_date < DATE_SUB(ref.ref_date, INTERVAL 3 MONTH) THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS churn_rate_pct
FROM last_purchase lp, ref
GROUP BY lp.country
ORDER BY churn_rate_pct DESC;

-- S6.
-- Customer Risk Profiling: Based on customer profiles (age, gender, location,
-- purchase history), which customer segments are more likely to churn or
-- pose a higher risk of reduced spending? What factors contribute to this
-- risk?
WITH cust_agg AS (
  SELECT
    c.customer_id,
    DATEDIFF('2020-12-30', MAX(i.invoice_date)) AS recency_days,
    SUM(il.unit_price * il.quantity) AS total_spend,
    COUNT(DISTINCT i.invoice_id) AS num_orders
  FROM customer c
  JOIN invoice i       ON i.customer_id = c.customer_id
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY c.customer_id
)
SELECT
  CASE WHEN recency_days >= 90 THEN 'Inactive 3+ months' ELSE 'Active' END AS segment,
  COUNT(*) AS no_of_customer,
  ROUND(AVG(total_spend), 2) AS avg_spend,
  ROUND(AVG(num_orders), 2) AS avg_orders
FROM cust_agg
GROUP BY segment;

-- S7.
-- Customer Lifetime Value Modeling: How can you leverage customer data
-- (tenure, purchase history, engagement) to predict the lifetime value of
-- different customer segments? This could inform targeted marketing and
-- loyalty program strategies. Can you observe any common characteristics
-- or purchase patterns among customers who have stopped purchasing?

WITH inv_rev AS (
  SELECT i.invoice_id, i.customer_id, i.invoice_date,
         SUM(il.unit_price * il.quantity) AS inv_rev
  FROM invoice i
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY i.invoice_id, i.customer_id, i.invoice_date
)
SELECT
  c.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  COUNT(ir.invoice_id) AS num_orders,
  ROUND(SUM(ir.inv_rev), 2) AS historical_clv,
  DATEDIFF(MAX(ir.invoice_date), MIN(ir.invoice_date)) AS tenure_days,
  ROUND(SUM(ir.inv_rev) / NULLIF(DATEDIFF(MAX(ir.invoice_date), MIN(ir.invoice_date)), 0) * 365, 2) AS spend_rate_per_year
FROM customer c
JOIN inv_rev ir ON ir.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY historical_clv DESC;

-- S8.
-- If data on promotional campaigns (discounts, events, email marketing) is
-- available, how could you measure their impact on customer acquisition,
-- retention, and overall sales?


-- Approach:
-- •	Specified exactly what schema additions would close the gap, and outlined the before/after and cohort-comparison methodology that would apply once that data exists, rather than fabricating numbers.
-- Recommendations:
-- •	Add a campaign table plus a campaign_id (or touch-log) link from invoice/customer before attempting any campaign-effectiveness analysis.
-- •	Add customer.created_at to support acquisition-lift measurement alongside the retention/sales measurement already possible with existing invoice data.
-- •	
-- What would be needed, and how it would be measured if it existed:
-- •	A campaign table (campaign_id, name, channel, start_date, end_date, discount_pct or similar) and a way to link invoices/customers to the campaign that influenced them (e.g. a campaign_id on invoice, or a separate campaign_touch table with timestamps).
-- •	Acquisition impact: compare new-customer signup dates (requires a customer.created_at column, also currently missing) against campaign windows — a spike in new customers during/after a campaign period is evidence of acquisition lift.
-- •	Retention impact: a before/after comparison of churn rate (as computed in Q8/Sub-Q5) for the cohort exposed to a campaign vs. a control cohort not exposed, ideally via a proper A/B test rather than observational comparison.
-- •	Sales impact: compare average order value and purchase frequency (as computed in Q7) in the campaign window vs. a matched prior period, attributing the delta to the campaign while controlling for seasonality.


-- S9.
-- How would you approach this problem, if the objective and subjective
-- questions weren't given?


-- Without a predefined question list, the approach would follow a standard exploratory-to-actionable analytics workflow:
-- 1.	Profile the schema and data quality first: table relationships, row counts, NULL rates, duplicate checks (just like Q-1) - before writing any analytical query, to know what's trustworthy.
-- 2.	Establish core business metrics: total revenue, revenue trend over time, customer count, and average order value - as a baseline (just like Q-7 (a).
-- 3.	Segment the base - by geography, by recency/frequency/monetary value, by genre preference - to find where value and risk concentrate (Q3-Q6, Q9-Q11).
-- 4.	Look for actionable patterns — churn signals, product affinity, top performers — that map directly to a business decision (promote genre x, re-engage segment y) rather than analysis for its own sake (Q8, Q10, Sub-Q1, Sub-Q4).
-- 5.	Be explicit about what the data can't answer — age/gender/campaigns/store-location in this case - rather than fabricating conclusions, and recommend what additional data collection would close those gaps.
-- 6.	Validate every result against the actual data (as done throughout this document - every query here was executed and its row count verified, not just checked for syntax).
-- In short: 
-- schema - data-quality - baseline metrics - segmentation - actionable insight - honest scoping of limitations  which is the same structure this document ultimately follows, even though the task sheet specified the exact questions.

-- Approach:
-- •	Reasoned through what a standard exploratory-to-actionable analytics workflow looks like with no predefined question list.
-- Key Insights:
-- •	Schema and data-quality profiling (Q1-style checks) has to come first - every later number's trustworthiness depends on it.
-- •	Segmentation (geography, recency/frequency/monetary, genre) is what turns raw aggregates into something a business can actually act on.
-- Recommendations:
-- •	Always validate query output against actual execution (row counts, spot-checked values) as I did for every query in this document.
-- •	Lead with a baseline (overall revenue, customer count, average order value) before diving into segments, so segment-level findings have a reference point.



-- S10.
-- How can you alter the "Albums" table to add a new column named
-- "ReleaseYear" of type INTEGER to store the release year of each album?
ALTER TABLE album
ADD COLUMN release_year INT;

-- S11.
-- Chinook is interested in understanding the purchasing behavior of customers
-- based on their geographical location. They want to know the average
-- total amount spent by customers from each country, along with the number
-- of customers and the average number of tracks purchased per customer.
-- Write an SQL query to provide this information.
WITH cust_agg AS (
  SELECT
    c.customer_id,
    c.country,
    SUM(il.unit_price * il.quantity) AS cust_spend,
    SUM(il.quantity) AS cust_tracks
  FROM customer c
  JOIN invoice i       ON i.customer_id = c.customer_id
  JOIN invoice_line il ON il.invoice_id = i.invoice_id
  GROUP BY c.customer_id, c.country
)
SELECT
  country,
  COUNT(DISTINCT customer_id) AS num_customers,
  ROUND(AVG(cust_spend), 2) AS avg_total_spend_per_customer,
  ROUND(AVG(cust_tracks), 2) AS avg_tracks_purchased_per_customer
FROM cust_agg
GROUP BY country
ORDER BY avg_total_spend_per_customer DESC;

/* ===================================== END OF FILE ===================================== */
