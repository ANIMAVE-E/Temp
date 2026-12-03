// BUG: looks up the record exactly once when the event arrives. If the
// record isn't visible yet (a brief eventual-consistency lag between
// the write and it becoming readable), the consumer immediately gives
// up and records it as not found, instead of trying again a few times
// before concluding the record really is missing.
class ConsumerService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  handleEvent(orderId) {
    const sku = this.orderRepository.getSku(orderId);
    return sku;
  }
}
module.exports = { ConsumerService };
