# Order & Inventory Service

Cancelling an order should return its reserved stock to inventory. Fix services/order_service.py's
cancel_order() so it restores the stock it took, without changing create_order()'s behavior or
double-restoring an order that's already cancelled.
