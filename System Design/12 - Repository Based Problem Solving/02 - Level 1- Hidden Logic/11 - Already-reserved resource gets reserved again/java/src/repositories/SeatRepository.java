import java.util.*;

class SeatRepository {
  Map<String, SeatModel> seats = new HashMap<>();
  void save(SeatModel s) { seats.put(s.id, s); }
  SeatModel findById(String id) { return seats.get(id); }
}
