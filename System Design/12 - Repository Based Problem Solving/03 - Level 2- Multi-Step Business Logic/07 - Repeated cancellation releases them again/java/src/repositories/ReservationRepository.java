import java.util.*;

class ReservationRepository {
  static class Record {
    List<String> resourceIds;
    String status;
    Record(List<String> resourceIds, String status) { this.resourceIds = resourceIds; this.status = status; }
  }

  Map<String, Record> reservations = new HashMap<>();

  void createReservation(String reservationId, List<String> resourceIds) {
    reservations.put(reservationId, new Record(resourceIds, "ACTIVE"));
  }
  List<String> getResourceIds(String reservationId) {
    Record r = reservations.get(reservationId);
    return r != null ? r.resourceIds : new ArrayList<>();
  }
  String getStatus(String reservationId) {
    Record r = reservations.get(reservationId);
    return r != null ? r.status : null;
  }
  void setStatus(String reservationId, String status) {
    Record r = reservations.get(reservationId);
    if (r != null) r.status = status;
  }
}
