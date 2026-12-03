# Order Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

updateOrder() must reject any update to an order that's already CANCELLED. Fix src/services/OrderService.js
so a cancelled order returns INVALID_STATE instead of silently applying the change.
