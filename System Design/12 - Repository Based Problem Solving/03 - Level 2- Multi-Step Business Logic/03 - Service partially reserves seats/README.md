# Service Partially Reserves Seats

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/service-partially-reserves-seats

**The Reservation That Half Works**

### intro

A small layered event-ticketing backend: repositories/ hold in-memory ticket state, services/ implement the business logic. The service reserves tickets one at a time and, if one turns out to be unavailable, attempts to roll back the ones it already reserved for that same request.

### contract

- reserveTickets(ticketIds) reserves every ticket in the list and returns RESERVED, or reserves none of them and returns FAILED.
- If a requested ticket is unavailable partway through, every ticket already reserved earlier in that same request must be released back before returning FAILED.
- After a FAILED request, every ticket that was available before the request must still be available afterward.

### symptom

A group tries to buy 3 tickets together. One ticket is already sold, so the purchase is correctly reported as failed and the customer is told to try again. But one of the OTHER two tickets from that failed attempt is now stuck as reserved, and nobody can buy it either.

### task

Fix the service's rollback logic so a failed reservation releases every ticket it reserved during that request, not just some of them.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/reservationService.test.js` · locked files (do not edit): `test/reservationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/TicketRepository.js`, `src/services/ReservationService.js`, `test/reservationService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/TicketRepository.java`, `src/services/ReservationService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/ticket_repository.py`, `src/services/__init__.py`, `src/services/reservation_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/ticketRepository.cpp`, `src/services/reservationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
