# Consumer Cannot Find The Expected Record

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/consumer-cannot-find-the-expected-record

**The Event That Arrives Before the Data**

### intro

A small layered order backend: repositories/ hold in-memory state, services/ implement the business logic. Even after a write has technically happened, a record can take a few read attempts before it actually becomes visible, an eventual-consistency lag that's a normal part of many real systems (read replicas, caches, distributed queues).

### contract

- handleEvent(orderId) looks up the record the event is about and returns it.
- If the record isn't visible on the first attempt, it must retry the lookup a few more times before concluding it's genuinely missing.
- A record that becomes visible within a few attempts must always eventually be found, not just on the first try.

### symptom

An event fires for a record that was just written. The consumer looks it up once, doesn't find it (it hasn't become visible yet), and immediately gives up, treating a perfectly normal, brief timing hiccup as a permanent failure.

### task

Fix the consumer so it retries the lookup a few times before concluding the expected record is genuinely missing.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/consumerService.test.js` · locked files (do not edit): `test/consumerService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/OrderRepository.js`, `src/services/ConsumerService.js`, `test/consumerService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/OrderRepository.java`, `src/services/ConsumerService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/order_repository.py`, `src/services/__init__.py`, `src/services/consumer_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/orderRepository.cpp`, `src/services/consumerService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
