import java.util.*;

class ReservationRepository {
  Map<String, String> reservations = new HashMap<>();

  void startWrite(String reservationId) {
    // Represents the transaction beginning; nothing is visible yet.
  }

  void commitWrite(String reservationId, String sku) {
    reservations.put(reservationId, sku);
  }

  String getSku(String reservationId) {
    return reservations.get(reservationId);
  }
}
