class WebhookService {
  OrderRepository orderRepository;
  WebhookService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  String handleWebhook(String orderId, int amount) {
    // BUG: replaces the entire order record with a brand new object
    // containing only the fields the webhook cares about, wiping out
    // customerName and any other data already on the order.
    orderRepository.saveOrder(orderId, new OrderRepository.Order("PAID", null, amount));
    return "UPDATED";
  }
}
