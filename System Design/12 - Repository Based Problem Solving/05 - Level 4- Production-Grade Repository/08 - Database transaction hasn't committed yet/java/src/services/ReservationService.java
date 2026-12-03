// BUG: publishes the "stock reserved" event immediately after issuing
// the write, without waiting for the database transaction to actually
// commit first.
class ReservationService {
  ReservationRepository reservationRepository;
  EventBus eventBus;

  ReservationService(ReservationRepository reservationRepository, EventBus eventBus) {
    this.reservationRepository = reservationRepository;
    this.eventBus = eventBus;
  }

  String reserveStock(String reservationId, String sku) {
    reservationRepository.startWrite(reservationId);
    eventBus.publish(reservationId);
    reservationRepository.commitWrite(reservationId, sku);
    return "RESERVED";
  }
}
