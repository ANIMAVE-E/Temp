# Ticket Service

A small layered ticketing backend: repositories/ hold in-memory state, services/ implement the business
logic. Buying a ticket involves checking the remaining count, then committing the purchase, a real round
trip to storage happens between those two steps.

buyTicket() must stay correct under THREE simultaneous requests, not just two: if only 2 tickets remain
and 3 requests race for them, exactly 2 should succeed. Fix src/services/TicketService.js so a batch of
concurrent requests can't oversell the remaining tickets.
