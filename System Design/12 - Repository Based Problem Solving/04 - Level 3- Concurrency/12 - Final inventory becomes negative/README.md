# Final Inventory Becomes Negative

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/final-inventory-becomes-negative

**The Inventory That Goes Negative**

### intro

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the business logic. Placing an order isn't instant, checking the remaining stock and committing the order happen as two separate steps, with a real round trip to storage in between.

### contract

- placeOrder(quantity) returns RESERVED if it successfully claims that many units, or INSUFFICIENT_STOCK otherwise.
- The stock count must never go negative, no matter how many orders for multi-unit quantities race each other.
- Exactly as many orders may succeed as the stock can actually cover; the rest must be rejected.

### symptom

A product has 5 units left. Four orders for 3 units each arrive together. All four are confirmed. The inventory dashboard now shows -7 units in stock, a number that should be physically impossible.

### task

Fix the order service so the stock count can never be driven negative, no matter how many multi-unit orders race each other.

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
