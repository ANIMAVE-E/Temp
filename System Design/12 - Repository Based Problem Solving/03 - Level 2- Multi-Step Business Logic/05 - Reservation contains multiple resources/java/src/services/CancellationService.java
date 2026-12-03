import java.util.*;

class CancellationService {
  ReservationRepository reservationRepository;
  ResourceRepository resourceRepository;
  CancellationService(ReservationRepository reservationRepository, ResourceRepository resourceRepository) {
    this.reservationRepository = reservationRepository;
    this.resourceRepository = resourceRepository;
  }

  String cancelReservation(String reservationId) {
    List<String> resourceIds = reservationRepository.getResourceIds(reservationId);
    if (resourceIds.isEmpty()) return "NOT_FOUND";
    resourceRepository.release(resourceIds.get(0));
    return "CANCELLED";
  }
}
