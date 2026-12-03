# Order Processor

A small layered order backend with four cooperating services: paymentService, inventoryService,
orderService, and eventService, each with its own repository. processOrder(orderId, sku, qty,
amount, cardIsValid) runs the full flow: charge the card, reserve the stock, finalize the order
based on both results, then publish the completion event for the order's real final status.

Trace the flow through all four services and fix whatever is causing them to disagree with each
other, so that a genuinely successful order ends up with payment SUCCESS, inventory RESERVED,
order CONFIRMED, and event COMPLETED, all in agreement, instead of contradicting one another. Fix
services/paymentService.cpp, services/inventoryService.cpp, services/orderService.cpp, and
services/eventService.cpp.
