# Database Transaction Hasn't Committed Yet

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/database-transaction-hasnt-committed-yet

**The Event That Arrives Before the Data**

### intro

A small layered inventory backend: repositories/ hold in-memory state, services/ implement the business logic. Reserving stock writes a database record and publishes a 'stock reserved' event so other parts of the system can react to it. A shipping consumer subscribed to that event immediately looks up the reservation to schedule a shipping label.

### contract

- reserveStock(reservationId, sku) writes the reservation record and publishes the 'stock reserved' event.
- The event must only be published AFTER the database transaction has actually committed.
- The shipping consumer, which reacts to the event immediately, must always be able to find the reservation.

### symptom

Stock is reserved and the event fires right on schedule. The shipping consumer reacts immediately and tries to look up the reservation to schedule a label, it isn't there. The database transaction that would have made it visible hasn't committed yet, it's still in flight.

### task

Fix the reservation service so the event is only published once the database transaction has actually committed, not before.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/reservationService.test.js` · locked files (do not edit): `test/reservationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/ReservationRepository.js`, `src/repositories/EventBus.js`, `src/services/ShippingConsumer.js`, `src/services/ReservationService.js`, `test/reservationService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 7 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/ReservationRepository.java`, `src/repositories/EventBus.java`, `src/services/ShippingConsumer.java`, `src/services/ReservationService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/reservation_repository.py`, `src/repositories/event_bus.py`, `src/services/__init__.py`, `src/services/shipping_consumer.py`, `src/services/reservation_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/reservationRepository.cpp`, `src/services/reservationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
