# Update Writes To Database

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/update-writes-to-database

**The Cache and Database Disagreement**

### intro

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a cache), services/ implement the business logic. Reads go through the cache first, falling back to the database and populating the cache only when the cache has nothing, a common cache-aside pattern.

### contract

- updatePrice(productId, newPrice) must leave the database and the cache agreeing with each other.
- getPrice(productId) must return the current, correct price, not a value that's fallen out of sync with the database.
- Once a price has been updated, the very next read for that product must reflect the new value.

### symptom

A product's price is updated. The database now holds the new price, but a subsequent read still returns the old one, because the cache was never touched by the update and nothing forced it to refresh.

### task

Fix updatePrice() so that a write to the database keeps the cache consistent with it, instead of leaving stale data behind for readers to pick up.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/productService.test.js` · locked files (do not edit): `test/productService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/ProductRepository.js`, `src/services/ProductService.js`, `test/productService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/ProductRepository.java`, `src/services/ProductService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/product_repository.py`, `src/services/__init__.py`, `src/services/product_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/productRepository.cpp`, `src/services/productService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
