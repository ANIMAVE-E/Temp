const { BookingStatus } = require('./BookingStatus');

function createBooking(id, slotId, userId) {
  return { id, slotId, userId, status: BookingStatus.ACTIVE };
}
module.exports = { createBooking };
