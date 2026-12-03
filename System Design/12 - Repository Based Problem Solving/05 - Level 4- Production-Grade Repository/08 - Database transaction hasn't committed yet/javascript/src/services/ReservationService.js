// BUG: publishes the "stock reserved" event immediately, without
// waiting for the database transaction to actually commit first. The
// shipping consumer reacts to the event right away, since it fires
// before the write has landed, the consumer can't find the reservation
// yet, its database transaction hasn't committed.
class ReservationService {
  constructor(reservationRepository, eventBus) {
    this.reservationRepository = reservationRepository;
    this.eventBus = eventBus;
  }

  async reserveStock(reservationId, sku) {
    const writePromise = this.reservationRepository.createReservationRecord(reservationId, sku);
    this.eventBus.publish(reservationId);
    await writePromise;
    return 'RESERVED';
  }
}
module.exports = { ReservationService };
