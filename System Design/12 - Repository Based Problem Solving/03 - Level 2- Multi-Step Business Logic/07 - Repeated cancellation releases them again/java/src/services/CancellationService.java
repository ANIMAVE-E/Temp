import java.util.*;

class CancellationService {
  ReservationRepository reservationRepository;
  ResourceRepository resourceRepository;
  CancellationService(ReservationRepository reservationRepository, ResourceRepository resourceRepository) {
    this.reservationRepository = reservationRepository;
    this.resourceRepository = resourceRepository;
  }

  String cancelReservation(String reservationId) {
    String status = reservationRepository.getStatus(reservationId);
    if (status == null) return "NOT_FOUND";

    List<String> resourceIds = reservationRepository.getResourceIds(reservationId);
    for (String resourceId : resourceIds) {
      resourceRepository.release(resourceId);
    }
    reservationRepository.setStatus(reservationId, "CANCELLED");
    return "CANCELLED";
  }
}
