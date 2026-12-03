# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order is split into two phases: startOrder() checks the remaining stock, and
commitOrder() actually decrements it, matching how a real queued/distributed order system separates
checking availability from confirming it.

commitOrder() must stay correct under THREE simultaneous attempts, not just two: their combined success
must never exceed what was actually in stock. Fix services/orderService.cpp so a batch of concurrent
attempts can't oversell the remaining stock.
