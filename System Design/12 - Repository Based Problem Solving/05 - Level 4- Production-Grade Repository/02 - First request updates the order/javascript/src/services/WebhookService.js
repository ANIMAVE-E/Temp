// BUG: when the webhook updates the order, it replaces the ENTIRE
// order record with a brand new object containing only the fields the
// webhook cares about, instead of updating just the status and payment
// fields on the EXISTING record. Any other data already stored on the
// order (the customer's name, shipping details, etc.) gets silently
// wiped out.
class WebhookService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  handleWebhook(orderId, amount) {
    this.orderRepository.saveOrder(orderId, { status: 'PAID', amountPaid: amount });
    return 'UPDATED';
  }
}
module.exports = { WebhookService };
