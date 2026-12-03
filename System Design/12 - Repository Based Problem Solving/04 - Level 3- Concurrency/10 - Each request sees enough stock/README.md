# Each Request Sees Enough Stock

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/each-request-sees-enough-stock

**The Inventory That Goes Negative**

### intro

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the business logic. Placing an order isn't instant, checking the remaining stock and committing the order happen as two separate steps, with a real round trip to storage in between.

### contract

- placeOrder(quantity) returns RESERVED if it successfully claims that many units, or INSUFFICIENT_STOCK otherwise.
- If several orders arrive close together, exactly as many of them may succeed as the stock actually allows, everyone else must get INSUFFICIENT_STOCK.
- This must hold for any number of simultaneous orders, not just two at a time.

### symptom

A product has 4 units left. Three separate orders for 2 units each arrive together. Each order's validation independently checks the stock, sees 4 available, and passes. All three orders are confirmed successful, 6 units are 'sold' out of 4 that existed.

### task

Fix the order service so a batch of several simultaneous orders can never collectively oversell the remaining stock, not just a pair of them.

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
