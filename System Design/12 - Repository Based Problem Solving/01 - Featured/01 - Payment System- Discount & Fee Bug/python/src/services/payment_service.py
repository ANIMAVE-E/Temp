from services.tax_service import calculate_tax
from services.discount_service import apply_discount
from services.fee_service import add_processing_fee
from utils.round_util import round2


def process_payment(amount, region, discount_percent):
    amount_with_fee = add_processing_fee(amount)
    tax = calculate_tax(amount_with_fee, region)
    total_with_tax = round2(amount_with_fee + tax)
    final_amount = apply_discount(total_with_tax, discount_percent)
    return final_amount
