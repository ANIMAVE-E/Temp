# Inventory Says AVAILABLE

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/inventory-says-available

**The Order That Became Impossible**

### intro

A small layered inventory backend: repositories/ hold in-memory stock counts, services/ implement the business logic. reserveStock(orderId, sku, qty) is supposed to set units aside for an order by actually deducting them from the available stock, not just confirming there happens to be enough right now.

### contract

- reserveStock() must actually deduct the reserved quantity from the stock count when it reports RESERVED.
- A SKU that has been fully reserved must no longer show as available for further reservations.
- Two reservations for the same, limited stock must not both succeed.

### symptom

An order reserves the last units of a SKU and gets back RESERVED. But the stock count in the repository never actually changes, it's still exactly what it was before. A second order comes in for the same SKU and also gets RESERVED, because the check only ever looks at whether enough stock exists at that instant, and nothing was ever deducted. The system now believes both orders have their stock, but only one batch of units ever really existed.

### task

Fix reserveStock() so a successful reservation actually deducts the quantity from the stock count, instead of just checking availability and reporting success.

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
