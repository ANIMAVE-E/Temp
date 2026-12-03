# Service Must Remain Idempotent

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/service-must-remain-idempotent

**The Webhook That Arrives Three Times**

### intro

A small layered order backend: repositories/ hold in-memory state, services/ implement the business logic. Recording an order's revenue is its own durable ledger entry, separate from the order's status field, since the status update and the revenue write can be written at different times.

### contract

- handleWebhook(orderId, amount) marks the order PAID and adds the revenue the first time it's received.
- If an order's revenue has already landed, processing its webhook again must return ALREADY_PROCESSED and must NOT add the revenue again, even if the order's status field doesn't currently say PAID.

### symptom

A worker records an order's revenue, but the write that updates the order's status to PAID never lands (a crash, a failed transaction). The order still looks PENDING. A redelivered webhook checks the status, sees PENDING, and adds the revenue all over again.

### task

Fix the webhook handler so it checks a reliable, durable signal for whether the order's revenue already landed, not just the status field, which can be lost independently of the revenue itself.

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
