// BUG: checks availability, then reserves, as two separate steps with
// an async gap in between (a real network/database round trip). If two
// requests for the same seat arrive close together, both can complete
// their availability check before either one's reservation actually
// lands, so both see the seat as available and both go on to "reserve"
// it.
class SeatService {
  constructor(seatRepository) {
    this.seatRepository = seatRepository;
  }

  async reserveSeat(seatId) {
    const available = await this.seatRepository.isAvailable(seatId);
    if (!available) return 'UNAVAILABLE';
    await this.seatRepository.reserve(seatId);
    return 'RESERVED';
  }
}
module.exports = { SeatService };
