# Payment Moves Through Several States

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/payment-moves-through-several-states

**The Payment State Machine**

### intro

A small layered payment backend: repositories/ hold in-memory state, services/ implement a payment state machine. A payment starts PENDING, moves to AUTHORIZED once funds are held, then CAPTURED once the charge is finalized, then REFUNDED if money is returned.

### contract

- authorize(paymentId) moves a PENDING payment to AUTHORIZED.
- capture(paymentId) moves an AUTHORIZED payment to CAPTURED.
- refund(paymentId) moves a CAPTURED payment to REFUNDED.
- Each operation must record the payment's new state using the exact same constant that later checks look for.

### symptom

capture() reports success and returns CAPTURED, but a refund attempted right afterward on that same payment is rejected as an invalid transition, even though the payment was definitely just captured.

### task

Fix the payment service so capture() records the payment's state as CAPTURED, not some other value, so later operations can correctly recognize it.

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
