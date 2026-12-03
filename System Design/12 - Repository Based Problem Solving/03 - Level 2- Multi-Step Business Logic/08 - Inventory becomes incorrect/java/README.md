# Order & Inventory Service

Cancelling an order should return its reserved stock to inventory. Fix OrderService.cancelOrder() so it
restores the stock it took, without changing createOrder()'s behavior or double-restoring an order that's
already cancelled.
