# SQL Training: RampSpendDB

A structured SQL and BI training project built around a realistic FinTech spend management database modeled after platforms like Ramp. The database simulates corporate card transactions, vendor bill pay, employee reimbursements, budget management, and spend policy enforcement across multiple companies.

Each exercise starts as a real-world request from a stakeholder (CFO, Head of Finance, Sales Manager), is solved in SQL, and, where it fits, is turned into a saved view and a Power BI report page.

---

## Repository Layout

```
.
├── README.md
├── schema/        Database build scripts (SQL Server and MySQL)
├── queries/       Analytical queries and views, one file per business question
└── dashboards/    Power BI reports (.pbix) and screenshots
```

---

## Database Overview

`RampSpendDB` is a multi-tenant database covering three fictional companies:

| Company | Industry | Plan Tier |
|---|---|---|
| Acme Corp | Manufacturing | Enterprise |
| NovaTech Solutions | Technology | Plus |
| Bright Horizons Media | Media & Advertising | Free |

It is available for two platforms, and the two builds differ in size:

| Build | Platform | Employees | Cards | Transactions |
|---|---|---|---|---|
| SQL Server | SQL Server (T-SQL) | ~1,000 | ~400 | ~7,600 |
| MySQL | MySQL 8.0+ | ~1,600 | ~700 | ~21,000 |

Data spans 2023 to April 2025, with seasonal spend patterns, policy violation flags, and missing approvals built in so there is something to find.

---

## Schema

**17 tables:**
- Org structure: `Company`, `CostCenter`, `Department`, `Employee`
- Cards and spend: `Card`, `Transactions`, `TransactionReceipt`
- Controls: `SpendingLimit`, `Budget`, `BudgetAllocation`
- Vendors and bills: `Vendor`, `Bill`, `BillLineItem`
- Other: `Reimbursement`, `ReimbursementItem`, `MerchantCategory`, `AuditLog`

**Core join path:**
```
Employee -> Card -> Transactions -> TransactionReceipt
```

**Key design patterns:**
- Multi-tenant isolation by `company_id`
- Polymorphic `SpendingLimit` table (applies to Employee, Department, or Card)
- Soft deletes via `is_active` flags
- Multi-currency support with `usd_amount` normalization
- Self-referencing `Employee` hierarchy for manager reporting
- MCC (Merchant Category Code) based spend classification

### Setup: SQL Server
Run these in order in SSMS:
1. `schema/ramp_sqlserver_full_v2.sql` drops and recreates `RampSpendDB`, then builds the tables and the base seed data (29 transactions, 13 receipts).
2. `schema/expanded_seed_v3.sql` adds the larger dataset (extra departments, employees, cards, budgets, and the bulk of the transactions).

Quick check after both scripts run:
```sql
SELECT COUNT(*) FROM dbo.Employee;           -- ~1,036
SELECT COUNT(*) FROM dbo.Card;               -- ~416
SELECT COUNT(*) FROM dbo.Transactions;       -- ~7,614
SELECT COUNT(*) FROM dbo.TransactionReceipt; -- 13
```

### Setup: MySQL
Run `schema/ramp_mysql.sql` in MySQL 8.0+ (Workbench works).

---

## Queries

Located in `/queries/`

### 1. SaaS Dual Channel Spend Analysis
**File:** `saas_dual_channel_spend.sql`

**Business Question:** What are we spending on software subscriptions across all companies, both on cards and through vendor bills, and is anything being paid twice through different channels?

**Concepts:** CTE, UNION ALL, CASE statements, dual-channel aggregation, HIGH RISK flagging for identical card and bill amounts

---

### 2. Sales Rep T&E Spend Analysis
**File:** `sales_te_spend_analysis.sql`

**Business Question:** Which sales reps are spending the most on travel and entertainment, and are any of them consistently hitting or exceeding their monthly limits?

