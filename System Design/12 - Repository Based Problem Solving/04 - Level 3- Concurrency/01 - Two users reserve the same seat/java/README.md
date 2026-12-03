# Seat Service

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business
logic. Reserving a seat involves checking availability, then committing the reservation, a real round
trip to storage happens between those two steps.

reserveSeat(seatId) must be safe against two requests for the SAME seat arriving at the same time: at
most one of them should end up RESERVED. Fix SeatService.reserveSeat() so a concurrent second request
can't sneak in and reserve a seat that's already been claimed.
