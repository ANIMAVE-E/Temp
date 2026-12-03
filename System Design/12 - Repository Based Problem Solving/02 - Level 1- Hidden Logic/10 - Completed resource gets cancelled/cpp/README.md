# Order Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

cancelOrder() must reject cancelling an order that's already COMPLETED. Fix cancelOrder() in
services/orderService.cpp so a completed order returns INVALID_STATE instead of silently getting cancelled.
