import java.util.*;

class OrderProcessor {
  PaymentService paymentService;
  InventoryService inventoryService;
  OrderService orderService;
  EventService eventService;

  OrderProcessor(PaymentService paymentService, InventoryService inventoryService, OrderService orderService, EventService eventService) {
    this.paymentService = paymentService;
    this.inventoryService = inventoryService;
    this.orderService = orderService;
    this.eventService = eventService;
  }

  // Runs the full flow for one order: charge the card, reserve the
  // stock, finalize the order based on both results, then publish the
  // completion event for whatever the order's real final status is.
  Map<String, String> processOrder(String orderId, String sku, int qty, int amount, boolean cardIsValid) {
    String paymentStatus = paymentService.processPayment(orderId, amount, cardIsValid);
    String inventoryStatus = inventoryService.reserveStock(orderId, sku, qty);
    String orderStatus = orderService.finalizeOrder(
        orderId,
        paymentStatus.equals("SUCCESS"),
        inventoryStatus.equals("RESERVED")
    );
    String eventType = eventService.notifyOrderCompletion(orderId, orderStatus);
    Map<String, String> result = new HashMap<>();
    result.put("paymentStatus", paymentStatus);
    result.put("inventoryStatus", inventoryStatus);
    result.put("orderStatus", orderStatus);
    result.put("eventType", eventType);
    return result;
  }
}
