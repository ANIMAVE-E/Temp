class SeatService:
    def __init__(self, seat_repository):
        self.seat_repository = seat_repository

    def reserve_seats(self, seat_ids):
        for seat_id in seat_ids:
            if not self.seat_repository.is_available(seat_id):
                return 'FAILED'
        for seat_id in seat_ids:
            self.seat_repository.reserve(seat_id)
        return 'RESERVED'

    def release_seats(self, seat_ids):
        for seat_id in seat_ids:
            self.seat_repository.release(seat_id)
