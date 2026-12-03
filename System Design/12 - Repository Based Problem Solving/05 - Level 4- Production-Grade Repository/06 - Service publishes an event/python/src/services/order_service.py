import asyncio


class OrderService:
    def __init__(self, order_repository, event_bus):
        self.order_repository = order_repository
        self.event_bus = event_bus

    async def create_order(self, order_id):
        # BUG: publishes the "order created" event immediately, without
        # waiting for the database write to actually commit first.
        write_task = asyncio.create_task(self.order_repository.create_order_record(order_id))
        self.event_bus.publish(order_id)
        await write_task
        return 'CREATED'
