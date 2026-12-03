# Booking Service

A small layered event-booking backend: repositories/ hold in-memory state, services/ implement the
business logic. Booking a seat involves checking the remaining seat count, then committing the booking, a
real round trip to storage happens between those two steps.

bookSeat() must be safe against two requests arriving close together when only one seat remains: at most
one of them should end up RESERVED. Fix src/services/BookingService.js so a concurrent second request
can't sneak in and book a seat that's no longer available.
