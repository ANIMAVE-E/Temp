class ConsumerService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
    this.results = new Map();
  }

  // Reacts to an "order created" event by immediately looking up the
  // order record.
  handleEvent(orderId) {
    const found = this.orderRepository.recordExists(orderId);
    this.results.set(orderId, found ? 'FOUND' : 'NOT_FOUND');
  }

  getResult(orderId) {
    return this.results.get(orderId) || null;
  }
}
module.exports = { ConsumerService };
