# Old Data Eventually Overwrites The New Value

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/old-data-eventually-overwrites-the-new-value

**The Cache and Database Disagreement**

### intro

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a cache), services/ implement the business logic. A read that misses the cache is split into two steps: startRead() fetches from the database, and commitRead() finishes by populating the cache, representing a read whose cache-populate step can be delayed (e.g. a slow network hop back from a replica).

### contract

- commitRead() must not let a value it fetched earlier overwrite a fresher value already sitting in the cache.
- If an update runs and completes while a read is still in flight, the update's value must be the one that survives in the cache.
- A read that started before an update, but finishes after it, must not be able to silently undo that update.

### symptom

A read starts, fetches the current price from the database, but takes a while to finish populating the cache. Meanwhile, a price update runs to completion and correctly updates both the database and the cache. When the slow read finally finishes, it writes the old price it fetched earlier into the cache, stomping the update's fresh value. Every future cache read now returns the old price, even though the database has the new one.

### task

Fix commitRead() so a stale value fetched earlier can't overwrite a fresher value that a concurrent update has since written to the cache.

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
