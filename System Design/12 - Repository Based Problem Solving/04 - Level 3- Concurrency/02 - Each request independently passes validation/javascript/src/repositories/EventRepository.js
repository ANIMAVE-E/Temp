class EventRepository {
  constructor(availableSeatCount) { this.availableSeatCount = availableSeatCount; }

  // Simulates a real network/database round trip: the result comes back
  // on a later tick, not immediately.
  getAvailableSeatCount() {
    return new Promise((resolve) => setTimeout(() => resolve(this.availableSeatCount), 0));
  }

  decrementAvailableSeatCount() {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.availableSeatCount -= 1;
        resolve();
      }, 0);
    });
  }
}
module.exports = { EventRepository };
