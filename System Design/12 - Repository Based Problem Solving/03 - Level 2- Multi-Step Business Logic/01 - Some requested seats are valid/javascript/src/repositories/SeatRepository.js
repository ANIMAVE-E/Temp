class SeatRepository {
  constructor() { this.reservedSeats = new Set(); }
  isAvailable(seatId) { return !this.reservedSeats.has(seatId); }
  reserve(seatId) { this.reservedSeats.add(seatId); }
}
module.exports = { SeatRepository };
