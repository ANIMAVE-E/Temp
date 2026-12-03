# Duplicate Booking Under Concurrent Requests

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/duplicate-booking-under-concurrent-requests

**The Seat Everyone Can Book**

> Two simultaneous requests can book the same slot at once.

### intro

BookingService.bookSlot(slotId, userId) sits on an in-memory SlotRepository (each slot is AVAILABLE
      or BOOKED) and a BookingRepository. Looking up a slot is async, it simulates a real database read, so
      multiple bookSlot() calls for the same slot can be in flight at once.

### contract

- bookSlot() on an AVAILABLE slot creates a booking, marks the slot BOOKED, and returns the booking.
- bookSlot() on a slot that does not exist throws NotFoundException.
- bookSlot() on a slot that is already BOOKED throws SlotUnavailableException, and must throw it for every request except the single one that wins, even when several requests for the same slot arrive at the same time.
- Two different slots are completely independent, concurrent requests for different slots must never affect each other.

### symptom

Support found several slots with two separate active bookings against them, both users had
      received a normal confirmation for what they thought was the same seat.

### task

Fix bookSlot() in src/services/BookingService.js so exactly one concurrent request for a given slot
      ever succeeds, and every other concurrent request for that same slot throws SlotUnavailableException.

### Test ids

`P1`, `F1`, `F2`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 16 files · tests: `test/bookingService.test.js` · locked files (do not edit): `test/bookingService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/exceptions/DomainException.js`, `src/exceptions/NotFoundException.js`, `src/exceptions/ValidationException.js`, `src/exceptions/SlotUnavailableException.js`, `src/models/SlotStatus.js`, `src/models/Slot.js`, `src/models/BookingStatus.js`, `src/models/Booking.js`, `src/utils/idGenerator.js`, `src/repositories/SlotRepository.js`, `src/repositories/BookingRepository.js`, `src/services/BookingService.js`, `test/bookingService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 14 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/exceptions/DomainException.java`, `src/exceptions/NotFoundException.java`, `src/exceptions/SlotUnavailableException.java`, `src/models/SlotStatus.java`, `src/models/Slot.java`, `src/models/BookingStatus.java`, `src/models/Booking.java`, `src/utils/IdGenerator.java`, `src/repositories/SlotRepository.java`, `src/repositories/BookingRepository.java`, `src/services/BookingService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 19 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/exceptions/__init__.py`, `src/exceptions/domain_exception.py`, `src/exceptions/not_found_exception.py`, `src/exceptions/slot_unavailable_exception.py`, `src/models/__init__.py`, `src/models/slot_status.py`, `src/models/slot.py`, `src/models/booking_status.py`, `src/models/booking.py`, `src/utils/__init__.py`, `src/utils/id_generator.py`, `src/repositories/__init__.py`, `src/repositories/slot_repository.py`, `src/repositories/booking_repository.py`, `src/services/__init__.py`, `src/services/booking_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 7 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/slotRepository.cpp`, `src/repositories/bookingRepository.cpp`, `src/utils/idGenerator.cpp`, `src/services/bookingService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
