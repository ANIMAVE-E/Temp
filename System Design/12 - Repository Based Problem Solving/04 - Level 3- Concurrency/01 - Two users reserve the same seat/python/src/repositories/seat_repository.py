import asyncio


class SeatRepository:
    def __init__(self):
        self.reserved_seats = set()

    async def is_available(self, seat_id):
        await asyncio.sleep(0)
        return seat_id not in self.reserved_seats

    async def reserve(self, seat_id):
        await asyncio.sleep(0)
        self.reserved_seats.add(seat_id)
