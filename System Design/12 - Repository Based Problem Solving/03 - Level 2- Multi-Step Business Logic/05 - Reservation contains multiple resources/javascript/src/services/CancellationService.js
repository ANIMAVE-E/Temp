// BUG: a booking reservation can bundle several resources together (a
// room plus parking plus a breakfast voucher, for example), but this
// only releases the FIRST resource in the reservation's resource list,
// as if a reservation could only ever hold one resource.
class CancellationService {
  constructor(reservationRepository, resourceRepository) {
    this.reservationRepository = reservationRepository;
    this.resourceRepository = resourceRepository;
  }

  cancelReservation(reservationId) {
    const resourceIds = this.reservationRepository.getResourceIds(reservationId);
    if (resourceIds.length === 0) return 'NOT_FOUND';
    this.resourceRepository.release(resourceIds[0]);
    return 'CANCELLED';
  }
}
module.exports = { CancellationService };
