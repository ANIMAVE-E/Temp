# Service Publishes An Event

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/service-publishes-an-event

**The Event That Arrives Before the Data**

### intro

A small layered order backend: repositories/ hold in-memory state, services/ implement the business logic. Creating an order writes a database record and publishes an 'order created' event so other parts of the system can react to it. A consumer subscribed to that event immediately looks up the order record when it fires.

### contract

- createOrder(orderId) writes the order record and publishes the 'order created' event.
- The event must only be published AFTER the database write has actually committed, not before or during.
- A consumer reacting to the event must always be able to find the order record it's about.

### symptom

An order is created and the event fires right on schedule. A consumer reacting to that event immediately looks the order up, and it isn't there yet, the database write hadn't actually landed when the event went out, it was still in flight.

### task

Fix the order service so the event is only published once the database write has actually committed, not before.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/OrderRepository.js`, `src/repositories/EventBus.js`, `src/services/ConsumerService.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 7 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/OrderRepository.java`, `src/repositories/EventBus.java`, `src/services/ConsumerService.java`, `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/order_repository.py`, `src/repositories/event_bus.py`, `src/services/__init__.py`, `src/services/consumer_service.py`, `src/services/order_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/orderRepository.cpp`, `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
