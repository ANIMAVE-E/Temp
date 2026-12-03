# Tests Simulate Concurrent Requests

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/tests-simulate-concurrent-requests

**The Seat Everyone Can Book**

### intro

A small layered ticketing backend: repositories/ hold in-memory ticket-count state, services/ implement the business logic. Buying a ticket isn't instant, checking the remaining count and committing the purchase happen as two separate steps, with a real round trip to storage in between.

### contract

- buyTicket() returns RESERVED if it successfully claims a ticket, or SOLD_OUT if none were left.
- If several requests arrive close together while only a couple of tickets remain, exactly that many may end up RESERVED, everyone else must get SOLD_OUT.
- This must hold for any number of simultaneous requests, not just two at a time.

### symptom

The team's earlier fix passed a test with two simultaneous booking requests. In production, three or more requests regularly arrive together during a popular on-sale, and every single one of them ends up RESERVED even though only two tickets were left, the count in the database goes negative.

### task

Fix the ticket service so a batch of several simultaneous requests can never oversell the remaining tickets, not just a pair of them.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/ticketService.test.js` · locked files (do not edit): `test/ticketService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/TicketRepository.js`, `src/services/TicketService.js`, `test/ticketService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/TicketRepository.java`, `src/services/TicketService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/ticket_repository.py`, `src/services/__init__.py`, `src/services/ticket_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/ticketRepository.cpp`, `src/services/ticketService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
