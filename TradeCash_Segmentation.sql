-- Harsh Sharma | Payment behaviour in 2,400 synthetic TradeCash invoices
-- Import history.csv as a table named history, with headers.
-- MySQL 8 or SQLite. Late and Dispute are binary (1 = yes, 0 = no).
-- Late means after the due date. It does not measure days past due or default.
-- Count rows and unique invoices first. Both should be 2,400.
SELECT COUNT(*) AS records, COUNT(DISTINCT Invoice) AS invoices,
       SUM(CASE WHEN Late IN (0,1) AND Dispute IN (0,1) THEN 0 ELSE 1 END) AS invalid_flags
FROM history;

-- Compare the share of invoices paid late in each segment, by count.
SELECT Dispute, COUNT(*) AS invoices, SUM(Late) AS late_invoices,
       ROUND(100.0 * SUM(Late) / COUNT(*), 1) AS late_pct
FROM history
GROUP BY Dispute
ORDER BY Dispute;

-- Compare each segment with the previous observed month. A rate increase
-- is measured in percentage points. Check sample sizes before interpreting.
WITH monthly AS (
  SELECT SUBSTR(Due,1,7) AS due_month, Dispute, COUNT(*) AS invoices,
         100.0 * AVG(Late) AS late_pct
  FROM history
  GROUP BY SUBSTR(Due,1,7), Dispute
), trends AS (
  SELECT monthly.*, LAG(late_pct) OVER
    (PARTITION BY Dispute ORDER BY due_month) AS prior_pct
  FROM monthly
)
SELECT due_month, Dispute, invoices, ROUND(late_pct,1) AS late_pct,
       ROUND(late_pct - prior_pct,1) AS change_pp
FROM trends ORDER BY due_month, Dispute;
-- A due-month trend is not an origination-vintage analysis. These are
-- invoices rather than consumer credit accounts. Association is not causal.
