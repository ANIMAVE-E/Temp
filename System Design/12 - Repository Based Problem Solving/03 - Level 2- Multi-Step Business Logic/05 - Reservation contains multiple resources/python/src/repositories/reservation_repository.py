class ReservationRepository:
    def __init__(self):
        self.reservations = {}

    def create_reservation(self, reservation_id, resource_ids):
        self.reservations[reservation_id] = resource_ids

    def get_resource_ids(self, reservation_id):
        return self.reservations.get(reservation_id, [])
