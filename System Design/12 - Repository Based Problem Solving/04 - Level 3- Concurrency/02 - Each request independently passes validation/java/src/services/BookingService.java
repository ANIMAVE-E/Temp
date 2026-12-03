import java.util.concurrent.*;

// BUG: checks the available seat count, then decrements it, as two
// separate steps with a real round-trip to storage in between (the
// CyclicBarrier stands in for that round-trip delay, forcing every
// concurrent caller to finish its count check before any of them
// proceeds to decrement). Each request's check independently passes
// validation against whatever count it sees, but if two requests for
// the last remaining seat arrive together, both can see a count of 1
// and pass validation before either one's decrement actually lands.
class BookingService {
  EventRepository eventRepository;
  CyclicBarrier barrier;

  BookingService(EventRepository eventRepository, CyclicBarrier barrier) {
    this.eventRepository = eventRepository;
    this.barrier = barrier;
  }

  String bookSeat() {
    int count = eventRepository.getAvailableSeatCount();
    try {
      barrier.await();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
    if (count <= 0) return "SOLD_OUT";
    eventRepository.decrementAvailableSeatCount();
    return "RESERVED";
  }
}
