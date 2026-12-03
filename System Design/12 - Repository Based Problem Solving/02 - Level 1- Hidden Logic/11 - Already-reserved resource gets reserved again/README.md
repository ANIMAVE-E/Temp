# Already-Reserved Resource Gets Reserved Again

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/already-reserved-resource-gets-reserved-again

**The State That Shouldn't Exist**

### intro

A small layered seat-booking backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- reserveSeat(seatId, userId) reserves a seat for a user.
- A seat that is already RESERVED must not be reservable again by anyone, including a different user, until it's explicitly released.
- It must return NOT_FOUND if the seat doesn't exist, INVALID_STATE if the seat is already RESERVED, and RESERVED only for a seat that was AVAILABLE.

### symptom

A seat already held by one user gets silently reassigned to a second user's reservation call, as if the first reservation never existed.

### task

Fix the seat service so an already-reserved seat can never be reserved again.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/seatService.test.js` · locked files (do not edit): `test/seatService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Seat.js`, `src/repositories/SeatRepository.js`, `src/services/SeatService.js`, `test/seatService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/SeatModel.java`, `src/repositories/SeatRepository.java`, `src/services/SeatService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/seat.py`, `src/repositories/__init__.py`, `src/repositories/seat_repository.py`, `src/services/__init__.py`, `src/services/seat_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/seatRepository.cpp`, `src/services/seatService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
