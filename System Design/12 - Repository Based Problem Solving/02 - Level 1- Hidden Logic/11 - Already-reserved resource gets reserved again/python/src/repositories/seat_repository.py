class SeatRepository:
    def __init__(self):
        self.seats = {}

    def save(self, seat):
        self.seats[seat['id']] = seat

    def find_by_id(self, seat_id):
        return self.seats.get(seat_id)
