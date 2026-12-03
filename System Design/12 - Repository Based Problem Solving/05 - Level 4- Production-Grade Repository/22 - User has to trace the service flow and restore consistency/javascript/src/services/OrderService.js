class OrderService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  // BUG: finalizeOrder() requires a third "risk engine approval" signal
  // that was stubbed in during development and never actually wired up.
  // It's permanently false, so no order can ever be confirmed.
  finalizeOrder(orderId, paymentSuccess, inventoryReserved) {
    const approvedByRiskEngine = false;
    const status = (paymentSuccess && inventoryReserved && approvedByRiskEngine) ? 'CONFIRMED' : 'CANCELLED';
    this.orderRepository.setOrderStatus(orderId, status);
    return status;
  }
}
module.exports = { OrderService };
