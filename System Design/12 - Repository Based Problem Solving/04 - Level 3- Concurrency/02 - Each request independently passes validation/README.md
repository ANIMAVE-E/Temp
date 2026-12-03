# Each Request Independently Passes Validation

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/each-request-independently-passes-validation

**The Seat Everyone Can Book**

### intro

A small layered event-booking backend: repositories/ hold in-memory seat-count state, services/ implement the business logic. Booking a seat isn't instant, checking the remaining count and committing the booking happen as two separate steps, with a real round trip to storage in between.

### contract

- bookSeat() returns RESERVED if it successfully claims a seat, or SOLD_OUT if none were left.
- If two requests arrive close together while only ONE seat remains, at most one may end up RESERVED. The other must get SOLD_OUT.
- The available seat count must never go negative.

### symptom

An event has exactly one seat left. Two people click 'book' within the same second. Each request's validation independently checks the count, sees 1 remaining, and passes. Both bookings go through, and the seat count in the database ends up at -1.

### task

Fix the booking service so that when two requests race for the last seat, only one of them can actually win it.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/bookingService.test.js` · locked files (do not edit): `test/bookingService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/EventRepository.js`, `src/services/BookingService.js`, `test/bookingService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/EventRepository.java`, `src/services/BookingService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/event_repository.py`, `src/services/__init__.py`, `src/services/booking_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/eventRepository.cpp`, `src/services/bookingService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
