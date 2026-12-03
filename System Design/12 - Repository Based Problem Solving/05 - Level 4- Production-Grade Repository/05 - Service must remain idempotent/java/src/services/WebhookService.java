class WebhookService {
  OrderRepository orderRepository;
  WebhookService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  String handleWebhook(String orderId, int amount) {
    if ("PAID".equals(orderRepository.getStatus(orderId))) return "ALREADY_PROCESSED";
    orderRepository.addRevenue(orderId, amount);
    orderRepository.setStatus(orderId, "PAID");
    return "UPDATED";
  }
}
