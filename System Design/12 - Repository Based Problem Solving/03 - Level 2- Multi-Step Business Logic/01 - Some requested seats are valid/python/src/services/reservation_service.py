class ReservationService:
    def __init__(self, seat_repository):
        self.seat_repository = seat_repository

    def reserve_seats(self, seat_ids):
        all_ok = True
        for seat_id in seat_ids:
            if self.seat_repository.is_available(seat_id):
                self.seat_repository.reserve(seat_id)
            else:
                all_ok = False
        return 'RESERVED' if all_ok else 'FAILED'
