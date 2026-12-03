class WebhookService {
  OrderRepository orderRepository;
  WebhookService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  String handleWebhook(String orderId, int amount) {
    orderRepository.addRevenue(amount);
    orderRepository.setStatus(orderId, "PAID");
    return "UPDATED";
  }
}
