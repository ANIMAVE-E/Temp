class ReservationRepository {
  constructor() { this.reservations = new Map(); }
  createReservation(reservationId, resources) {
    this.reservations.set(reservationId, resources);
  }
  getResources(reservationId) {
    return this.reservations.get(reservationId) || [];
  }
}
module.exports = { ReservationRepository };
