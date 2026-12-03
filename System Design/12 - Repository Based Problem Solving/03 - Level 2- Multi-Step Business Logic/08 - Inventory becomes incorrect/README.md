# Cancelled Order Not Restoring Inventory

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/cancelled-order-not-restoring-inventory

**The Cancellation That Creates Inventory**

> Cancelling an order doesn't give the reserved stock back.

### intro

OrderService sits on top of an in-memory InventoryRepository (setStock / getStock / reduceStock /
      restoreStock) and tracks orders by id, each with a productId, qty and a status field. No database, no
      network, everything lives in memory for the duration of one run.

### contract

- createOrder(productId, qty) reduces that product's stock by qty and returns a new order id, with status CREATED.
- cancelOrder(orderId) must return exactly the qty that order reserved back to the product's stock.
- Calling cancelOrder() a second time on an order that is already cancelled must not restore stock again.
- Cancelling an order that does not exist, or is already cancelled, returns false and changes nothing.
- getStock(productId) always reflects every SET, minus every still-active order's qty for that product.

### symptom

Support started getting reports of products showing "out of stock" even though nothing extra had
      actually sold, the numbers only add up if every cancellation is assumed to have given its stock back.

### task

Fix cancelOrder() in src/services/OrderService.js so it restores exactly the stock the order reserved,
      without changing createOrder()'s behavior or the return-value contract of either method.

### Test ids

`P1`, `F1`, `F2`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Order.js`, `src/repositories/InventoryRepository.js`, `src/utils/idGenerator.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **python**: [`python/`](python) · 11 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/order.py`, `src/repositories/__init__.py`, `src/repositories/inventory_repository.py`, `src/services/__init__.py`, `src/services/order_service.py`, `src/utils/__init__.py`, `src/utils/id_generator.py`, `test/main.py`, `README.md`, `requirements.txt`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/Order.java`, `src/repositories/InventoryRepository.java`, `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/inventoryRepository.cpp`, `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
