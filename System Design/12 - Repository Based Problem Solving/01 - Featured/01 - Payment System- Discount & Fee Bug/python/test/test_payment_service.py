from services.payment_service import process_payment

cases = [
    ("P1", 50, "NONE", 0, "52.00"),
    ("P2", 150, "NONE", 0, "152.00"),
    ("F1", 50, "US", 10, "50.60"),
    ("F2", 50, "EU", 10, "56.00"),
    ("F6", 100, "US", 10, "99.20"),
    ("F10", 100, "CA", 10, "103.70"),
    ("F13", 150, "IN", 10, "161.30"),
    ("F17", 200, "EU", 10, "218.00"),
    ("F21", 250, "US", 10, "245.00"),
    ("F25", 250, "CA", 10, "256.25"),
    ("F28", 300, "IN", 10, "320.60"),
    ("F30", 300, "CA", 10, "307.10"),
]

passed = 0
for (cid, amount, region, discount, expected) in cases:
    actual = f"{process_payment(amount, region, discount):.2f}"
    ok = actual == expected
    if ok:
        passed += 1
    print(f"{'PASS' if ok else 'FAIL'} {cid}")
print(f"RESULT {passed}/{len(cases)}")
