import asyncio


class ReservationRepository:
    def __init__(self):
        self.reservations = {}

    async def create_reservation_record(self, reservation_id, sku):
        await asyncio.sleep(0)
        self.reservations[reservation_id] = sku

    def get_sku(self, reservation_id):
        return self.reservations.get(reservation_id)
