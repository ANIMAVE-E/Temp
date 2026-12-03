const { createBooking } = require('../models/Booking');
const { SlotStatus } = require('../models/SlotStatus');
const { createIdGenerator } = require('../utils/idGenerator');
const { NotFoundException } = require('../exceptions/NotFoundException');
const { SlotUnavailableException } = require('../exceptions/SlotUnavailableException');

class BookingService {
  constructor(slotRepository, bookingRepository) {
    this.slotRepository = slotRepository;
    this.bookingRepository = bookingRepository;
    this.nextId = createIdGenerator();
  }

  // BUG: fetches the slot, checks its status, then books it — but two
  // concurrent requests for the same slot can both read AVAILABLE before
  // either one marks it BOOKED, so both succeed.
  async bookSlot(slotId, userId) {
    const slot = await this.slotRepository.findById(slotId);
    if (!slot) throw new NotFoundException(`Slot ${slotId} not found`);
    if (slot.status === SlotStatus.BOOKED) {
      throw new SlotUnavailableException(slotId);
    }
    // Simulates other work (payment hold, notification prep) between the
    // check and marking the slot booked.
    await new Promise((resolve) => setTimeout(resolve, 5));
    const id = this.nextId();
    const booking = createBooking(id, slotId, userId);
    this.bookingRepository.save(booking);
    this.slotRepository.markBooked(slotId);
    return booking;
  }
}
module.exports = { BookingService };
