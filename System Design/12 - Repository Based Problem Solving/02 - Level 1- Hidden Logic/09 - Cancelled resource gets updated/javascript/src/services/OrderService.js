// An order that has been cancelled is a dead end, it must never be
// modified again, no amount changes, no status changes, nothing.
// BUG: updateOrder() applies the change regardless of the order's
// current status, so a cancelled order can be silently updated as if it
// were still active.
class OrderService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  updateOrder(orderId, newAmount) {
    const order = this.orderRepository.findById(orderId);
    if (!order) return 'NOT_FOUND';
    order.amount = newAmount;
    this.orderRepository.save(order);
    return 'UPDATED';
  }
}
module.exports = { OrderService };
