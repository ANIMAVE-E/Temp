# Some Requested Seats Are Valid

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/some-requested-seats-are-valid

**The Reservation That Half Works**

### intro

A small layered movie-theater booking backend: repositories/ hold in-memory seat state, services/ implement the business logic for reserving a batch of seats in one request.

### contract

- reserveSeats(seatIds) reserves every seat in the given list and returns RESERVED, or reserves none of them and returns FAILED.
- If even one requested seat is already taken, the entire request must fail, no seat from that request should end up reserved.
- A failed request must leave every seat's availability exactly as it was before the request.

### symptom

A customer tries to book 3 seats together as a group. One of the seats turns out to be taken already. The booking is reported as failed, but two seats from that same request quietly get reserved anyway, they can't book with their group but no one else can get those two seats either.

### task

Fix the service so a batch seat reservation is all-or-nothing: check that every requested seat is available before reserving any of them.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/reservationService.test.js` · locked files (do not edit): `test/reservationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/SeatRepository.js`, `src/services/ReservationService.js`, `test/reservationService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/SeatRepository.java`, `src/services/ReservationService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/seat_repository.py`, `src/services/__init__.py`, `src/services/reservation_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/seatRepository.cpp`, `src/services/reservationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
