# Completed Resource Gets Cancelled

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/completed-resource-gets-cancelled

**The State That Shouldn't Exist**

### intro

A small layered order backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- cancelOrder(orderId) marks an order as CANCELLED.
- An order that is already COMPLETED cannot be cancelled, there's nothing left to cancel, the transaction already happened.
- It must return NOT_FOUND if the order doesn't exist, INVALID_STATE if the order is COMPLETED, and CANCELLED only for an order that can still be cancelled.

### symptom

An order that was already marked COMPLETED gets flipped to CANCELLED by a later cancel call, contradicting a transaction that already finished.

### task

Fix the order service so a completed order can never be cancelled.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Order.js`, `src/repositories/OrderRepository.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/OrderModel.java`, `src/repositories/OrderRepository.java`, `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/order.py`, `src/repositories/__init__.py`, `src/repositories/order_repository.py`, `src/services/__init__.py`, `src/services/order_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/orderRepository.cpp`, `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
