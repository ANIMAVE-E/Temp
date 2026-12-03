// BUG: reserves each seat as it goes, instead of checking that every
// requested seat is available BEFORE reserving any of them. If some
// seats in the request are unavailable, the whole reservation should
// fail with nothing reserved, but this reserves whatever WAS available
// before it found the problem, leaving a partial reservation behind.
class ReservationService {
  constructor(seatRepository) {
    this.seatRepository = seatRepository;
  }

  reserveSeats(seatIds) {
    let allOk = true;
    for (const seatId of seatIds) {
      if (this.seatRepository.isAvailable(seatId)) {
        this.seatRepository.reserve(seatId);
      } else {
        allOk = false;
      }
    }
    return allOk ? 'RESERVED' : 'FAILED';
  }
}
module.exports = { ReservationService };
