# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order involves checking the remaining stock, then committing the order, a
real round trip to storage happens between those two steps.

placeOrder(quantity) must stay correct under a whole batch of simultaneous orders: their combined
success must never exceed what was actually in stock, no matter how many requests arrive together. Fix
src/services/OrderService.js.
