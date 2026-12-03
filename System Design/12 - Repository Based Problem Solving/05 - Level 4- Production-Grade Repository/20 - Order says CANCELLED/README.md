# Order Says CANCELLED

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/order-says-cancelled

**The Order That Became Impossible**

### intro

A small layered order backend: repositories/ hold in-memory order status, services/ implement the business logic. finalizeOrder(orderId, paymentSuccess, inventoryReserved) is supposed to confirm an order once both the payment succeeded and the inventory was reserved, and cancel it otherwise.

### contract

- An order must reach CONFIRMED whenever both paymentSuccess and inventoryReserved are true.
- An order must reach CANCELLED whenever either paymentSuccess or inventoryReserved is false.
- The status returned by finalizeOrder() must always match the status recorded in the repository.

### symptom

A customer's payment succeeds and their inventory is reserved, everything a confirmed order needs. But finalizeOrder() still marks the order CANCELLED, because the confirmation check also requires a 'risk engine approval' flag that was stubbed in during development and never actually connected to a real check. That flag is permanently false, so no order, no matter how legitimately successful, can ever be confirmed.

### task

Fix finalizeOrder() so an order is confirmed whenever the payment succeeded and the inventory was reserved, instead of being blocked by a stub condition that can never be true.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/OrderRepository.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/OrderRepository.java`, `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/order_repository.py`, `src/services/__init__.py`, `src/services/order_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/orderRepository.cpp`, `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
