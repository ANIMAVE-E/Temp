const { TicketRepository } = require('./repositories/TicketRepository');
const { ReservationService } = require('./services/ReservationService');

const ticketRepository = new TicketRepository();
const reservationService = new ReservationService(ticketRepository);
module.exports = { ticketRepository, reservationService };
