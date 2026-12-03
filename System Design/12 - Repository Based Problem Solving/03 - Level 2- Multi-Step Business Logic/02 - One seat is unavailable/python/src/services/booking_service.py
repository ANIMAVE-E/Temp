class BookingService:
    def __init__(self, room_repository):
        self.room_repository = room_repository

    def book_rooms(self, room_ids):
        all_ok = True
        for i in range(len(room_ids) - 1):
            if not self.room_repository.is_available(room_ids[i]):
                all_ok = False
        if not all_ok:
            return 'FAILED'
        for room_id in room_ids:
            self.room_repository.reserve(room_id)
        return 'RESERVED'
