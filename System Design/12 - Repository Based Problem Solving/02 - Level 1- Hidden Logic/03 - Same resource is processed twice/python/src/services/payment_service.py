from models.payment_record import create_payment_record
from utils.money import round2


class PaymentService:
    def __init__(self, key_store):
        self.key_store = key_store
        self.total_charged = 0

    def process_payment(self, order_id, amount, idempotency_key):
        self.total_charged = round2(self.total_charged + amount)
        self.key_store.set(idempotency_key, create_payment_record(order_id, amount, idempotency_key))
        return self.total_charged
