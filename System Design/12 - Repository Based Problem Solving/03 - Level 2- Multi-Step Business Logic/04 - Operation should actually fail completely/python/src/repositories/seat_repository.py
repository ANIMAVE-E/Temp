class SeatRepository:
    def __init__(self):
        self.reserved_seats = set()

    def is_available(self, seat_id):
        return seat_id not in self.reserved_seats

    def reserve(self, seat_id):
        self.reserved_seats.add(seat_id)

    def release(self, seat_id):
        self.reserved_seats.discard(seat_id)
