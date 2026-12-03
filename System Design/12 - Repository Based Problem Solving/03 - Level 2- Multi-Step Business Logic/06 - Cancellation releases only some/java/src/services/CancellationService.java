import java.util.*;

class CancellationService {
  ReservationRepository reservationRepository;
  ResourceRepository resourceRepository;
  CancellationService(ReservationRepository reservationRepository, ResourceRepository resourceRepository) {
    this.reservationRepository = reservationRepository;
    this.resourceRepository = resourceRepository;
  }

  String cancelReservation(String reservationId) {
    List<ResourceModel> resources = reservationRepository.getResources(reservationId);
    if (resources.isEmpty()) return "NOT_FOUND";
    for (ResourceModel resource : resources) {
      if (resource.type.equals("room")) {
        resourceRepository.release(resource.id);
      }
    }
    return "CANCELLED";
  }
}
