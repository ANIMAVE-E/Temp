class BookingRepository {
  constructor() { this.bookings = {}; }
  save(booking) { this.bookings[booking.id] = booking; }
  findBySlotId(slotId) {
    return Object.values(this.bookings).filter(b => b.slotId === slotId);
  }
}
module.exports = { BookingRepository };
