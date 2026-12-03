class SeatService:
    def __init__(self, seat_repository):
        self.seat_repository = seat_repository

    async def reserve_seat(self, seat_id):
        available = await self.seat_repository.is_available(seat_id)
        if not available:
            return 'UNAVAILABLE'
        await self.seat_repository.reserve(seat_id)
        return 'RESERVED'
