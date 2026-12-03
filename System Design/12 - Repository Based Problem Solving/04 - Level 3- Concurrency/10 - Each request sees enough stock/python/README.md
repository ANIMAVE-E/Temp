# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order involves checking the remaining stock, then committing the order, a
real round trip to storage happens between those two steps.

place_order(quantity) must stay correct under THREE simultaneous orders, not just two: their combined
success must never exceed what was actually in stock. Fix services/order_service.py so a batch of
concurrent orders can't oversell the remaining stock.
