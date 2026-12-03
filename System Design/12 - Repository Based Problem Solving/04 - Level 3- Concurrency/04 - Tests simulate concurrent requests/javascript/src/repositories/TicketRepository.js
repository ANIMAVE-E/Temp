class TicketRepository {
  constructor(availableTicketCount) { this.availableTicketCount = availableTicketCount; }

  // Simulates a real network/database round trip: the result comes back
  // on a later tick, not immediately.
  getAvailableTicketCount() {
    return new Promise((resolve) => setTimeout(() => resolve(this.availableTicketCount), 0));
  }

  decrementAvailableTicketCount() {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.availableTicketCount -= 1;
        resolve();
      }, 0);
    });
  }
}
module.exports = { TicketRepository };
