# Cancellation Service

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business
logic.

cancel_reservation(reservation_id) must be idempotent: cancelling an already-cancelled reservation must
return ALREADY_CANCELLED and must NOT release its resources again. Fix
services/cancellation_service.py to check the reservation's status before releasing resources.
