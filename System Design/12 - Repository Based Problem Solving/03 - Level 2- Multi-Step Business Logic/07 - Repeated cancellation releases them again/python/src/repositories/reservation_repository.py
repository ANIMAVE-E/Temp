class ReservationRepository:
    def __init__(self):
        self.reservations = {}

    def create_reservation(self, reservation_id, resource_ids):
        self.reservations[reservation_id] = {'resourceIds': resource_ids, 'status': 'ACTIVE'}

    def get_resource_ids(self, reservation_id):
        r = self.reservations.get(reservation_id)
        return r['resourceIds'] if r else []

    def get_status(self, reservation_id):
        r = self.reservations.get(reservation_id)
        return r['status'] if r else None

    def set_status(self, reservation_id, status):
        r = self.reservations.get(reservation_id)
        if r:
            r['status'] = status
