from utils.round_util import round2


def apply_discount(amount, discount_percent):
    return round2(amount * (1 - discount_percent / 100))
