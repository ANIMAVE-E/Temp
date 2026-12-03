class RoomRepository {
  constructor() { this.reservedRooms = new Set(); }
  isAvailable(roomId) { return !this.reservedRooms.has(roomId); }
  reserve(roomId) { this.reservedRooms.add(roomId); }
}
module.exports = { RoomRepository };
