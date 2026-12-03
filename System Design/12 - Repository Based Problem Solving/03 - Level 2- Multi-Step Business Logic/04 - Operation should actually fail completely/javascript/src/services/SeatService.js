// Correctly all-or-nothing: checks every seat is available before
// reserving any of them.
class SeatService {
  constructor(seatRepository) {
    this.seatRepository = seatRepository;
  }

  reserveSeats(seatIds) {
    for (const seatId of seatIds) {
      if (!this.seatRepository.isAvailable(seatId)) return 'FAILED';
    }
    for (const seatId of seatIds) {
      this.seatRepository.reserve(seatId);
    }
    return 'RESERVED';
  }

  releaseSeats(seatIds) {
    for (const seatId of seatIds) {
      this.seatRepository.release(seatId);
    }
  }
}
module.exports = { SeatService };
