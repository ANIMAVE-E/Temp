# Refund Can Happen Twice

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/refund-can-happen-twice

**The Payment State Machine**

### intro

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment state machine. Refunding a payment credits the customer's wallet for the payment's amount and marks the payment REFUNDED.

### contract

- refund(paymentId) credits the wallet and returns REFUNDED the first time it's called on a CAPTURED payment.
- Calling refund() again on an already-refunded payment must return ALREADY_REFUNDED and must NOT credit the wallet again.
- Calling refund() on a payment that was never captured (still PENDING or AUTHORIZED) must return INVALID_TRANSITION.

### symptom

A customer support agent processes a refund. Later, an automated retry or a duplicate support ticket triggers the exact same refund call again for the same payment. The wallet gets credited a second time for money that was already returned once.

### task

Fix the payment service so refund() distinguishes a payment that's currently CAPTURED (refundable) from one that's already REFUNDED (must not be refunded again).

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/paymentService.test.js` · locked files (do not edit): `test/paymentService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/PaymentRepository.js`, `src/services/PaymentService.js`, `test/paymentService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/PaymentRepository.java`, `src/services/PaymentService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/payment_repository.py`, `src/services/__init__.py`, `src/services/payment_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/paymentRepository.cpp`, `src/services/paymentService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
