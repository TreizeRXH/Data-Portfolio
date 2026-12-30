"""Generate the Northfrost sample data. Fixed seed, so the numbers match the answer key.

You do not need to run this: the CSV files are already in data/. It is here so you can
see how the data was made, once you have finished the tickets. (Reading it spoils DE-103.)
"""
import csv
import random
from datetime import datetime, timedelta
from pathlib import Path

rng = random.Random(20261201)
OUT = Path(__file__).resolve().parent.parent / "data"
START = datetime(2026, 12, 1)
STEPS = 7 * 48  # seven days, one reading every 30 minutes
REGIONS = ["Northeast", "Southeast", "Midwest", "Southwest", "West"]
SITE_KINDS = ["Pharmacy", "Distribution Center", "Grocery", "Clinic"]
STAMP = "%Y-%m-%d %H:%M:%S"


def write(name, header, rows):
    with open(OUT / name, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}: {len(rows):,} rows")


def main():
    OUT.mkdir(exist_ok=True)
    customers = []
    for i in range(1, 41):
        customers.append([f"C{i:03d}", f"Customer {i:03d}", REGIONS[int(rng.random() * 5)],
                          (START - timedelta(days=int(rng.random() * 1500) + 30)).strftime("%Y-%m-%d")])
    # The CRM export repeats a few customers with messy text.
    for i in (4, 17, 29):
        c = customers[i]
        customers.append([c[0], f"  {c[1].upper()} ", c[2].lower(), c[3]])

    sites = []
    for i in range(1, 121):
        cust = customers[(i - 1) % 40][0]
        kind = SITE_KINDS[int(rng.random() * 4)]
        sites.append([f"S{i:03d}", cust, f"{kind} {i:03d}", kind])

    devices = []
    for i in range(1, 601):
        kind = "Freezer" if rng.random() < 0.4 else "Refrigerator"
        r = rng.random()
        fw = "2.1.0" if r < 0.05 else "2.0.3" if r < 0.45 else "2.2.1"
        status = "Retired" if rng.random() < 0.06 else "Active"
        installed = START - timedelta(days=int(rng.random() * 900) + 10)
        devices.append([f"D{i:04d}", f"S{int(rng.random() * 120) + 1:03d}", kind, fw,
                        installed.strftime("%Y-%m-%d"), status])

    active = [d for d in devices if d[5] == "Active"]
    silent = {}
    while len(silent) < 25:
        d = active[int(rng.random() * len(active))][0]
        silent[d] = int(rng.random() * 200) + 40   # last step that reports, always before the final day
    retired_but_reporting = {d[0] for d in devices if d[5] == "Retired" and rng.random() < 0.25}
    bad_clock = active[100][0]

    readings, n = [], 0
    sources = [(d[0], d[2], d[3], d[5]) for d in devices]
    sources += [(x, "Refrigerator", "2.2.1", "Active") for x in ("D9001", "D9002", "D9003")]
    for dev, kind, fw, status in sources:
        if status == "Retired" and dev not in retired_but_reporting:
            continue
        target = -18.0 if kind == "Freezer" else 4.0
        for s in range(silent.get(dev, STEPS)):
            n += 1
            at = START + timedelta(minutes=30 * s, seconds=int(rng.random() * 60))
            recv = at + timedelta(seconds=int(rng.random() * 20) + 1)
            if rng.random() < 0.01:
                recv += timedelta(hours=int(rng.random() * 30) + 1)   # late arrival
            temp = target + (rng.random() - 0.5) * 3
            if fw == "2.1.0":
                temp = temp * 9 / 5 + 32
            text = f"{temp:.2f}"
            r = rng.random()
            if r < 0.005:
                text = ""
            elif r < 0.008:
                text = "-999"
            shown = at
            if dev == bad_clock and s < 60:
                shown = datetime(2000, 1, 1) + timedelta(minutes=30 * s)
            row = [f"M{n:07d}", dev, shown.strftime(STAMP), recv.strftime(STAMP), text,
                   str(int(100 - s / STEPS * 20 - rng.random() * 5))]
            readings.append(row)
            if rng.random() < 0.01:  # the device sent the same message twice
                again = row.copy()
                again[3] = (recv + timedelta(seconds=30)).strftime(STAMP)
                readings.append(again)
    readings.sort(key=lambda r: (r[3], r[0]))

    write("customers.csv", ["customer_id", "customer_name", "region", "signup_date"], customers)
    write("sites.csv", ["site_id", "customer_id", "site_name", "site_type"], sites)
    write("devices.csv", ["device_id", "site_id", "device_type", "firmware", "installed_on", "status"], devices)
    write("readings.csv", ["message_id", "device_id", "recorded_at", "received_at", "temperature", "battery_pct"], readings)


if __name__ == "__main__":
    main()
