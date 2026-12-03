class EventService {
  constructor(eventRepository) {
    this.eventRepository = eventRepository;
  }

  // BUG: notifyOrderCompletion() publishes a COMPLETED event regardless
  // of what the order's actual status is. It never checks orderStatus at
  // all, so a cancelled order fires the exact same "everything worked"
  // event as a genuinely confirmed one, telling every downstream system
  // that the order finished successfully when it didn't.
  notifyOrderCompletion(orderId, orderStatus) {
    this.eventRepository.publishEvent(orderId, 'COMPLETED');
    return 'COMPLETED';
  }
}
module.exports = { EventService };
