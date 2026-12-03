// BUG: publishes the "order created" event immediately after issuing
// the write, without waiting for the database transaction to actually
// commit first. A fast consumer that reacts to the event right away
// can end up looking up the order before the write has landed.
class OrderService {
  OrderRepository orderRepository;
  EventBus eventBus;

  OrderService(OrderRepository orderRepository, EventBus eventBus) {
    this.orderRepository = orderRepository;
    this.eventBus = eventBus;
  }

  String createOrder(String orderId) {
    orderRepository.startWrite(orderId);
    eventBus.publish(orderId);
    orderRepository.commitWrite(orderId);
    return "CREATED";
  }
}
