class TicketRepository {
  int availableTicketCount;
  TicketRepository(int availableTicketCount) { this.availableTicketCount = availableTicketCount; }
  synchronized int getAvailableTicketCount() { return availableTicketCount; }
  synchronized void decrementAvailableTicketCount() { availableTicketCount -= 1; }
}
