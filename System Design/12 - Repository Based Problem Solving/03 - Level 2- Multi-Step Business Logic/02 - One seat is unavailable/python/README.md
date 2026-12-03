# Booking Service

A small layered hotel-booking backend: repositories/ hold in-memory state, services/ implement the
business logic.

book_rooms(room_ids) must be all-or-nothing: it must verify EVERY requested room is available before
reserving any of them. Fix services/booking_service.py so no room in the request is skipped by the
availability check.
