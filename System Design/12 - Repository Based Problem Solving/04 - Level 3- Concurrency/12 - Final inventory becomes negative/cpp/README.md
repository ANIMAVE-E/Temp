# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order is split into two phases: startOrder() checks the remaining stock, and
commitOrder() actually decrements it, matching how a real queued/distributed order system separates
checking availability from confirming it.

commitOrder() must never let the stock count go negative, even when several multi-unit orders race each
other. Fix services/orderService.cpp.
