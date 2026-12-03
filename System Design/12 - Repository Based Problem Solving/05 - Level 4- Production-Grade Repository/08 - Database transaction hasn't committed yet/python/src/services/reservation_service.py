import asyncio


class ReservationService:
    def __init__(self, reservation_repository, event_bus):
        self.reservation_repository = reservation_repository
        self.event_bus = event_bus

    async def reserve_stock(self, reservation_id, sku):
        # BUG: publishes the "stock reserved" event immediately, without
        # waiting for the database transaction to actually commit first.
        write_task = asyncio.create_task(self.reservation_repository.create_reservation_record(reservation_id, sku))
        self.event_bus.publish(reservation_id)
        await write_task
        return 'RESERVED'
