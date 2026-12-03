class SeatRepository {
  constructor() { this.reservedSeats = new Set(); }
  isAvailable(seatId) { return !this.reservedSeats.has(seatId); }
  reserve(seatId) { this.reservedSeats.add(seatId); }
  release(seatId) { this.reservedSeats.delete(seatId); }
}
module.exports = { SeatRepository };
