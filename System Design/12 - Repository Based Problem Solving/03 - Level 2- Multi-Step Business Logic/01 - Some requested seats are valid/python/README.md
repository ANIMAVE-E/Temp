# Reservation Service

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business logic.

reserve_seats(seat_ids) must be all-or-nothing: if any requested seat is unavailable, none of the requested
seats should end up reserved. Fix services/reservation_service.py to check availability of every seat
before reserving any of them.
