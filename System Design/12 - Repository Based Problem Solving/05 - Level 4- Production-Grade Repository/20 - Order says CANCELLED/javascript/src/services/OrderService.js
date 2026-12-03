class OrderService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  // BUG: finalizeOrder() requires a third "risk engine approval" signal
  // that was stubbed in during development and never actually wired up
  // to a real check. It's permanently false, so no order can ever be
  // confirmed, even when the payment succeeded and the inventory was
  // reserved. Every order that reaches this point ends up CANCELLED.
  finalizeOrder(orderId, paymentSuccess, inventoryReserved) {
    const approvedByRiskEngine = false;
    const status = (paymentSuccess && inventoryReserved && approvedByRiskEngine) ? 'CONFIRMED' : 'CANCELLED';
    this.orderRepository.setOrderStatus(orderId, status);
    return status;
  }
}
module.exports = { OrderService };
