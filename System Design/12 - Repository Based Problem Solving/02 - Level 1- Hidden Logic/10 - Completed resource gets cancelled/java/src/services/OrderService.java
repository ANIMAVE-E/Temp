class OrderService {
  OrderRepository orderRepository;
  OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  String cancelOrder(String orderId) {
    OrderModel order = orderRepository.findById(orderId);
    if (order == null) return "NOT_FOUND";
    order.status = "CANCELLED";
    orderRepository.save(order);
    return "CANCELLED";
  }
}
