
🎵 Music Store Data Analysis (SQL Server)
📌 Project Overview
This project performs an end-to-end data analysis on a digital music store database using MS SQL Server. The analysis addresses key business questions around customer purchasing behavior, regional sales performance, artist popularity, and genre metrics to assist in strategic decisions such as promotional event planning and inventory optimization.

🛠️ Database Schema & Tech Stack
Database Engine: MS SQL Server (Transact-SQL)

Dataset:Music Store Database (11 Relational Tables)

SQL Concepts Applied: Multi-table JOINs, Aggregations (SUM, COUNT, AVG), Subqueries, Common Table Expressions (CTEs), and Window Functions (DENSE_RANK() OVER (PARTITION BY ...)).

🔍 Key Business Questions Solved
1. High-Value Customer & Artist Revenue
Customer Spend per Artist: Calculates the total amount spent by each customer on individual artists.

Top Spender Identification: Identifies highest-spending customers overall and per country to analyze customer lifetime value (CLV).

2. Regional Sales & Event Planning
Best Revenue City: Identifies the city generating the highest total invoice revenue to target for music festival promotions.

Country-Level Invoice Trends: Ranks countries based on total invoice counts.

3. Market Segmentation & Popularity
Most Popular Genre per Country: Ranks music genres by total purchase volume for each country using DENSE_RANK() and PARTITION BY, handling ties dynamically.

Top Rock Artists: Identifies top 10 rock bands based on total track count.

Track Length Analysis: Identifies tracks with above-average duration.

🚀 SQL Solutions Summary
SQL
-- Example: Finding the most popular music genre for each country (handling ties)
WITH GenrePurchasesByCountry AS (
    SELECT 
        i.billing_country AS country,
        g.name AS genre_name,
        SUM(il.quantity) AS total_purchases,
        DENSE_RANK() OVER (
            PARTITION BY i.billing_country 
            ORDER BY SUM(il.quantity) DESC
        ) AS rank_num
    FROM 
        invoice i
    JOIN invoice_line il ON i.invoice_id = il.invoice_id
    JOIN track t ON il.track_id = t.track_id
    JOIN genre g ON t.genre_id = g.genre_id
    GROUP BY 
        i.billing_country, g.genre_id, g.name
)
SELECT 
    country,
    genre_name,
    total_purchases
FROM 
    GenrePurchasesByCountry
WHERE 
    rank_num = 1
ORDER BY 
    country ASC, total_purchases DESC;
