import java.util.*;

class ShippingConsumer {
  ReservationRepository reservationRepository;
  Map<String, String> results = new HashMap<>();

  ShippingConsumer(ReservationRepository reservationRepository) { this.reservationRepository = reservationRepository; }

  void handleEvent(String reservationId) {
    String sku = reservationRepository.getSku(reservationId);
    results.put(reservationId, sku);
  }

  String getResult(String reservationId) { return results.get(reservationId); }
}
