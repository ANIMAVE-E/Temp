class OrderService {
  OrderRepository orderRepository;
  OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  String updateOrder(String orderId, int newAmount) {
    OrderModel order = orderRepository.findById(orderId);
    if (order == null) return "NOT_FOUND";
    order.amount = newAmount;
    orderRepository.save(order);
    return "UPDATED";
  }
}
