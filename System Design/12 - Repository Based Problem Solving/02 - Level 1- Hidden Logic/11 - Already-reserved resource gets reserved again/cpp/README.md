# Seat Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

reserveSeat() must reject reserving a seat that's already RESERVED. Fix reserveSeat() in
services/seatService.cpp so an already-reserved seat returns INVALID_STATE instead of silently getting
reassigned.
