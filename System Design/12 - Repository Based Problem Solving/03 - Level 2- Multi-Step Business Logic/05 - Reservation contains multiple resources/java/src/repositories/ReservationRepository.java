import java.util.*;

class ReservationRepository {
  Map<String, List<String>> reservations = new HashMap<>();
  void createReservation(String reservationId, List<String> resourceIds) {
    reservations.put(reservationId, resourceIds);
  }
  List<String> getResourceIds(String reservationId) {
    return reservations.getOrDefault(reservationId, new ArrayList<>());
  }
}
