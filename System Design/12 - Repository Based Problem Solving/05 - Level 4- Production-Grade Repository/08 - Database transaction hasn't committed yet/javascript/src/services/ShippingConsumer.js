class ShippingConsumer {
  constructor(reservationRepository) {
    this.reservationRepository = reservationRepository;
    this.results = new Map();
  }

  // Reacts to a "stock reserved" event by immediately looking up the
  // reservation to schedule a shipping label for it.
  handleEvent(reservationId) {
    const sku = this.reservationRepository.getSku(reservationId);
    this.results.set(reservationId, sku);
  }

  getResult(reservationId) {
    return this.results.has(reservationId) ? this.results.get(reservationId) : undefined;
  }
}
module.exports = { ShippingConsumer };
