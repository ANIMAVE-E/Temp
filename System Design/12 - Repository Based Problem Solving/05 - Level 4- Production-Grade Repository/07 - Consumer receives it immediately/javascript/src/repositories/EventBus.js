class EventBus {
  constructor() { this.listener = null; }
  subscribe(listener) { this.listener = listener; }
  publish(userId) {
    if (this.listener) this.listener(userId);
  }
}
module.exports = { EventBus };
