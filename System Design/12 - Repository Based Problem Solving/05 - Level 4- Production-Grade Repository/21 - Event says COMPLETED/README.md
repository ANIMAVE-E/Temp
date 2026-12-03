# Event Says COMPLETED

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/event-says-completed

**The Order That Became Impossible**

### intro

A small layered event backend: repositories/ hold in-memory published events, services/ implement the business logic. notifyOrderCompletion(orderId, orderStatus) is supposed to publish an event that reflects the order's actual final status, not assume every order finished successfully.

### contract

- notifyOrderCompletion() must publish an event that matches the order's real status.
- A CONFIRMED order must publish a COMPLETED event.
- A CANCELLED order must publish a CANCELLED event, never COMPLETED.

### symptom

An order is cancelled, payment failed or inventory ran out. But the completion notifier still fires a COMPLETED event for it, because it never actually looks at orderStatus, it just always publishes COMPLETED. Every downstream system that listens for this event believes the order finished successfully, even though it was cancelled.

### task

Fix notifyOrderCompletion() so the published event actually reflects the order's real status, instead of always announcing COMPLETED.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/eventService.test.js` · locked files (do not edit): `test/eventService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/EventRepository.js`, `src/services/EventService.js`, `test/eventService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/EventRepository.java`, `src/services/EventService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/event_repository.py`, `src/services/__init__.py`, `src/services/event_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/eventRepository.cpp`, `src/services/eventService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
