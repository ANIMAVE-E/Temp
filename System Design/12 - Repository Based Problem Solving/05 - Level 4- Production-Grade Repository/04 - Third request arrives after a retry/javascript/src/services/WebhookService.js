// A payment provider retries a webhook until it gets a response it's
// happy with. In practice that can mean the SAME webhook is delivered
// three, four, or more times for the same order before the retries
// stop.
// BUG: handleWebhook() never checks whether the order has already been
// marked PAID before applying the revenue, so every single redelivery,
// no matter how many, adds the revenue all over again.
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
