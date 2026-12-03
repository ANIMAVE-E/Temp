class SeatRepository {
  constructor() { this.reservedSeats = new Set(); }

  // Simulates a real network/database round trip: the result comes back
  // on a later tick, not immediately.
  isAvailable(seatId) {
    return new Promise((resolve) => {
      setTimeout(() => resolve(!this.reservedSeats.has(seatId)), 0);
    });
  }

  reserve(seatId) {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.reservedSeats.add(seatId);
        resolve();
      }, 0);
    });
  }
}
module.exports = { SeatRepository };
