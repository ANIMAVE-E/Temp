import asyncio


class EventRepository:
    def __init__(self, available_seat_count):
        self.available_seat_count = available_seat_count

    async def get_available_seat_count(self):
        await asyncio.sleep(0)
        return self.available_seat_count

    async def decrement_available_seat_count(self):
        await asyncio.sleep(0)
        self.available_seat_count -= 1
