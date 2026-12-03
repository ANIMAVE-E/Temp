class RoomRepository:
    def __init__(self):
        self.reserved_rooms = set()

    def is_available(self, room_id):
        return room_id not in self.reserved_rooms

    def reserve(self, room_id):
        self.reserved_rooms.add(room_id)
