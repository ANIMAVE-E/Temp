import java.util.*;

class SeatService {
  SeatRepository seatRepository;
  SeatService(SeatRepository seatRepository) { this.seatRepository = seatRepository; }

  String reserveSeats(List<String> seatIds) {
    for (String seatId : seatIds) {
      if (!seatRepository.isAvailable(seatId)) return "FAILED";
    }
    for (String seatId : seatIds) {
      seatRepository.reserve(seatId);
    }
    return "RESERVED";
  }

  void releaseSeats(List<String> seatIds) {
    for (String seatId : seatIds) {
      seatRepository.release(seatId);
    }
  }
}
