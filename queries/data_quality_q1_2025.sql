select violation, count(*) as Violation_count, sum(USD_amount) as total_usd
from vw_DQ_Q1_2025
group by violation