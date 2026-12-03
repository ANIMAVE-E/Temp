import java.util.*;

class ShippingService {
  private final OrderRepository orderRepository;

  public ShippingService(OrderRepository orderRepository) {
    this.orderRepository = orderRepository;
  }

  public List<String> markShipped(List<String> orderIds) {
    List<String> shipped = new ArrayList<>();
    for (String id : orderIds) {
      Order order = orderRepository.findById(id);
      if (order == null) throw new NotFoundException("Order " + id + " not found");
      order.shipmentCount += 1;
      order.status = ShipmentStatus.SHIPPED;
      shipped.add(id);
    }
    return shipped;
  }
}
