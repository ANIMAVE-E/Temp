class ReservationRepository {
  constructor() { this.reservations = new Map(); }
  createReservation(reservationId, resourceIds) {
    this.reservations.set(reservationId, resourceIds);
  }
  getResourceIds(reservationId) {
    return this.reservations.get(reservationId) || [];
  }
}
module.exports = { ReservationRepository };
