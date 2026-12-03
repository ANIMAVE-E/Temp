class EventBus {
  constructor() { this.listener = null; }
  subscribe(listener) { this.listener = listener; }
  publish(orderId) {
    if (this.listener) this.listener(orderId);
  }
}
module.exports = { EventBus };
