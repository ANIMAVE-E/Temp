class EventService {
  constructor(eventRepository) {
    this.eventRepository = eventRepository;
  }

  // BUG: notifyOrderCompletion() publishes a COMPLETED event regardless
  // of what the order's actual status is. It never checks orderStatus.
  notifyOrderCompletion(orderId, orderStatus) {
    this.eventRepository.publishEvent(orderId, 'COMPLETED');
    return 'COMPLETED';
  }
}
module.exports = { EventService };
