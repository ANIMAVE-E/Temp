class ReservationRepository {
  constructor() { this.reservations = new Map(); }
  createReservation(reservationId, resourceIds) {
    this.reservations.set(reservationId, { resourceIds, status: 'ACTIVE' });
  }
  getResourceIds(reservationId) {
    const r = this.reservations.get(reservationId);
    return r ? r.resourceIds : [];
  }
  getStatus(reservationId) {
    const r = this.reservations.get(reservationId);
    return r ? r.status : null;
  }
  setStatus(reservationId, status) {
    const r = this.reservations.get(reservationId);
    if (r) r.status = status;
  }
}
module.exports = { ReservationRepository };
