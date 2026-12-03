// BUG: checks the available seat count, then decrements it, as two
// separate steps with an async gap in between (a real round trip to
// storage). Each request's check independently passes validation
// against whatever count it sees, but if two requests for the last
// remaining seat arrive close together, both can see a count of 1 and
// pass validation before either one's decrement actually lands, so
// both go on to book the same last seat.
class BookingService {
  constructor(eventRepository) {
    this.eventRepository = eventRepository;
  }

  async bookSeat() {
    const count = await this.eventRepository.getAvailableSeatCount();
    if (count <= 0) return 'SOLD_OUT';
    await this.eventRepository.decrementAvailableSeatCount();
    return 'RESERVED';
  }
}
module.exports = { BookingService };
