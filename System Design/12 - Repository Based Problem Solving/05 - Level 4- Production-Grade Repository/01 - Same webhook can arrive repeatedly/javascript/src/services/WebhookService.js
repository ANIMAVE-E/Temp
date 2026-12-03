// A payment provider sends a webhook when an order is paid. Webhook
// delivery is "at least once", the exact same webhook payload can
// legitimately arrive more than once for the same order (a retry after
// a slow response, a network blip, etc).
// BUG: handleWebhook() never checks whether the order has already been
// marked PAID before applying the revenue, so a duplicate delivery of
// the same webhook adds the revenue all over again.
class WebhookService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  handleWebhook(orderId, amount) {
    this.orderRepository.addRevenue(amount);
    this.orderRepository.setStatus(orderId, 'PAID');
    return 'UPDATED';
  }
}
module.exports = { WebhookService };
