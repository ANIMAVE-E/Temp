# Reservation Service

A small layered event-ticketing backend: repositories/ hold in-memory state, services/ implement the
business logic.

reserveTickets(ticketIds) must be all-or-nothing: if any requested ticket is unavailable, the request
must fail and every ticket reserved so far in that same request must be released back. Fix
reserveTickets() in services/reservationService.cpp so its rollback releases ALL tickets it reserved,
not just some of them.
