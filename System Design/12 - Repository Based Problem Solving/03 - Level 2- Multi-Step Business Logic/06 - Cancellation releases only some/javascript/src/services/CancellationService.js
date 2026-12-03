// BUG: only releases resources of type 'room', as if the room were the
// only resource that ever needs explicit release and add-on resources
// (parking, breakfast, etc.) somehow free themselves. They don't, so
// they stay reserved forever after a cancellation.
class CancellationService {
  constructor(reservationRepository, resourceRepository) {
    this.reservationRepository = reservationRepository;
    this.resourceRepository = resourceRepository;
  }

  cancelReservation(reservationId) {
    const resources = this.reservationRepository.getResources(reservationId);
    if (resources.length === 0) return 'NOT_FOUND';
    for (const resource of resources) {
      if (resource.type === 'room') {
        this.resourceRepository.release(resource.id);
      }
    }
    return 'CANCELLED';
  }
}
module.exports = { CancellationService };
