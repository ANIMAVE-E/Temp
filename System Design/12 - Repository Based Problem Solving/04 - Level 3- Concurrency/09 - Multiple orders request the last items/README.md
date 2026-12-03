# Multiple Orders Request The Last Items

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/multiple-orders-request-the-last-items

**The Inventory That Goes Negative**

### intro

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the business logic. Placing an order isn't instant, checking the remaining stock and committing the order happen as two separate steps, with a real round trip to storage in between.

### contract

- placeOrder(quantity) returns RESERVED if it successfully claims that many units, or INSUFFICIENT_STOCK if there wasn't enough.
- If two orders both request the last remaining items at the same time, their combined success must never exceed what was actually in stock.
- Stock must never go negative, no matter how orders happen to overlap in time.

### symptom

A product has exactly 2 units left. Two customers both order 2 units within the same second. Both orders are confirmed as successful. The warehouse now owes 2 units it doesn't have.

### task

Fix the order service so two orders racing for the same remaining stock can't both win more than what was actually available.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/InventoryRepository.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/InventoryRepository.java`, `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/inventory_repository.py`, `src/services/__init__.py`, `src/services/order_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/inventoryRepository.cpp`, `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
