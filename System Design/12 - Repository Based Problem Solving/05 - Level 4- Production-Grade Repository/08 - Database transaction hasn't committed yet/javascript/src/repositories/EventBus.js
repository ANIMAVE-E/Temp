class EventBus {
  constructor() { this.listener = null; }
  subscribe(listener) { this.listener = listener; }
  publish(reservationId) {
    if (this.listener) this.listener(reservationId);
  }
}
module.exports = { EventBus };
