# Service Treats Them As Separate Items

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/service-treats-them-as-separate-items

**The Order With Two Identities**

### intro

A small order-processing backend. An order is a list of line items, each with a productId and a quantity. The service builds an order summary meant to show one entry per distinct product actually ordered.

### contract

- getOrderSummary(items) returns one summary entry per distinct productId, with that product's total quantity across all its line items.
- If a product appears in multiple line items, they must be merged into a single summary entry, not listed separately.
- A product that only appears once must produce exactly one summary entry with its quantity unchanged.

### symptom

A customer's cart has the same product added in two separate line items. The order summary shown at checkout lists that product TWICE, as if it were two different products, instead of once with the combined quantity.

### task

Fix the order service so it actually merges line items for the same product into a single summary entry, instead of treating every line item as a separate product.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 5 files · tests: `test/orderService.test.js` · locked files (do not edit): `test/orderService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/services/OrderService.js`, `test/orderService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 4 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/services/OrderService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 5 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/services/__init__.py`, `src/services/order_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 4 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/services/orderService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
