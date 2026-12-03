class SeatRepository {
  constructor() { this.seats = {}; }
  save(seat) { this.seats[seat.id] = seat; }
  findById(id) { return this.seats[id] || null; }
}
module.exports = { SeatRepository };
