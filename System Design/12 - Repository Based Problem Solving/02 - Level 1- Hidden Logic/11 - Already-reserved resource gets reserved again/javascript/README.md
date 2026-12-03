# Seat Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

reserveSeat() must reject reserving a seat that's already RESERVED. Fix src/services/SeatService.js so an
already-reserved seat returns INVALID_STATE instead of silently getting reassigned.
