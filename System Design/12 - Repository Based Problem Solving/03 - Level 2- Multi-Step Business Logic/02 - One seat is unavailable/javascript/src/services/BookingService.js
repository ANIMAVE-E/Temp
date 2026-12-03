// BUG: the availability check loop stops one room short of the end of
// the list, so the LAST room in a multi-room booking request never gets
// checked. If that last room happens to be the unavailable one, the
// check wrongly reports everything as fine and the whole booking (which
// should have been rejected) goes through as RESERVED.
class BookingService {
  constructor(roomRepository) {
    this.roomRepository = roomRepository;
  }

  bookRooms(roomIds) {
    let allOk = true;
    for (let i = 0; i < roomIds.length - 1; i++) {
      if (!this.roomRepository.isAvailable(roomIds[i])) {
        allOk = false;
      }
    }
    if (!allOk) return 'FAILED';
    for (const roomId of roomIds) {
      this.roomRepository.reserve(roomId);
    }
    return 'RESERVED';
  }
}
module.exports = { BookingService };
