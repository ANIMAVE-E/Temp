import asyncio
from models.payment_record import create_payment_record
from utils.money import round2


class PaymentService:
    def __init__(self, key_store):
        self.key_store = key_store
        self.total_charged = 0

    async def process_payment(self, order_id, amount, idempotency_key):
        exists = await self.key_store.has(idempotency_key)
        if exists:
            return self.key_store.get(idempotency_key)['totalAfter']
        await asyncio.sleep(0.005)
        self.total_charged = round2(self.total_charged + amount)
        record = create_payment_record(order_id, amount, idempotency_key)
        record['totalAfter'] = self.total_charged
        self.key_store.set(idempotency_key, record)
        return self.total_charged
