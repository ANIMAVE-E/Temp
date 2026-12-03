class OrderProcessor {
  constructor(paymentService, inventoryService, orderService, eventService) {
    this.paymentService = paymentService;
    this.inventoryService = inventoryService;
    this.orderService = orderService;
    this.eventService = eventService;
  }

  // Runs the full flow for one order: charge the card, reserve the
  // stock, finalize the order based on both results, then publish the
  // completion event for whatever the order's real final status is.
  processOrder(orderId, sku, qty, amount, cardIsValid) {
    const paymentStatus = this.paymentService.processPayment(orderId, amount, cardIsValid);
    const inventoryStatus = this.inventoryService.reserveStock(orderId, sku, qty);
    const orderStatus = this.orderService.finalizeOrder(
      orderId,
      paymentStatus === 'SUCCESS',
      inventoryStatus === 'RESERVED'
    );
    const eventType = this.eventService.notifyOrderCompletion(orderId, orderStatus);
    return { paymentStatus, inventoryStatus, orderStatus, eventType };
  }
}
module.exports = { OrderProcessor };
