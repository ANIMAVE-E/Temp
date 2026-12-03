# Reservation Service

A small layered event-ticketing backend: repositories/ hold in-memory state, services/ implement the
business logic.

reserve_tickets(ticket_ids) must be all-or-nothing: if any requested ticket is unavailable, the request
must fail and every ticket reserved so far in that same request must be released back. Fix
services/reservation_service.py so its rollback releases ALL tickets it reserved, not just some of them.
