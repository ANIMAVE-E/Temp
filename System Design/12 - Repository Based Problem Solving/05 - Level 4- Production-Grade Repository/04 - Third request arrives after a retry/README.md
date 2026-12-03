# Third Request Arrives After A Retry

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/third-request-arrives-after-a-retry

**The Webhook That Arrives Three Times**

### intro

A small layered order backend: repositories/ hold in-memory state, services/ implement the business logic. A payment provider retries a webhook until it gets a response it's satisfied with, the same webhook payload can legitimately be delivered three, four, or more times for the same order.

### contract

- handleWebhook(orderId, amount) marks the order PAID and adds the revenue the first time it's received.
- Every further delivery of the same webhook, no matter how many, must return ALREADY_PROCESSED and add nothing to the revenue.
- This must hold for a third, fourth, or any later redelivery, not just a single retry.

### symptom

A slow network causes a payment provider to redeliver the same webhook a first, then a second, then a third time before it finally gets an acknowledgment it accepts. Each of those deliveries adds the order's amount to the revenue total. The order shows up as paid three separate times.

### task

Fix the webhook handler so it stays correct no matter how many times the same webhook gets redelivered.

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
