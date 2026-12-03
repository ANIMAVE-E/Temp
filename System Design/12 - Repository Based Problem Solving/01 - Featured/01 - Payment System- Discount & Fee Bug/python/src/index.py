import sys
from services.payment_service import process_payment

line = sys.stdin.readline().strip()
amount_str, region, discount_str = line.split(' ')
print(f"{process_payment(float(amount_str), region, float(discount_str)):.2f}")
