// Reserves tickets one at a time, and if one turns out to be unavailable,
// attempts to roll back the ones it already reserved in this request.
// BUG: the rollback loop skips the FIRST ticket it reserved (starts
// undoing from index 1 instead of index 0), so that one ticket stays
// incorrectly reserved even though the whole request was reported as
// failed.
class ReservationService {
  constructor(ticketRepository) {
    this.ticketRepository = ticketRepository;
  }

  reserveTickets(ticketIds) {
    const reservedSoFar = [];
    for (const ticketId of ticketIds) {
      if (!this.ticketRepository.isAvailable(ticketId)) {
        for (let i = 1; i < reservedSoFar.length; i++) {
          this.ticketRepository.release(reservedSoFar[i]);
        }
        return 'FAILED';
      }
      this.ticketRepository.reserve(ticketId);
      reservedSoFar.push(ticketId);
    }
    return 'RESERVED';
  }
}
module.exports = { ReservationService };
