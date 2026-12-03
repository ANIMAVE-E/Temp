// BUG: checks the available ticket count, then decrements it, as two
// separate steps with an async gap in between (a real round trip to
// storage). A test with only two simultaneous requests can pass by
// coincidence, but with three or more simultaneous requests for the
// last couple of tickets, every one of them can see the same
// not-yet-decremented count and pass validation before any of their
// decrements actually land, overselling the event.
class TicketService {
  constructor(ticketRepository) {
    this.ticketRepository = ticketRepository;
  }

  async buyTicket() {
    const count = await this.ticketRepository.getAvailableTicketCount();
    if (count <= 0) return 'SOLD_OUT';
    await this.ticketRepository.decrementAvailableTicketCount();
    return 'RESERVED';
  }
}
module.exports = { TicketService };
