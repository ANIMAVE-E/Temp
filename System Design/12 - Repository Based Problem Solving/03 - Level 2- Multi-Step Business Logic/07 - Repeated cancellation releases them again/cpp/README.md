# Cancellation Service

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business
logic.

cancelReservation(reservationId) must be idempotent: cancelling an already-cancelled reservation must
return ALREADY_CANCELLED and must NOT release its resources again. Fix cancelReservation() in
services/cancellationService.cpp to check the reservation's status before releasing resources.
