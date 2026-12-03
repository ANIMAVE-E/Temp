# First Request Updates The Order

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/first-request-updates-the-order

**The Webhook That Arrives Three Times**

### intro

A small layered order backend: repositories/ hold in-memory state, services/ implement the business logic. An order record holds more than just payment info, customer details, shipping info, and other data are stored on it too, added by other parts of the system before the webhook ever arrives.

### contract

- handleWebhook(orderId, amount) marks the order PAID and records the amount paid.
- Every other field already stored on the order (the customer's name, and anything else) must be preserved exactly as it was.
- The webhook handler must update the existing order record, not construct a brand new one from scratch.

### symptom

A webhook correctly marks an order as paid and records the payment amount. But when someone looks up that order afterward, the customer's name field is empty, even though it was set correctly when the order was first created.

### task

Fix the webhook handler so it updates only the fields the payment event is about, without erasing everything else already stored on the order.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/webhookService.test.js` · locked files (do not edit): `test/webhookService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/OrderRepository.js`, `src/services/WebhookService.js`, `test/webhookService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/OrderRepository.java`, `src/services/WebhookService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/order_repository.py`, `src/services/__init__.py`, `src/services/webhook_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/orderRepository.cpp`, `src/services/webhookService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
