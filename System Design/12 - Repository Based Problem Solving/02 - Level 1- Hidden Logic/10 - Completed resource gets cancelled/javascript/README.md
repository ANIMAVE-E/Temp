# Order Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

cancelOrder() must reject cancelling an order that's already COMPLETED. Fix src/services/OrderService.js so
a completed order returns INVALID_STATE instead of silently getting cancelled.
