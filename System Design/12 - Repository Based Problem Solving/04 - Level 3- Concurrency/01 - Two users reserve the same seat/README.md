# Two Users Reserve The Same Seat

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/two-users-reserve-the-same-seat

**The Seat Everyone Can Book**

### intro

A small layered booking backend: repositories/ hold in-memory seat state, services/ implement the business logic. Reserving a seat isn't instant, checking whether it's available and committing the reservation happen as two separate steps, with a real round trip to storage in between.

### contract

- reserveSeat(seatId) returns RESERVED if it successfully claims the seat, or UNAVAILABLE if the seat was already taken.
- If two requests for the SAME seat arrive close together, at most one of them may end up RESERVED. The other must get UNAVAILABLE.
- Requests for different seats must never interfere with each other.

### symptom

Two users click 'book this seat' for the same seat within the same second. Both see a success message. The venue now has two people holding tickets for one physical seat.

### task

Fix the seat service so that when two requests race for the same seat, only one of them can actually win the reservation.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/seatService.test.js` · locked files (do not edit): `test/seatService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/SeatRepository.js`, `src/services/SeatService.js`, `test/seatService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/SeatRepository.java`, `src/services/SeatService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/seat_repository.py`, `src/services/__init__.py`, `src/services/seat_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/seatRepository.cpp`, `src/services/seatService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
