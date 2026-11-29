# Chinook SQL Project

A personal learning project exploring the Chinook sample database with SQL — covering joins, aggregations, subqueries, and window functions to answer real-world business questions about music sales, customers, and artists. Built as part of my journey to strengthen my SQL skills.

## About Chinook

Chinook is a sample database representing a digital music store, modeled after an iTunes-style data structure. It includes tables for artists, albums, tracks, genres, invoices, customers, and employees, making it a popular dataset for practicing SQL.

## What's in This Project

- `/queries` – SQL scripts organized by topic (e.g., sales analysis, customer behavior, catalog insights)
- `/results` – Sample query outputs and/or screenshots
- `chinook.db` (or `.sql` schema file) – The database used for this project

## Key Questions Explored

- Who are the top-spending customers, and which countries generate the most revenue?
- Which genres and artists sell the most tracks?
- How does monthly/yearly revenue trend over time?
- Which employees have the highest total sales?
- What's the average invoice value by country or customer segment?

## Tools Used

- MySQL
- MySQL Workbench

## How to Run

1. Clone this repository
2. Import the Chinook schema/data into your MySQL server
3. Open MySQL Workbench (or your client of choice) and connect to the database
4. Run the scripts in `/queries` to reproduce the analysis

## Key Takeaways

- **Rock dominates USA revenue at 53.4%** — more than all other genres combined — with Alternative & Punk (12.4%) and Metal (11.8%) as the only other double-digit performers, meaning the top 3 genres account for over 77% of USA sales.
- **Rock's dominance holds globally, not just domestically** — it's the #1 genre in 22 of 23 non-USA countries, supporting a consistent rather than localized genre strategy across markets.
- **Customer value is driven by order frequency, not basket size** — long-term customers (57 of 59) place ~50% more orders and spend ~55% more than newer customers, while basket size per order stays nearly identical (7.84 vs. 7.61 tracks).
- **Churn is concentrated in specific markets, not spend behavior** — the active-vs-churned spend gap is small ($81.18 vs. $77.53), but Germany (75%) and Brazil (60%) show meaningfully higher churn than the USA (23.1%) and Canada (12.5%), making geography the clearer risk signal.
- **Genre cross-sell pairs reinforce the Rock-led strategy** — Metal+Rock (268 invoices) and Alternative & Punk+Rock (202 invoices) are the strongest co-purchase pairs, suggesting Rock-anchored bundles are the lowest-risk merchandising move.

---

**Author:** Rupesh023
**Contact:** *(kumarrupesh230299@gmail.com)*
