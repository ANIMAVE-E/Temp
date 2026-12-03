class ReservationRepository:
    def __init__(self):
        self.reservations = {}

    def create_reservation(self, reservation_id, resources):
        self.reservations[reservation_id] = resources

    def get_resources(self, reservation_id):
        return self.reservations.get(reservation_id, [])
