# Same Product Appears Twice In Request

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/same-product-appears-twice-in-request

**The Order With Two Identities**

### intro

A small order-processing backend. An order is a list of line items, each with a productId and a quantity. Clients don't always send a clean, deduplicated cart, sometimes the same product shows up in two separate line items of the same order instead of one line item with a combined quantity.

### contract

- getMergedQuantities(items) returns the total quantity ordered for each distinct product id, across all line items in the request.
- If the same productId appears in more than one line item, their quantities must be summed together.
- A product that only appears once must have exactly that line item's quantity.

### symptom

A customer adds 2 units of a product to their cart, then adds 3 more of the same product later in the same session. Checkout treats these as two separate line items for the same product but the order summary only shows 3 units total, the first 2 quietly vanish.

### task

Fix the order service so quantities for the same product across multiple line items are summed, not overwritten.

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
