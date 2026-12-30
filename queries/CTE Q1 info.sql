
--initial check
--select * from dbo.vw_DQ_Q1_2025


--use to get total counts per company for all missing receipts
with thresholds as ( 
SELECT 0 AS threshold_usd, COUNT(*) AS txn_count, SUM(usd_amount) AS total_usd, violation, company_name
FROM dbo.vw_DQ_Q1_2025
WHERE violation = 'Missing Receipts'
group by company_name, violation

UNION ALL

SELECT 75, COUNT(*), SUM(usd_amount), violation, company_name
FROM dbo.vw_DQ_Q1_2025
WHERE violation = 'Missing Receipts' 
AND usd_amount > 75
group by company_name, violation

UNION ALL

SELECT 500, COUNT(*), SUM(usd_amount), violation, company_name
FROM dbo.vw_DQ_Q1_2025
WHERE violation = 'Missing Receipts' 
AND usd_amount > 500
group by company_name, violation

UNION ALL

SELECT 1000, COUNT(*), SUM(usd_amount), violation, company_name
FROM dbo.vw_DQ_Q1_2025
WHERE violation = 'Missing Receipts' 
AND usd_amount > 1000
group by company_name, violation

UNION ALL

SELECT 3000, COUNT(*), SUM(usd_amount), violation, company_name
FROM dbo.vw_DQ_Q1_2025
WHERE violation = 'Missing Receipts' 
AND usd_amount > 3000
group by company_name, violation 
),

--calculate total spend across all violations for denomination to divide above data from
q1_spend AS (
SELECT co.company_name,
           COUNT(*)           AS q1_txns,
           SUM(t.usd_amount)  AS q1_total_usd
    FROM dbo.Transactions t
    JOIN dbo.Card    c  ON t.card_id     = c.card_id
    JOIN dbo.Company co ON c.company_id  = co.company_id
    WHERE t.status = 'Posted'
      AND t.posted_date >= '2025-01-01'
      AND t.posted_date <  '2025-04-01'
    GROUP BY co.company_name
    )

SELECT th.threshold_usd,
       th.txn_count,
       th.total_usd,
       CAST(100.0 * th.txn_count / s.q1_txns      AS DECIMAL(5,1)) AS pct_of_q1_txns,
       CAST(100.0 * th.total_usd / s.q1_total_usd AS DECIMAL(5,1)) AS pct_of_q1_spend,
       th.violation,
       th.company_name
FROM thresholds th
JOIN q1_spend s ON s.company_name = th.company_name
ORDER BY th.company_name, th.threshold_usd;

/*
1. Give me the headline in one line. The CFO won't read the table. 
Something like "moving to $500 cuts the receipt list from X to Y (Z% fewer) while still covering N% of Q1 spend." 
The original 1,576 should be in that sentence.

2. Answer my question about what we'd be giving up. 
I asked what falls under the threshold and whether anything in that range should still need a receipt. 
How many transactions and how many dollars would no longer require one at $500, 
and what kinds of purchases are they (travel? meals? software)? 
If it's mostly meals and small travel, I can live with it. 
If it's lodging or airfare, our auditors may push back.

3. Tighten the wording on the percentages. 
The columns are measured against each company's own Q1 total, but your note reads as if they're across all companies. 
Please label them clearly. Also, the "92.6% on average" looks like a simple average of the three companies. 
What's the combined figure for all three?

*/



SELECT co.company_name,
       mc.parent_category,
       COUNT(*)                                                         AS all_missing_txns,
       SUM(t.usd_amount)                                                AS all_missing_usd,
       SUM(CASE WHEN t.usd_amount >  500 THEN 1 ELSE 0 END)             AS still_need_txns,
       SUM(CASE WHEN t.usd_amount >  500 THEN t.usd_amount ELSE 0 END)  AS still_need_usd,
       SUM(CASE WHEN t.usd_amount <= 500 THEN 1 ELSE 0 END)             AS exempted_txns,
       SUM(CASE WHEN t.usd_amount <= 500 THEN t.usd_amount ELSE 0 END)  AS exempted_usd
FROM dbo.Transactions t
LEFT JOIN dbo.TransactionReceipt tr ON tr.transaction_id = t.transaction_id
JOIN dbo.Card    c  ON c.card_id    = t.card_id
JOIN dbo.Company co ON co.company_id = c.company_id
LEFT JOIN dbo.MerchantCategory mc ON mc.mcc_code = t.mcc_code
WHERE t.status = 'Posted'
  AND t.posted_date >= '2025-01-01'
  AND t.posted_date <  '2025-04-01'
  AND tr.receipt_id IS NULL
GROUP BY co.company_name, mc.parent_category
ORDER BY co.company_name, exempted_usd DESC;
    

