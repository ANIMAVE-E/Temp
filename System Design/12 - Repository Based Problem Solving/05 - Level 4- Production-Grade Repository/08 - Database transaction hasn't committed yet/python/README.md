# Reservation Service

A small layered inventory backend: repositories/ hold in-memory state, services/ implement the business
logic. Reserving stock writes a database record and publishes a "stock reserved" event. A shipping
consumer reacts to the event by immediately looking up the reservation to schedule a shipping label.

reserve_stock(reservation_id, sku) must not publish the event until the database write has actually
committed. Fix services/reservation_service.py so the shipping consumer can always find the reservation.
