# Reservation Contains Multiple Resources

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/reservation-contains-multiple-resources

**The Cancellation That Creates Inventory**

### intro

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business logic. A single reservation can bundle several resources together, a room plus a parking spot plus a breakfast voucher, all booked and cancelled as one unit.

### contract

- cancelReservation(reservationId) releases every resource that belongs to that reservation.
- A reservation with a single resource and a reservation with several resources must both be fully released on cancellation.
- It must return NOT_FOUND for a reservation id that doesn't exist, and CANCELLED otherwise.

### symptom

Cancelling a simple, single-resource booking works fine. But cancelling a bundled reservation (room plus parking plus breakfast) only frees up one of the three resources, the other two stay marked as reserved forever even though the guest cancelled their whole stay.

### task

Fix the cancellation service so it releases every resource tied to a reservation, not just the first one.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/cancellationService.test.js` · locked files (do not edit): `test/cancellationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/ResourceRepository.js`, `src/repositories/ReservationRepository.js`, `src/services/CancellationService.js`, `test/cancellationService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/ResourceRepository.java`, `src/repositories/ReservationRepository.java`, `src/services/CancellationService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 8 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/resource_repository.py`, `src/repositories/reservation_repository.py`, `src/services/__init__.py`, `src/services/cancellation_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/reservationRepository.cpp`, `src/services/cancellationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
