# Northfrost starter kit: weeks 1 and 2

Northfrost is a fictional company. All of the data here is generated.

## Before you start
You need SQL Server itself (the database engine), not only Management Studio. Open SSMS, connect to `localhost`, and run `sql/00_verify_setup.sql`. If it returns a row, you are ready. If you can't connect to anything, install SQL Server 2025 Developer first.

## Load the data
1. In SSMS, run `sql/01_create_database.sql`.
2. Open a terminal in this folder. In Visual Studio, that is **View > Terminal**.
3. Run these commands:

   ```
   python -m venv .venv
   .venv\Scripts\activate
   python -m pip install -r requirements.txt
   python scripts/load_raw.py
   ```

4. Back in SSMS, run `sql/02_check_my_work.sql`. The four DE-101 lines should say PASS. The DE-104 lines will say FAIL until week 2.

If `activate` is blocked in PowerShell, use a Command Prompt terminal instead.

**Using SQL Server Express or a named instance?** Set the connection first, in Command Prompt:

```
set NF_CONNECTION=Server=localhost\SQLEXPRESS;Database=Northfrost;Trusted_Connection=yes;TrustServerCertificate=yes;
```

`TrustServerCertificate=yes` is fine on your own PC. Don't carry it into a shared or production system.

## Do the tickets in order
| Ticket | When | You practise |
| --- | --- | --- |
| DE-101 | Days 1 to 2 | Setup, loading, Git |
| DE-102 | Days 3 to 4 | Joins, grouping, explaining results to a non-technical person |
| DE-103 | Day 5 | Data profiling |
| DE-104 | Week 2 | Table design, constraints, cleaning rules, code review |

`solutions/` holds the answer key. `scripts/generate_data.py` also gives away DE-103, so leave it until the end.
