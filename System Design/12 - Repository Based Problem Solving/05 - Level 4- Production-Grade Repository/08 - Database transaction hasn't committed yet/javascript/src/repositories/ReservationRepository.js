class ReservationRepository {
  constructor() { this.reservations = new Map(); }

  // Simulates a real database transaction commit: the write only
  // becomes visible on a later tick, not immediately.
  createReservationRecord(reservationId, sku) {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.reservations.set(reservationId, sku);
        resolve();
      }, 0);
    });
  }

  getSku(reservationId) {
    return this.reservations.get(reservationId) || null;
  }
}
module.exports = { ReservationRepository };
