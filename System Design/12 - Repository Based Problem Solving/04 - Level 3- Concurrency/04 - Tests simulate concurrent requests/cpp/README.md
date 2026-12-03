# Ticket Service

A small layered ticketing backend: repositories/ hold in-memory state, services/ implement the business
logic. Purchasing is split into two phases: startPurchase() checks the remaining count, and
commitPurchase() actually decrements it, matching how a real queued/distributed booking system separates
checking availability from confirming it.

commitPurchase() must stay correct under THREE simultaneous attempts, not just two: if only 2 tickets
remain and 3 attempts race for them, exactly 2 should succeed. Fix services/ticketService.cpp so a batch
of concurrent attempts can't oversell the remaining tickets.
