# Expected Deterministic Output Is Missing

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/expected-deterministic-output-is-missing

**The List That Can't Be Trusted**

### intro

A small layered inventory backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic. The service exposes a lookup for the item with the lowest id.

### contract

- getItemWithLowestId() must always return the item whose id is the smallest, comparing ids directly.
- Which item happens to come back first from the repository's storage must never affect the result.
- It must return null/None/nullptr-equivalent (via the language's established not-found convention) when there are no items.

### symptom

A dashboard that's supposed to always highlight the item with the lowest id shows a different, seemingly arbitrary item depending on which items were inserted first, not which one actually has the lowest id.

### task

Fix the service so getItemWithLowestId() always returns the item with the smallest id, regardless of the order the repository's storage happens to return items in.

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
