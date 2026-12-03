# Another Operation Updates Cache

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/another-operation-updates-cache

**The Cache and Database Disagreement**

### intro

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a cache), services/ implement the business logic. Reads go through the cache first, falling back to the database and populating the cache only when the cache has nothing, a common cache-aside pattern.

### contract

- applyDiscount(productId, discountPercent) must leave the database and the cache agreeing on the new, discounted price.
- A price read directly from the database must match what a cache-backed read returns.
- If the cache is ever evicted or bypassed, the database must still reflect the latest correct price.

### symptom

A discount is applied to a product. Reads through the normal API immediately show the discounted price, because it only ever went into the cache. But the database was never updated, so anyone reading it directly, or any reader who arrives after the cache entry is evicted, sees the old, undiscounted price as if the discount never happened.

### task

Fix applyDiscount() so that it writes the new price to the database as well as the cache, instead of leaving the database silently out of sync.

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
