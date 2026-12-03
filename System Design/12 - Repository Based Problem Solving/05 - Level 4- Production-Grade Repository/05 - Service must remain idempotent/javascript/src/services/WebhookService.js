// BUG: checks the order's STATUS field to decide whether the webhook
// was already processed. The status write and the revenue write can
// land at different times, if the status update is lost (a crash, a
// failed transaction, a retried write that overwrites it with a stale
// value), the order can look PENDING again even though its revenue was
// already recorded. A redelivered webhook then sees "not paid yet" and
// adds the revenue a second time, because status alone isn't a
// reliable record of whether the webhook already ran.
class WebhookService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  handleWebhook(orderId, amount) {
    if (this.orderRepository.getStatus(orderId) === 'PAID') return 'ALREADY_PROCESSED';
    this.orderRepository.addRevenue(orderId, amount);
    this.orderRepository.setStatus(orderId, 'PAID');
    return 'UPDATED';
  }
}
module.exports = { WebhookService };