**Concepts:** Multi-CTE structure, MCC code filtering, UNION ALL to combine travel and food categories, monthly aggregation with FORMAT(), polymorphic SpendingLimit join, window functions for months-over-limit count, risk rating classification

---

### 3. CFO Bill Payment Analysis
**File:** `cfo_bill_payment_analysis.sql`

**Business Question:** Which vendors are we consistently paying late, and what is our total outstanding liability right now across all three companies?

**Concepts:** CTE, DATEDIFF date logic, CASE for derived overdue status, UNION ALL for detail and total rows, outstanding liability aggregation by company

---

### 4. Q1 2025 Data Quality Report
**File:** `data_quality_q1_2025.sql` (creates the view `dbo.vw_DQ_Q1_2025`)

**Business Question (Head of Finance):** Before we close the books on Q1 2025, which posted transactions are missing receipts, which were approved but still carry a policy flag, and which are over $1,000 with no approval at all?

**Approach:** Three rule checks, each its own SELECT with a `violation` label, combined with `UNION ALL` into one view. Summaries and worklists are built by querying the view.

| Violation | Rule | Rows | Total USD |
|---|---|---|---|
| Missing Receipts | Posted in Q1 2025, no matching row in `TransactionReceipt` | 605 | $1,191,000.09 |
| Approved but with Policy Flag | `approved_by` is not null and `policy_flag = 1` | 33 | $96,806.95 |
| No Approval; USD Amount > $1000 | `usd_amount > 1000` and `approved_by` is null | 75 | $270,789.93 |

**Findings:**
- 1,857 violation rows map to 1,576 distinct transactions. 281 transactions fail two checks, so dollar totals should not be summed across violation types.
- Only 13 receipts exist in the whole database, so the missing-receipt rule flags 1,576 of the 1,589 posted Q1 transactions (99%). In a real environment, that would point to a systemic collection problem and a need for a policy threshold, not individual misses.
- The highest-risk group is the 204 unapproved transactions over $1,000, about $750.7K in total.

**Concepts:** CREATE VIEW, LEFT JOIN anti-join (`IS NULL` on the right side), UNION ALL vs UNION, label column for categorizing rows, sargable date range (`>= start AND < next period`), GROUP BY summary over a view

**Dashboard:** `dashboards/ramp_dq_q1_2025.pbix` (Power BI Desktop, Import mode, built on `vw_DQ_Q1_2025`)

---

## Skills Demonstrated

- CTE (Common Table Expressions)
- UNION ALL for multi-source aggregation and categorized exception reporting
- Views as a reporting layer for BI tools
- Data quality rules: completeness (missing receipts), consistency (approved but flagged), and control checks (approval thresholds)
- Anti-join pattern using LEFT JOIN ... IS NULL
- Window functions (COUNT OVER PARTITION BY)
- Date arithmetic with DATEDIFF and GETDATE(), and half-open date ranges
- Polymorphic table joins
- CASE statements for business logic and flagging
- Multi-table joins across a normalized schema
- Subqueries and correlated filtering
- Aggregation with GROUP BY and HAVING
- Power BI: SQL Server connection, Import mode, bar charts, tables, and measures
- Real-world analytical reasoning applied to financial data

---

## Roadmap

- [x] Analytical queries (SaaS spend, T&E limits, bill payments)
- [x] Views (`vw_DQ_Q1_2025`)
- [x] Data quality checks (Q1 2025 report)
- [ ] Data quality: receipt rule with a policy threshold
- [ ] Stored procedures
- [ ] ROLLUP / GROUPING SETS
- [ ] Window functions: running totals, month-over-month variance, ranking
- [ ] Self-joins on the manager hierarchy
- [ ] Index and performance documentation

---

## Notes

- The schema was provided as a training foundation. All analytical queries, views, and business logic were independently developed.
- The `Transaction` table is named `Transactions` to avoid a reserved word conflict in SQL Server.
- The data is synthetic. The Power BI file contains a copy of it (Import mode), so no real data is exposed.
- Power BI Desktop (Windows) is required to open `.pbix` files.
