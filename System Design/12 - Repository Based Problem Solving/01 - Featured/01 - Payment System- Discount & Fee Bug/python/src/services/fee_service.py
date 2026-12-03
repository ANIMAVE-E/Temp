from utils.round_util import round2

PROCESSING_FEE = 2.00


def add_processing_fee(amount):
    return round2(amount + PROCESSING_FEE)
