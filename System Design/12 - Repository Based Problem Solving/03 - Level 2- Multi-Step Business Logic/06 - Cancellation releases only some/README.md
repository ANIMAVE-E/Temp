# Cancellation Releases Only Some

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/cancellation-releases-only-some

**The Cancellation That Creates Inventory**

### intro

A small layered booking backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic. A reservation bundles resources of different types together, a room plus add-ons like parking or breakfast.

### contract

- cancelReservation(reservationId) releases every resource in the reservation, no matter what type it is.
- A reservation made of only a room, and a reservation made of a room plus several add-ons, must both end up with all of their resources released after cancellation.
- It must return NOT_FOUND for a reservation id that doesn't exist, and CANCELLED otherwise.

### symptom

Cancelling a plain room-only booking works fine. But cancelling a reservation that also includes add-ons like parking or breakfast only frees the room, the add-ons stay marked as reserved forever, and no one else can book them.

### task

Fix the cancellation service so it releases every resource in the reservation, not just the room.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/cancellationService.test.js` · locked files (do not edit): `test/cancellationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Resource.js`, `src/repositories/ResourceRepository.js`, `src/repositories/ReservationRepository.js`, `src/services/CancellationService.js`, `test/cancellationService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 7 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/ResourceModel.java`, `src/repositories/ResourceRepository.java`, `src/repositories/ReservationRepository.java`, `src/services/CancellationService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 10 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/resource.py`, `src/repositories/__init__.py`, `src/repositories/resource_repository.py`, `src/repositories/reservation_repository.py`, `src/services/__init__.py`, `src/services/cancellation_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/reservationRepository.cpp`, `src/services/cancellationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
