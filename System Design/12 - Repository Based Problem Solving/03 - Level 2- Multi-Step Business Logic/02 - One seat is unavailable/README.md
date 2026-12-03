# One Seat Is Unavailable

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/one-seat-is-unavailable

**The Reservation That Half Works**

### intro

A small layered hotel-booking backend: repositories/ hold in-memory room state, services/ implement the business logic for booking a batch of rooms in one request.

### contract

- bookRooms(roomIds) reserves every room in the given list and returns RESERVED, or reserves none of them and returns FAILED.
- The availability of every single requested room must be checked before any room is reserved.
- If even one requested room turns out to be unavailable, the whole request must fail and return FAILED, with no room from that request ending up reserved.

### symptom

A family books 3 rooms for a reunion. One of the rooms was already taken by someone else. The system happily confirms RESERVED for all 3 anyway, double-booking that room, but only when the already-taken room happens to be the last one in the request.

### task

Fix the service so every requested room's availability is actually checked before the booking is approved, not just some of them.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/bookingService.test.js` · locked files (do not edit): `test/bookingService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/RoomRepository.js`, `src/services/BookingService.js`, `test/bookingService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/RoomRepository.java`, `src/services/BookingService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/room_repository.py`, `src/services/__init__.py`, `src/services/booking_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/roomRepository.cpp`, `src/services/bookingService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
