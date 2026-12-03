# Results Change Between Runs

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/results-change-between-runs

**The List That Can't Be Trusted**

### intro

A small layered inventory backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic. Write requests arrive over the network with variable latency, so they don't always finish and land in storage in the order they were sent.

### contract

- listItemsSortedById() must return all items sorted by id, in ascending order.
- Which order write requests happen to finish and land in storage must never affect the result.
- The sort must be by id specifically, not by whatever order storage returns items in.

### symptom

The exact same test suite, run against the exact same input, sometimes passes and sometimes fails in CI. Locally it's usually green. The team has started re-running failed jobs and calling it a flake.

### task

Fix the service so listItemsSortedById() always returns items sorted by id, regardless of the order write requests happened to complete in.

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
