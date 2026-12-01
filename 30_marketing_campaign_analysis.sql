# Day 30 — Marketing Campaign Performance Analysis
# Date: 01 December 2026
# Database: operator_practice
# Tools: MySQL

USE operator_practice;

-- ======================================================
-- 1. CREATE TABLE
-- ======================================================

CREATE TABLE IF NOT EXISTS marketing_campaigns (
    campaign_id INT PRIMARY KEY,
    campaign_name VARCHAR(100),
    marketing_channel VARCHAR(50),
    campaign_date DATE,
    ad_spend DECIMAL(10,2),
    impressions INT,
    clicks INT,
    conversions INT,
    revenue DECIMAL(10,2)
);

-- ======================================================
-- 2. INSERT SAMPLE DATA
-- ======================================================

INSERT INTO marketing_campaigns VALUES
(1, 'Diwali Sale', 'Instagram', '2026-11-01', 5000, 50000, 2500, 150, 30000),
(2, 'Winter Sale', 'Google Ads', '2026-11-02', 8000, 70000, 3500, 210, 42000),
(3, 'Festive Offer', 'Facebook', '2026-11-03', 4000, 40000, 1800, 90, 18000),
(4, 'New Customer Offer', 'Instagram', '2026-11-04', 6000, 60000, 3000, 240, 48000),
(5, 'Brand Awareness', 'YouTube', '2026-11-05', 10000, 100000, 2000, 80, 16000),
(6, 'Flash Sale', 'Google Ads', '2026-11-06', 7000, 80000, 4000, 300, 60000),
(7, 'Weekend Deal', 'Facebook', '2026-11-07', 3500, 35000, 1750, 100, 20000),
(8, 'Product Launch', 'Instagram', '2026-11-08', 9000, 90000, 4500, 270, 54000),
(9, 'Holiday Campaign', 'YouTube', '2026-11-09', 12000, 120000, 2400, 120, 24000),
(10, 'Mega Discount', 'Google Ads', '2026-11-10', 5000, 50000, 3000, 240, 48000),
(11, 'Referral Campaign', 'Facebook', '2026-11-11', 3000, 30000, 1500, 120, 24000),
(12, 'Retargeting Ads', 'Instagram', '2026-11-12', 4000, 40000, 2200, 180, 36000)

ON DUPLICATE KEY UPDATE
campaign_name = VALUES(campaign_name),
marketing_channel = VALUES(marketing_channel),
campaign_date = VALUES(campaign_date),
ad_spend = VALUES(ad_spend),
impressions = VALUES(impressions),
clicks = VALUES(clicks),
conversions = VALUES(conversions),
revenue = VALUES(revenue);

-- ======================================================
-- 3. BASIC EXPLORATION
-- ======================================================

-- Q1: Display all campaigns
SELECT *
FROM marketing_campaigns;

-- Q2: Total campaigns
SELECT COUNT(*) AS total_campaigns
FROM marketing_campaigns;

-- Q3: Total advertising spend
SELECT SUM(ad_spend) AS total_ad_spend
FROM marketing_campaigns;

-- Q4: Total revenue generated
SELECT SUM(revenue) AS total_revenue
FROM marketing_campaigns;

-- Q5: Total conversions
SELECT SUM(conversions) AS total_conversions
FROM marketing_campaigns;

-- ======================================================
-- 4. CAMPAIGN PERFORMANCE ANALYSIS
-- ======================================================

-- Q6: Campaign-wise revenue and spending
SELECT campaign_name,
       ad_spend,
       revenue,
       revenue - ad_spend AS profit
FROM marketing_campaigns
ORDER BY profit DESC;

-- Q7: Campaign profit
SELECT campaign_name,
       revenue - ad_spend AS profit
FROM marketing_campaigns
ORDER BY profit DESC;

-- Q8: Campaign ROI percentage
SELECT campaign_name,
       ad_spend,
       revenue,
       ROUND(
           ((revenue - ad_spend) / ad_spend) * 100,
           2
       ) AS roi_percentage
FROM marketing_campaigns
ORDER BY roi_percentage DESC;

-- ======================================================
-- 5. MARKETING KPI ANALYSIS
-- ======================================================

-- Q9: Click Through Rate (CTR)
-- Formula: clicks / impressions * 100

SELECT campaign_name,
       impressions,
       clicks,
       ROUND(clicks * 100.0 / impressions, 2) AS ctr_percentage
FROM marketing_campaigns
ORDER BY ctr_percentage DESC;

-- Q10: Conversion Rate
-- Formula: conversions / clicks * 100

SELECT campaign_name,
       clicks,
       conversions,
       ROUND(conversions * 100.0 / clicks, 2)
       AS conversion_rate
FROM marketing_campaigns
ORDER BY conversion_rate DESC;

-- Q11: Return on Ad Spend (ROAS)
-- Formula: revenue / ad_spend

SELECT campaign_name,
       ad_spend,
       revenue,
       ROUND(revenue / ad_spend, 2) AS roas
FROM marketing_campaigns
ORDER BY roas DESC;

-- ======================================================
-- 6. CHANNEL PERFORMANCE
-- ======================================================

-- Q12: Channel-wise spending and revenue
SELECT marketing_channel,
       SUM(ad_spend) AS total_spend,
       SUM(revenue) AS total_revenue,
       SUM(conversions) AS total_conversions
FROM marketing_campaigns
GROUP BY marketing_channel
ORDER BY total_revenue DESC;

-- Q13: Channel-wise ROI
SELECT marketing_channel,
       SUM(ad_spend) AS total_spend,
       SUM(revenue) AS total_revenue,
       ROUND(
           (SUM(revenue) - SUM(ad_spend))
           / SUM(ad_spend) * 100,
           2
       ) AS roi_percentage
FROM marketing_campaigns
GROUP BY marketing_channel
ORDER BY roi_percentage DESC;

-- Q14: Channels with revenue greater than 50,000
SELECT marketing_channel,
       SUM(revenue) AS total_revenue
FROM marketing_campaigns
GROUP BY marketing_channel
HAVING SUM(revenue) > 50000;

-- ======================================================
-- 7. ADVANCED ANALYSIS
-- ======================================================

-- Q15: Rank campaigns by revenue
SELECT campaign_name,
       revenue,
       RANK() OVER (
           ORDER BY revenue DESC
       ) AS revenue_rank
FROM marketing_campaigns;

-- Q16: CTE campaign performance report
WITH campaign_report AS (
    SELECT campaign_name,
           marketing_channel,
           ad_spend,
           revenue,
           conversions,
           revenue - ad_spend AS profit
    FROM marketing_campaigns
)
SELECT campaign_name,
       marketing_channel,
       ad_spend,
       revenue,
       profit,
       conversions,
       CASE
           WHEN profit > 30000 THEN 'High Performance'
           WHEN profit > 15000 THEN 'Medium Performance'
           ELSE 'Low Performance'
       END AS performance_category
FROM campaign_report
ORDER BY profit DESC;

-- Q17: Overall marketing performance KPIs

SELECT SUM(ad_spend) AS total_spend,
       SUM(revenue) AS total_revenue,
       SUM(conversions) AS total_conversions,
       ROUND(
           SUM(revenue) / SUM(ad_spend),
           2
       ) AS overall_roas,
       ROUND(
           (SUM(revenue) - SUM(ad_spend))
           / SUM(ad_spend) * 100,
           2
       ) AS overall_roi_percentage
FROM marketing_campaigns;

-- ======================================================
-- PROJECT END
-- ======================================================
