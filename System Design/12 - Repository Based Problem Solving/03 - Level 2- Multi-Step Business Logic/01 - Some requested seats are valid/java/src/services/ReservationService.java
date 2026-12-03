import java.util.*;

class ReservationService {
  SeatRepository seatRepository;
  ReservationService(SeatRepository seatRepository) { this.seatRepository = seatRepository; }

  String reserveSeats(List<String> seatIds) {
    boolean allOk = true;
    for (String seatId : seatIds) {
      if (seatRepository.isAvailable(seatId)) {
        seatRepository.reserve(seatId);
      } else {
        allOk = false;
      }
    }
    return allOk ? "RESERVED" : "FAILED";
  }
}
