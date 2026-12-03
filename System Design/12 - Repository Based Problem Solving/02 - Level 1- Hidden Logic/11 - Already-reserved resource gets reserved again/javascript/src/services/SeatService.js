// A seat that is already RESERVED must not be reservable again, whoever
// holds the reservation must keep it until it's explicitly released.
// BUG: reserveSeat() applies regardless of the seat's current status, so
// an already-reserved seat can be silently reserved again, overwriting
// the original reservation.
class SeatService {
  constructor(seatRepository) {
    this.seatRepository = seatRepository;
  }

  reserveSeat(seatId, userId) {
    const seat = this.seatRepository.findById(seatId);
    if (!seat) return 'NOT_FOUND';
    seat.status = 'RESERVED';
    seat.reservedBy = userId;
    this.seatRepository.save(seat);
    return 'RESERVED';
  }
}
module.exports = { SeatService };
