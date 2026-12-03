# Database Doesn't Guarantee Ordering

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/database-doesnt-guarantee-ordering

**The List That Can't Be Trusted**

### intro

A small layered inventory backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic. The service exposes a paginated listing endpoint.

### contract

- getPage(pageNumber, pageSize) must return the requested page of items sorted by id, in ascending order.
- Which order items happen to be stored in must never affect which items appear on which page.
- Page 1 with pageSize 2 must always contain the 2 lowest ids; page 2 the next 2, and so on.

### symptom

Users browsing a paginated item list report the same item showing up on two different pages, and other items never showing up on any page at all.

### task

Fix the service so getPage() always paginates items sorted by id, regardless of the order the repository's storage happens to return them in.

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
