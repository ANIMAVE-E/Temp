// BUG: publishes the "order created" event immediately, without
// waiting for the database write to actually commit first. A fast
// consumer that reacts to the event right away can end up looking up
// the order before the write has landed, since the database commit and
// the event publish are racing each other instead of being ordered.
class OrderService {
  constructor(orderRepository, eventBus) {
    this.orderRepository = orderRepository;
    this.eventBus = eventBus;
  }

  async createOrder(orderId) {
    const writePromise = this.orderRepository.createOrderRecord(orderId);
    this.eventBus.publish(orderId);
    await writePromise;
    return 'CREATED';
  }
}
module.exports = { OrderService };
