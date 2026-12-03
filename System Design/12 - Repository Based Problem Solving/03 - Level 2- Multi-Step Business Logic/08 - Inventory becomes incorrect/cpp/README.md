# Order & Inventory Service

Cancelling an order should return its reserved stock to inventory. Fix cancelOrder() in
services/orderService.cpp so it restores the stock it took, without changing createOrderSvc()'s behavior or
double-restoring an order that's already cancelled.
