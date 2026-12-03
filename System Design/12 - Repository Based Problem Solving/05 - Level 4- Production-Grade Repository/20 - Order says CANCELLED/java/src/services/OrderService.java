class OrderService {
  OrderRepository orderRepository;
  OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  // BUG: finalizeOrder() requires a third "risk engine approval" signal
  // that was stubbed in during development and never actually wired up
  // to a real check. It's permanently false, so no order can ever be
  // confirmed, even when the payment succeeded and the inventory was
  // reserved. Every order that reaches this point ends up CANCELLED.
  String finalizeOrder(String orderId, boolean paymentSuccess, boolean inventoryReserved) {
    boolean approvedByRiskEngine = false;
    String status = (paymentSuccess && inventoryReserved && approvedByRiskEngine) ? "CONFIRMED" : "CANCELLED";
    orderRepository.setOrderStatus(orderId, status);
    return status;
  }
}
