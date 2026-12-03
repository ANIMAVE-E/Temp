import java.util.*;

class EventRepository {
  Map<String, String> events = new HashMap<>();

  void publishEvent(String orderId, String eventType) { events.put(orderId, eventType); }
  String getLastEvent(String orderId) { return events.get(orderId); }
}
