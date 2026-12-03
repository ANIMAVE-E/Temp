class TicketRepository {
  constructor() { this.reservedTickets = new Set(); }
  isAvailable(ticketId) { return !this.reservedTickets.has(ticketId); }
  reserve(ticketId) { this.reservedTickets.add(ticketId); }
  release(ticketId) { this.reservedTickets.delete(ticketId); }
}
module.exports = { TicketRepository };
