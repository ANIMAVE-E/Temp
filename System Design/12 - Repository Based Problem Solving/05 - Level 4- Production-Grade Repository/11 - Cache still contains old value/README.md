# Cache Still Contains Old Value

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/cache-still-contains-old-value

**The Cache and Database Disagreement**

### intro

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a cache), services/ implement the business logic. Reads go through the cache first, falling back to the database and populating the cache only when the cache has nothing, a common cache-aside pattern.

### contract

- deleteProduct(productId) must remove the product from every place it's stored, not just the primary store.
- getPrice(productId) for a deleted product must report that it's gone, not return a price.
- A product that was cached before being deleted must not keep serving its old cached price afterward.

### symptom

A product is deleted. The database no longer has it, but a subsequent price lookup still returns the old price, because the cache entry was never removed and nothing forced it to be checked against the database again.

### task

Fix deleteProduct() so that removing a product clears it from the cache as well as the database, instead of leaving a stale cache entry behind for readers to pick up.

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
