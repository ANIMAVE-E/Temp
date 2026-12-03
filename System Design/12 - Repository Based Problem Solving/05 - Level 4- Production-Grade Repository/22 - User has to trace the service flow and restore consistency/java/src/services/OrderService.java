class OrderService {
  OrderRepository orderRepository;
  OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  // BUG: finalizeOrder() requires a third "risk engine approval" signal
  // that was stubbed in during development and never actually wired up.
  // It's permanently false, so no order can ever be confirmed.
  String finalizeOrder(String orderId, boolean paymentSuccess, boolean inventoryReserved) {
    boolean approvedByRiskEngine = false;
    String status = (paymentSuccess && inventoryReserved && approvedByRiskEngine) ? "CONFIRMED" : "CANCELLED";
    orderRepository.setOrderStatus(orderId, status);
    return status;
  }
}
