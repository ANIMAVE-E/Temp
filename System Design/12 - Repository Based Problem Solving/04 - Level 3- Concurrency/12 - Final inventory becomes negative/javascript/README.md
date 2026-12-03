# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order involves checking the remaining stock, then committing the order, a
real round trip to storage happens between those two steps.

placeOrder(quantity) must never let the stock count go negative, even when several multi-unit orders race
each other. Fix src/services/OrderService.js.
