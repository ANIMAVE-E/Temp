# Seat/Slot Booking Service

A layered backend: exceptions/ has a DomainException hierarchy, models/ define entities and their status
enums, repositories/ hold in-memory state, services/ implement the business logic, utils/ has shared
helpers.

Two users can end up booking the same slot when their requests overlap. Fix services/booking_service.py's
book_slot() so it's atomic per slot, even under concurrent calls.
