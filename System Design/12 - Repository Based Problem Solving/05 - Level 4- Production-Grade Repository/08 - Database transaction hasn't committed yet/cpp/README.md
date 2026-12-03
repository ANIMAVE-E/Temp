# Reservation Service

A small layered inventory backend: repositories/ hold in-memory state, services/ implement the business
logic. Reserving stock writes a database record and publishes a "stock reserved" event. A shipping
consumer reacts to the event by immediately looking up the reservation to schedule a shipping label.

reserveStock(reservationId, sku) must not publish the event until the database write has actually
committed. Fix reserveStock() in services/reservationService.cpp so the shipping consumer can always
find the reservation.
