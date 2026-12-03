class BookingRepository:
    def __init__(self):
        self.bookings = {}

    def save(self, booking):
        self.bookings[booking['id']] = booking

    def find_by_slot_id(self, slot_id):
        return [b for b in self.bookings.values() if b['slotId'] == slot_id]
