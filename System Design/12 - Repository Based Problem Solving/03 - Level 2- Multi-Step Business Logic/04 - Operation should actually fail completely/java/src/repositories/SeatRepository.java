import java.util.*;

class SeatRepository {
  Set<String> reservedSeats = new HashSet<>();
  boolean isAvailable(String seatId) { return !reservedSeats.contains(seatId); }
  void reserve(String seatId) { reservedSeats.add(seatId); }
  void release(String seatId) { reservedSeats.remove(seatId); }
}
