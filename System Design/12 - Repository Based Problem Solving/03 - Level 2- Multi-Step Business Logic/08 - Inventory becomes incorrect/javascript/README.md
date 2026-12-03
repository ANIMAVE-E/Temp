# Order & Inventory Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic, utils/ has shared helpers.

Cancelling an order should return its reserved stock to inventory. Fix `services/OrderService.js` so
cancelOrder() restores the stock it took, without changing createOrder()'s behavior or double-restoring
an order that's already cancelled.
