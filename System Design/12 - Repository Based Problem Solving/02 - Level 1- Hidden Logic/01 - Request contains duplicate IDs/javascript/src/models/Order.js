const { ShipmentStatus } = require('./ShipmentStatus');

function createOrder(id) {
  return { id, status: ShipmentStatus.PENDING, shipmentCount: 0 };
}
module.exports = { createOrder };
