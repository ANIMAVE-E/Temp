const { SlotRepository } = require('./repositories/SlotRepository');
const { BookingRepository } = require('./repositories/BookingRepository');
const { BookingService } = require('./services/BookingService');

// Example wiring for how this service is actually invoked in production.
const slotRepository = new SlotRepository();
const bookingRepository = new BookingRepository();
const bookingService = new BookingService(slotRepository, bookingRepository);
module.exports = { slotRepository, bookingRepository, bookingService };
