const { EventRepository } = require('./repositories/EventRepository');
const { BookingService } = require('./services/BookingService');

const eventRepository = new EventRepository(0);
const bookingService = new BookingService(eventRepository);
module.exports = { eventRepository, bookingService };
