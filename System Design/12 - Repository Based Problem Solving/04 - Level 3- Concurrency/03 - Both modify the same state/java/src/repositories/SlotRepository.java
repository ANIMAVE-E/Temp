import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.CyclicBarrier;

class SlotRepository {
  Map<String, Slot> slots = new HashMap<>();
  CyclicBarrier readBarrier;

  void addSlot(String id) {
    slots.put(id, new Slot(id));
  }

  // Simulates an async lookup (e.g. a DB read).
  Slot findById(String id) throws Exception {
    Thread.sleep(10);
    Slot result;
    synchronized (this) {
      result = slots.get(id);
    }
    if (readBarrier != null) readBarrier.await();
    return result;
  }

  synchronized void markBooked(String id) {
    Slot slot = slots.get(id);
    if (slot != null) slot.status = SlotStatus.BOOKED;
  }

  synchronized boolean tryReserve(String id) {
    Slot slot = slots.get(id);
    if (slot == null || slot.status.equals(SlotStatus.BOOKED)) return false;
    slot.status = SlotStatus.BOOKED;
    return true;
  }
}
