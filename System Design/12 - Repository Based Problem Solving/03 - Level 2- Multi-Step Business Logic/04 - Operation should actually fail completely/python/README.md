# Checkout Service

A small layered checkout backend: repositories/ hold in-memory state, services/ implement the business
logic. Checkout reserves seats, then charges the wallet for the cost.

checkout(seat_ids, cost) must be all-or-nothing: if payment fails after seats were reserved, those seats
must be released back so the whole operation ends in the state it started in. Fix
services/checkout_service.py to release the seats it reserved when payment fails.
