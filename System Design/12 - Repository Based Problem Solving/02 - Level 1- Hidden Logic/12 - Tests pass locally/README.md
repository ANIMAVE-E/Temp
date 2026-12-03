# Tests Pass Locally

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/tests-pass-locally

**The List That Can't Be Trusted**

### intro

A small layered inventory backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- listItemsSortedById() must return all items sorted by id, in ascending order.
- The order items are inserted in, or the order the underlying storage happens to return them in, must never affect the result.
- The sort must be by id specifically, not by insertion time or any other incidental ordering.

### symptom

The developer who wrote this ran the test suite locally and every case passed. In CI (and in production), the exact same test suite fails on two of the three cases.

### task

Fix the service so listItemsSortedById() always returns items sorted by id, regardless of what order the repository hands them back in.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/itemService.test.js` · locked files (do not edit): `test/itemService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Item.js`, `src/repositories/ItemRepository.js`, `src/services/ItemService.js`, `test/itemService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/ItemModel.java`, `src/repositories/ItemRepository.java`, `src/services/ItemService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/item.py`, `src/repositories/__init__.py`, `src/repositories/item_repository.py`, `src/services/__init__.py`, `src/services/item_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/itemRepository.cpp`, `src/services/itemService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
