from utils.round_util import round2

RATES = {"US": 0.08, "EU": 0.20, "IN": 0.18, "UK": 0.20, "CA": 0.13, "AU": 0.10, "NONE": 0}


def calculate_tax(amount, region):
    rate = RATES.get(region, 0)
    return round2(amount * rate)
