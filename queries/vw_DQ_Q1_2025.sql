USE RampSpendDB;
GO

CREATE VIEW dbo.vw_DQ_Q1_2025 as

select t.transaction_id, 
		t.posted_date, 
		t.merchant_name,
		t.usd_amount,
		t.policy_flag,
		violation = 'Missing Receipts'
from Transactions t
	left join TransactionReceipt tr on t.transaction_id = tr.transaction_id
where tr.receipt_id is null
and t.status = 'Posted'
and posted_date >= '2025-01-01'
and posted_date < '2025-04-01'

union all

select t.transaction_id, 
		t.posted_date, 
		t.merchant_name,
		t.usd_amount,
		t.policy_flag,
		violation = 'Approved but with Policy Flag'
from Transactions t
where t.policy_flag = '1'
and approved_by is not null
and t.status = 'Posted'
and posted_date >= '2025-01-01'
and posted_date < '2025-04-01'

union all 

select t.transaction_id, 
		t.posted_date, 
		t.merchant_name,
		t.usd_amount,
		t.policy_flag,
		violation = 'No Approval; USD Amount > $1000'
from Transactions t
where t.status = 'Posted'
and usd_amount > 1000.00
and t.approved_by is null
and posted_date >= '2025-01-01'
and posted_date < '2025-04-01'


GO