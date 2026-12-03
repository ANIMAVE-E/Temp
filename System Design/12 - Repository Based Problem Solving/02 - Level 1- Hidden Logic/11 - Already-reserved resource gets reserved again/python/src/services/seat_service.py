class SeatService:
    def __init__(self, seat_repository):
        self.seat_repository = seat_repository

    def reserve_seat(self, seat_id, user_id):
        seat = self.seat_repository.find_by_id(seat_id)
        if not seat:
            return 'NOT_FOUND'
        seat['status'] = 'RESERVED'
        seat['reservedBy'] = user_id
        self.seat_repository.save(seat)
        return 'RESERVED'
