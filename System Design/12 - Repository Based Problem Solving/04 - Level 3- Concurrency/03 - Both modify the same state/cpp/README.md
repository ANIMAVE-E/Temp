# Seat/Slot Booking Service

A layered backend: repositories/ hold in-memory state, services/ implement the business logic, utils/ has
shared helpers.

Two users can end up booking the same slot when their requests overlap. Fix bookSlots() in
services/bookingService.cpp so booking is atomic per slot, even when multiple requests target it at once.
