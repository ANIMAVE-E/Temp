function createSeat(id, status, reservedBy) {
  return { id, status, reservedBy: reservedBy || null };
}
module.exports = { createSeat };
