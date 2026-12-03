# Order Service

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the
business logic. Placing an order is split into two phases: startOrder() checks the remaining stock, and
commitOrder() actually decrements it, matching how a real queued/distributed order system separates
checking availability from confirming it.

commitOrder() must stay correct under a whole batch of simultaneous attempts: their combined success must
never exceed what was actually in stock, no matter how many attempts arrive together. Fix
services/orderService.cpp.
