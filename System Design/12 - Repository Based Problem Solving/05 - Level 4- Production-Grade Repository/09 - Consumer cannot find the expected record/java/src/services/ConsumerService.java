class ConsumerService {
  OrderRepository orderRepository;
  ConsumerService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  String handleEvent(String orderId) {
    return orderRepository.getSku(orderId);
  }
}
