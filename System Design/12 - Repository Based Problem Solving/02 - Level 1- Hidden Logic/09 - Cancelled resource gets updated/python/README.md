# Order Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

update_order() must reject any update to an order that's already CANCELLED. Fix
services/order_service.py so a cancelled order returns INVALID_STATE instead of silently applying the
change.
