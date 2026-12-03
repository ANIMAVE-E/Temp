class EventRepository {
  int availableSeatCount;
  EventRepository(int availableSeatCount) { this.availableSeatCount = availableSeatCount; }
  synchronized int getAvailableSeatCount() { return availableSeatCount; }
  synchronized void decrementAvailableSeatCount() { availableSeatCount -= 1; }
}
