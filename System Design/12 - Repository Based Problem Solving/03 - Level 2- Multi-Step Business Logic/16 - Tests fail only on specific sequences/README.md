# Tests Fail Only On Specific Sequences

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/tests-fail-only-on-specific-sequences

**The Payment State Machine**

### intro

A small layered payment backend: repositories/ hold in-memory state, services/ implement a payment state machine. Authorizing a payment places an authorization hold. Capturing a payment is only supposed to succeed while that hold is legitimately active, and cancelling a payment is supposed to release the hold.

### contract

- authorize(paymentId) moves a PENDING payment to AUTHORIZED and places a hold.
- cancel(paymentId) moves a PENDING or AUTHORIZED payment to CANCELLED and releases any hold.
- capture(paymentId) must only succeed while the payment is actually in the AUTHORIZED state. It must never succeed on a CANCELLED payment.

### symptom

A basic authorize-then-capture test passes every time. But a specific sequence, authorize a payment, cancel it, then try to capture it, incorrectly succeeds and 'captures' a cancelled payment. Every other test the team has written happens to avoid that exact sequence, so it went unnoticed for a long time.

### task

Fix the payment service so cancelling a payment fully releases its authorization hold, and capture() checks the payment's actual current state rather than a hold flag that can go stale.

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
