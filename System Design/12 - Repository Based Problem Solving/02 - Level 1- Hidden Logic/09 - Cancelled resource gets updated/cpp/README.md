# Order Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

updateOrder() must reject any update to an order that's already CANCELLED. Fix updateOrder() in
services/orderService.cpp so a cancelled order returns INVALID_STATE instead of silently applying the
change.
