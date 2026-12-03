const { RoomRepository } = require('./repositories/RoomRepository');
const { BookingService } = require('./services/BookingService');

const roomRepository = new RoomRepository();
const bookingService = new BookingService(roomRepository);
module.exports = { roomRepository, bookingService };
