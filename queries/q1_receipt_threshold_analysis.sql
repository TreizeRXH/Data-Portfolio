--summary violations
SELECT violation, COUNT(*) AS txn_count, SUM(usd_amount) AS total_usd
FROM dbo.vw_DQ_Q1_2025
GROUP BY violation
ORDER BY txn_count DESC;


--posted Q1 totals
SELECT COUNT(*) AS q1_posted_total
FROM dbo.Transactions
WHERE status = 'Posted'
  AND posted_date >= '2025-01-01' AND posted_date < '2025-04-01';

--results from created view
--select * from vw_DQ_Q1_2025

--category review (for email to fake dana)
SELECT mc.parent_category,
       COUNT(*)                                   AS txns,
       SUM(t.usd_amount)                          AS total_usd,
       CAST(AVG(t.usd_amount) AS DECIMAL(18,2))   AS avg_usd_spent
FROM dbo.Transactions t
JOIN dbo.MerchantCategory mc ON t.mcc_code = mc.mcc_code
WHERE t.status = 'Posted'
  AND t.posted_date >= '2025-01-01' AND t.posted_date < '2025-04-01'
GROUP BY mc.parent_category
ORDER BY txns DESC;