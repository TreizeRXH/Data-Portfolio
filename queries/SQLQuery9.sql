--use RampSpendDB

--1.status counts
select status, count(*) as Status_count
from Transactions
group by status

--2. Big spenders
select 
	co.company_name,
	t.card_id,
	c.last_four,
	e.first_name, 
	e.last_name,
	sum(t.amount) as total_spend
from transactions t
inner join card c on c.card_id = t.card_id
left join Employee e on e.employee_id = c.employee_id
join company co on co.company_id = c.company_id
where t.status = 'posted'
group by co.company_name, t.card_id,c.last_four, e.first_name, e.last_name 
having sum(t.amount) > 50000
order by co.company_name, total_spend desc

--3. Conditional aggregation
--needed: 1 row per company of of total of all posted spends and also flagged spends (polic flag =1)
select 
	co.company_name,
	sum(case when t.status ='posted' then t.usd_amount end) as posted_total,
	sum(case when t.status ='posted' and t.policy_flag = 1 then t.usd_amount end) as flagged_total,
	sum(case when t.status ='posted' and t.policy_flag = 0 then t.usd_amount end) as unflagged_total, 
	sum(case when t.status ='posted' then t.usd_amount end)
	  - sum(case when t.status ='posted' and t.policy_flag = 1 then t.usd_amount end)
	  - sum(case when t.status ='posted' and t.policy_flag = 0 then t.usd_amount end) as unaccounted
from transactions t
join card c on c.card_id = t.card_id
join company co on co.company_id = c.company_id
group by co.company_name

--check
select co.company_name, sum(usd_amount) as total_spend
from transactions t
join card c on c.card_id = t.card_id
join company co on co.company_id = c.company_id
--where policy_flag = 1
where policy_flag = 0
group by co.company_name

/* 
4.) Distinct vs total. Per department: transaction count, distinct cards, 
distinct merchants and average transaction size. 
Check: distinct cards never exceeds the department's card count.
*/

--set date variables first
DECLARE @latest DATE = (SELECT MAX(posted_date) FROM dbo.Transactions WHERE status = 'Posted')
SELECT @latest AS latest_posted
DECLARE @end_excl DATE = DATEFROMPARTS(YEAR(@latest), MONTH(@latest), 1)
DECLARE @start    DATE = DATEADD(MONTH, -6, @end_excl);   -- first of the six report months
DECLARE @start_m1 DATE = DATEADD(MONTH, -7, @end_excl);   -- one extra month so LAG has a prior value
SELECT @latest AS latest_posted, @start AS report_start, @end_excl AS report_end_excl;

--write actual select script using variables above for date range
select 
	d.department_name,
	d.department_id,
	co.company_name,
	count(t.transaction_id) as trxn_count,
	count(distinct c.card_id) as distinct_card_ct, 
	count(distinct t.mcc_code) as distinct_mrcnt_code, --stll incorrect; needs to not just count the specific merchant categories
	cast(avg(t.usd_amount) as decimal(18,2)) as avg_txn_size
from transactions t
join card c on c.card_id = t.card_id
join Employee e on e.employee_id = c.employee_id
join department d on d.department_id = e.department_id
join company co on co.company_id = d.company_id
where t.status = 'posted'
  AND t.posted_date >= @start_m1
  AND t.posted_date <  @end_excl
group by d.department_name, d.department_id, co.company_name
order by 1 asc

select * from Transactions 
 




select count(*) as 'count', 'company' as source_table from company
union all
select count(*), 'department' from Department
union all
select count(*), 'employee'  from Employee
union all
select count(*), 'transaction' from Transactions
union all 
select count(*), 'card' from Card

select count(distinct card_id), 
from Card c
join Department d on d. = c.employee_id

select * from Department
--card check
select count(distinct(t.card_id))
from transactions t
join card c on c.card_id = t.card_id
join company co on co.company_id = c.company_id
join department d on d.company_id = co.company_id
where d.department_name = 'Ad Sales'

--merchant code check
select count(distinct(t.mcc_code))
from transactions t
join card c on c.card_id = t.card_id
join Employee e on e.employee_id = c.employee_id
join department d on d.department_id = e.department_id
where d.department_name = 'Ad Sales'






