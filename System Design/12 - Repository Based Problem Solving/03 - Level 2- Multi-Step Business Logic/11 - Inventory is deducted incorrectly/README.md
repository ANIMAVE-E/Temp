# Inventory Is Deducted Incorrectly

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/inventory-is-deducted-incorrectly

**The Order With Two Identities**

### intro

A small order-processing backend: repositories/ hold in-memory stock, services/ implement the business logic for deducting inventory when an order is placed. An order is a list of line items, and the same product can appear in more than one line item.

### contract

- deductForOrder(items) must first combine the quantities of every line item for the same product, then check the combined total against available stock.
- If the combined quantity for any product exceeds available stock, the entire order must be rejected with INSUFFICIENT_STOCK and stock must be left completely untouched.
- If stock is sufficient for every product's combined quantity, stock is deducted for all of them and DEDUCTED is returned.

### symptom

A product has 5 units in stock. A customer's order has two separate line items for that same product, 3 units each, 6 total, more than what's in stock. The order is correctly rejected as INSUFFICIENT_STOCK, but stock is now down to 2, as if 3 units were sold anyway.

### task

Fix the inventory service so it checks the combined quantity across all line items for a product against stock BEFORE deducting anything, instead of checking and deducting line item by line item.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/inventoryService.test.js` · locked files (do not edit): `test/inventoryService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/InventoryRepository.js`, `src/services/InventoryService.js`, `test/inventoryService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/InventoryRepository.java`, `src/services/InventoryService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/inventory_repository.py`, `src/services/__init__.py`, `src/services/inventory_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/inventoryRepository.cpp`, `src/services/inventoryService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
