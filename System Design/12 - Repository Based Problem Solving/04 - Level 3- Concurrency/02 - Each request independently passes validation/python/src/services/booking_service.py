class BookingService:
    def __init__(self, event_repository):
        self.event_repository = event_repository

    async def book_seat(self):
        count = await self.event_repository.get_available_seat_count()
        if count <= 0:
            return 'SOLD_OUT'
        await self.event_repository.decrement_available_seat_count()
        return 'RESERVED'
