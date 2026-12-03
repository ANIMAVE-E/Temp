import asyncio


class OrderRepository:
    def __init__(self):
        self.orders = set()

    async def create_order_record(self, order_id):
        await asyncio.sleep(0)
        self.orders.add(order_id)

    def record_exists(self, order_id):
        return order_id in self.orders
