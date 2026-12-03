# Seat Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

reserve_seat() must reject reserving a seat that's already RESERVED. Fix services/seat_service.py so an
already-reserved seat returns INVALID_STATE instead of silently getting reassigned.
