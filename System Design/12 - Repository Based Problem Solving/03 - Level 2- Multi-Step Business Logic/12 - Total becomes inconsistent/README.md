# Total Becomes Inconsistent

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/total-becomes-inconsistent

**The Order With Two Identities**

### intro

A small order-processing backend: services/ implement the business logic for pricing an order. A bulk discount of 20% applies once a product's TOTAL quantity in the order reaches 5 or more units, no matter how many separate line items that quantity happens to be split across.

### contract

- calculateTotal(items) sums the price of every line item, applying the bulk discount to a product's line items whenever that product's COMBINED quantity across the whole order is 5 or more.
- Two orders that contain the exact same products in the exact same quantities must produce the exact same total, regardless of how the quantities happen to be split into line items.
- A product ordered fewer than 5 units in total gets no discount.

### symptom

One customer orders 5 units of a product in a single line item and gets the bulk discount. Another customer orders the same 5 total units, but their cart happened to add the item twice (3 units, then 2 more), split across two line items, and pays full price for all 5, even though they bought the identical quantity of the identical product.

### task

Fix the pricing service so the bulk-discount threshold is checked against each product's combined quantity across the whole order, not each line item's quantity in isolation.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 5 files · tests: `test/pricingService.test.js` · locked files (do not edit): `test/pricingService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/services/PricingService.js`, `test/pricingService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 4 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/services/PricingService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 5 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/services/__init__.py`, `src/services/pricing_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 4 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/services/pricingService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
