# Same Webhook Can Arrive Repeatedly

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/same-webhook-can-arrive-repeatedly

**The Webhook That Arrives Three Times**

### intro

A small layered order backend: repositories/ hold in-memory state, services/ implement the business logic. A payment provider sends a webhook when an order is paid. Webhook delivery is at-least-once by design, the exact same webhook payload can legitimately arrive more than once for the same order.

### contract

- handleWebhook(orderId, amount) marks the order PAID and adds the amount to total revenue the first time it's received.
- If the exact same webhook is delivered again for an order that's already PAID, it must return ALREADY_PROCESSED and must NOT add the revenue again.

### symptom

A payment provider's webhook for an order times out waiting for a response, so it retries the exact same webhook a few seconds later, this is documented, expected behavior. Both deliveries get processed as new payments, and the order's revenue is counted twice.

### task

Fix the webhook handler so redelivering the same webhook for an already-paid order is a safe no-op instead of double-counting the revenue.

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
