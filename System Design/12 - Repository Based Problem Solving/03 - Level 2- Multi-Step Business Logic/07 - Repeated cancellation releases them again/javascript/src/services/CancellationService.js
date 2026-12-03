// BUG: doesn't check whether the reservation was already cancelled
// before releasing its resources again. A duplicate cancellation event
// (retried webhook, double click, etc.) re-releases resources that may
// since have been legitimately claimed by someone else's new booking,
// stealing that inventory out from under them.
class CancellationService {
  constructor(reservationRepository, resourceRepository) {
    this.reservationRepository = reservationRepository;
    this.resourceRepository = resourceRepository;
  }

  cancelReservation(reservationId) {
    const status = this.reservationRepository.getStatus(reservationId);
    if (status === null) return 'NOT_FOUND';

    const resourceIds = this.reservationRepository.getResourceIds(reservationId);
    for (const resourceId of resourceIds) {
      this.resourceRepository.release(resourceId);
    }
    this.reservationRepository.setStatus(reservationId, 'CANCELLED');
    return 'CANCELLED';
  }
}
module.exports = { CancellationService };
