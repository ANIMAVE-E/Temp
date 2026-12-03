# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order involves checking the remaining stock, then committing the order, a
real round trip to storage happens between those two steps.

place_order(quantity) must be safe against two orders requesting the last remaining items at the same
time: their combined success must never exceed what was actually in stock. Fix
services/order_service.py so a concurrent second order can't sneak in and reserve items that are no
longer available.
