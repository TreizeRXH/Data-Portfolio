# DE-104: Build the clean tables

**From:** Priya Raman, Data Engineering Manager
**To:** Rudy
**Reviewer:** Tom Beckett
**Due:** end of week 2

Good work on the profile. Now turn it into tables people can trust.

**Build these in the `core` schema**

| Table | Columns |
| --- | --- |
| `customer` | customer_id, customer_name, region, signup_date |
| `site` | site_id, customer_id, site_name, site_type |
| `device` | device_id, site_id, device_type, firmware, installed_on, status |
| `reading` | message_id, device_id, recorded_at, received_at, temperature_c, battery_pct |
| `reading_reject` | message_id, device_id, recorded_at, received_at, temperature, reject_reason |

**Rules**
1. Use proper data types, a primary key on every table, and foreign keys where one table refers to another. `reading_reject` keeps the original text values and has no foreign key to `device`.
2. When a message arrived more than once, keep the copy we received first.
3. Send bad readings to `reading_reject` with one reason each. When several apply, use the first in this order: `UNKNOWN_DEVICE`, `MISSING_TEMPERATURE`, `SENTINEL_TEMPERATURE` (the -999 values), `BAD_TIMESTAMP` (recorded before the device was installed).
4. The device team confirmed Tom's suspicion: firmware 2.1.0 reports Fahrenheit. Store everything in Celsius.
5. The script must be safe to run twice.

**Done when**
- Every line in `sql/02_check_my_work.sql` says PASS.
- It is on a branch, in a pull request, with a description of what you chose and why.

Priya
