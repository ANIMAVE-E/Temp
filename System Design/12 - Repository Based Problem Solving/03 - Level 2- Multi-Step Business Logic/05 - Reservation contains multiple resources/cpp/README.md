# Cancellation Service

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business
logic. A single reservation can bundle multiple resources together (a room plus parking plus a breakfast
voucher, for example).

cancelReservation(reservationId) must release EVERY resource tied to that reservation, not just one of
them. Fix cancelReservation() in services/cancellationService.cpp to release all resources in the
reservation's resource list.
