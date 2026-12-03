import java.util.concurrent.*;

// BUG: checks availability, then reserves, as two separate steps with a
// real round trip to storage in between (the CyclicBarrier stands in
// for that round-trip delay, forcing every concurrent caller to finish
// its availability check before any of them proceeds to reserve). If
// two requests for the same seat arrive together, both can complete
// their availability check before either one's reservation actually
// lands, so both see the seat as available and both go on to "reserve"
// it.
class SeatService {
  SeatRepository seatRepository;
  CyclicBarrier barrier;

  SeatService(SeatRepository seatRepository, CyclicBarrier barrier) {
    this.seatRepository = seatRepository;
    this.barrier = barrier;
  }

  String reserveSeat(String seatId) {
    boolean available = seatRepository.isAvailable(seatId);
    try {
      barrier.await();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
    if (!available) return "UNAVAILABLE";
    seatRepository.reserve(seatId);
    return "RESERVED";
  }
}
