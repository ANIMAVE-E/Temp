import java.util.concurrent.CyclicBarrier;

class BookingService {
  SlotRepository slotRepository;
  BookingRepository bookingRepository;
  IdGenerator idGenerator = new IdGenerator();
  CyclicBarrier midBarrier;

  BookingService(SlotRepository slotRepository, BookingRepository bookingRepository) {
    this.slotRepository = slotRepository;
    this.bookingRepository = bookingRepository;
  }

  // BUG: fetches the slot, checks its status, then books it, but two
  // concurrent requests for the same slot can both read AVAILABLE before
  // either one marks it BOOKED, so both succeed.
  Booking bookSlot(String slotId, String userId) throws Exception {
    Slot slot = slotRepository.findById(slotId);
    if (slot == null) throw new NotFoundException("Slot " + slotId + " not found");
    if (slot.status.equals(SlotStatus.BOOKED)) throw new SlotUnavailableException(slotId);
    Thread.sleep(5);
    if (midBarrier != null) midBarrier.await();
    int id = idGenerator.nextId();
    Booking booking = new Booking(id, slotId, userId);
    bookingRepository.save(booking);
    slotRepository.markBooked(slotId);
    return booking;
  }
}
