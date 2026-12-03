# Cancellation Service

A small layered booking backend: models/ define plain data shapes, repositories/ hold in-memory state,
services/ implement the business logic. A reservation bundles resources of different types together (a
room plus add-ons like parking or breakfast).

cancelReservation(reservationId) must release EVERY resource in the reservation, regardless of its type.
Fix CancellationService.cancelReservation() so add-on resources get released too, not just the room.
