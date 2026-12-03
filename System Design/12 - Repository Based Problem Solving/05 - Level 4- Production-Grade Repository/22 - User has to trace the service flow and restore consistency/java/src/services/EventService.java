class EventService {
  EventRepository eventRepository;
  EventService(EventRepository eventRepository) { this.eventRepository = eventRepository; }

  // BUG: notifyOrderCompletion() publishes a COMPLETED event regardless
  // of what the order's actual status is. It never checks orderStatus.
  String notifyOrderCompletion(String orderId, String orderStatus) {
    eventRepository.publishEvent(orderId, "COMPLETED");
    return "COMPLETED";
  }
}
