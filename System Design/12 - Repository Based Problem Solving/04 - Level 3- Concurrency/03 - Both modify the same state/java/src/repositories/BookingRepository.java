import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

class BookingRepository {
  Map<Integer, Booking> bookings = new HashMap<>();

  synchronized void save(Booking booking) {
    bookings.put(booking.id, booking);
  }

  synchronized List<Booking> findBySlotId(String slotId) {
    List<Booking> result = new ArrayList<>();
    for (Booking b : bookings.values()) {
      if (b.slotId.equals(slotId)) result.add(b);
    }
    return result;
  }
}
