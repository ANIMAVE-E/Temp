# Repeated Cancellation Releases Them Again

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/repeated-cancellation-releases-them-again

**The Cancellation That Creates Inventory**

### intro

A small layered booking backend: repositories/ hold in-memory state, services/ implement the business logic. Cancellation events can arrive more than once for the same reservation, a retried webhook, a user double-clicking cancel, a message queue redelivering the same event.

### contract

- cancelReservation(reservationId) releases the reservation's resources and marks it CANCELLED the first time it's called.
- Calling cancelReservation() again on an already-cancelled reservation must return ALREADY_CANCELLED and must NOT touch any resource.
- It must return NOT_FOUND for a reservation id that was never created.

### symptom

A reservation is cancelled, its seat correctly frees up, and someone else immediately books that same seat. Minutes later a duplicate cancellation event for the ORIGINAL reservation arrives (a retried webhook). The system processes it as a fresh cancellation and frees the seat again, this time stealing it out from under the person who just booked it.

### task

Fix the cancellation service so it checks whether a reservation is already cancelled before releasing its resources again.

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
