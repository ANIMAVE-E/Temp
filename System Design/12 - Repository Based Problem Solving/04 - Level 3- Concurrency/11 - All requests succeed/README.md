# All Requests Succeed

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/all-requests-succeed

**The Inventory That Goes Negative**

### intro

A small layered order backend: repositories/ hold in-memory stock state, services/ implement the business logic. Placing an order isn't instant, checking the remaining stock and committing the order happen as two separate steps, with a real round trip to storage in between.

### contract

- placeOrder(quantity) returns RESERVED if it successfully claims that many units, or INSUFFICIENT_STOCK otherwise.
- When a whole batch of orders arrives close together, exactly as many of them may succeed as the stock actually allows.
- This must hold no matter how many requests arrive in that batch, five, ten, or more.

### symptom

A flash sale drops stock to 2 units. Five customers all hit 'buy' within the same second. All five orders come back successful. The warehouse now has to explain to three customers why the item they paid for doesn't exist.

### task

Fix the order service so a whole batch of simultaneous orders can never collectively succeed beyond what the actual stock allows.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/InventoryRepository.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/InventoryRepository.java`, `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/inventory_repository.py`, `src/services/__init__.py`, `src/services/order_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/inventoryRepository.cpp`, `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
