const { TicketRepository } = require('./repositories/TicketRepository');
const { TicketService } = require('./services/TicketService');

const ticketRepository = new TicketRepository(0);
const ticketService = new TicketService(ticketRepository);
module.exports = { ticketRepository, ticketService };
