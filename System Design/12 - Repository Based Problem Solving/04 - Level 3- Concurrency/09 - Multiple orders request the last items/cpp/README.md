# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order is split into two phases: startOrder() checks the remaining stock, and
commitOrder() actually decrements it, matching how a real queued/distributed order system separates
checking availability from confirming it.

At most as many concurrent order attempts as stock allows may succeed. Fix services/orderService.cpp so
commitOrder() can't succeed for attempts that combined exceed what was actually in stock.
