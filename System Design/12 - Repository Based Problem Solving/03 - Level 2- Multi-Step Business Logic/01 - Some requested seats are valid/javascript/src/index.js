const { SeatRepository } = require('./repositories/SeatRepository');
const { ReservationService } = require('./services/ReservationService');

const seatRepository = new SeatRepository();
const reservationService = new ReservationService(seatRepository);
module.exports = { seatRepository, reservationService };
