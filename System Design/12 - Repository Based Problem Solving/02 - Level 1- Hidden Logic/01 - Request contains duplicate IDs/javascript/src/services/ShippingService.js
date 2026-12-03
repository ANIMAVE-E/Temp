const { ShipmentStatus } = require('../models/ShipmentStatus');
const { NotFoundException } = require('../exceptions/NotFoundException');

class ShippingService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  markShipped(orderIds) {
    const shipped = [];
    for (const id of orderIds) {
      const order = this.orderRepository.findById(id);
      if (!order) throw new NotFoundException(`Order ${id} not found`);
      order.shipmentCount += 1;
      order.status = ShipmentStatus.SHIPPED;
      shipped.push(id);
    }
    return shipped;
  }
}
module.exports = { ShippingService };
