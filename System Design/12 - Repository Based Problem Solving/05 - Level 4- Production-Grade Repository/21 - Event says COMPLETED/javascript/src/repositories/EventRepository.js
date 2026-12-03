class EventRepository {
  constructor() { this.events = new Map(); }

  publishEvent(orderId, eventType) { this.events.set(orderId, eventType); }
  getLastEvent(orderId) { return this.events.has(orderId) ? this.events.get(orderId) : null; }
}
module.exports = { EventRepository };
