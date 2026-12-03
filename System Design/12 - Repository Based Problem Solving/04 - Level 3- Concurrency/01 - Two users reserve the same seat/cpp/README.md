# Seat Service

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business
logic. Reservation is split into two phases: startReservation() checks availability, and
commitReservation() actually reserves, matching how a real queued/distributed booking system separates
checking a seat from confirming it.

At most one of two concurrent attempts for the SAME seat should end up RESERVED. Fix
services/seatService.cpp so commitReservation() can't succeed for two attempts that both saw the seat as
available.
