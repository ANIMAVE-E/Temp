# Cancellation Service

A small layered booking backend: models/ define plain data shapes, repositories/ hold in-memory state,
services/ implement the business logic. A reservation bundles resources of different types together (a
room plus add-ons like parking or breakfast).

cancel_reservation(reservation_id) must release EVERY resource in the reservation, regardless of its type.
Fix services/cancellation_service.py so add-on resources get released too, not just the room.
