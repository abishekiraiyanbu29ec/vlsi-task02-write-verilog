# Converts data/practice-data.csv into data/vectors.mem for $readmemb.
# Each line: reset enable input_a input_b expected_output (5 bits). Aborts on missing/invalid values.
import csv, sys
rows = list(csv.DictReader(open("data/practice-data.csv", newline="")))
assert len(rows) == 16, f"expected 16 records, got {len(rows)}"
with open("data/vectors.mem", "w") as f:
    for r in rows:
        bits = [r[k].strip() for k in ("reset","enable","input_a","input_b","expected_output")]
        if any(b not in ("0","1") for b in bits):
            sys.exit(f"invalid/missing value in {r['case_id']}: {bits}")
        f.write("".join(bits) + f"  // {r['case_id']}\n")
print("wrote data/vectors.mem with", len(rows), "vectors")
