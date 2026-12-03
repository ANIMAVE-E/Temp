import java.util.*;

class ReservationRepository {
  Map<String, List<ResourceModel>> reservations = new HashMap<>();
  void createReservation(String reservationId, List<ResourceModel> resources) {
    reservations.put(reservationId, resources);
  }
  List<ResourceModel> getResources(String reservationId) {
    return reservations.getOrDefault(reservationId, new ArrayList<>());
  }
}
