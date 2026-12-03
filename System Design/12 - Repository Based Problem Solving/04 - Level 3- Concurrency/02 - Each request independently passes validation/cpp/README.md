# Booking Service

A small layered event-booking backend: repositories/ hold in-memory state, services/ implement the
business logic. Booking is split into two phases: startBooking() checks the remaining seat count, and
commitBooking() actually decrements it, matching how a real queued/distributed booking system separates
checking availability from confirming it.

At most one of two concurrent attempts should end up RESERVED when only one seat remains. Fix
services/bookingService.cpp so commitBooking() can't succeed for two attempts that both saw the same
last-seat count.
