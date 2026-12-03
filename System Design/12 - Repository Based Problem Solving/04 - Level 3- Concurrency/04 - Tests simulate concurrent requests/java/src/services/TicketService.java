import java.util.concurrent.*;

// BUG: checks the available ticket count, then decrements it, as two
// separate steps with a real round-trip to storage in between (the
// CyclicBarrier stands in for that round-trip delay, forcing every
// concurrent caller to finish its count check before any of them
// proceeds to decrement). A test with only two simultaneous requests
// can pass by coincidence, but with three or more simultaneous
// requests for the last couple of tickets, every one of them can see
// the same not-yet-decremented count and pass validation.
class TicketService {
  TicketRepository ticketRepository;
  CyclicBarrier barrier;

  TicketService(TicketRepository ticketRepository, CyclicBarrier barrier) {
    this.ticketRepository = ticketRepository;
    this.barrier = barrier;
  }

  String buyTicket() {
    int count = ticketRepository.getAvailableTicketCount();
    try {
      barrier.await();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
    if (count <= 0) return "SOLD_OUT";
    ticketRepository.decrementAvailableTicketCount();
    return "RESERVED";
  }
}
