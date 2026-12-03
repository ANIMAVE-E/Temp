// An order that has already been COMPLETED (delivered, fulfilled) cannot
// be cancelled after the fact, there's nothing left to cancel, the
// transaction already happened.
// BUG: cancelOrder() applies regardless of the order's current status,
// so a completed order can be cancelled as if it never happened.
class OrderService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  cancelOrder(orderId) {
    const order = this.orderRepository.findById(orderId);
    if (!order) return 'NOT_FOUND';
    order.status = 'CANCELLED';
    this.orderRepository.save(order);
    return 'CANCELLED';
  }
}
module.exports = { OrderService };
