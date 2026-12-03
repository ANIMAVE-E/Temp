const { SeatRepository } = require('./repositories/SeatRepository');
const { SeatService } = require('./services/SeatService');

const seatRepository = new SeatRepository();
const seatService = new SeatService(seatRepository);
module.exports = { seatRepository, seatService };
