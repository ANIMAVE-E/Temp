# Invalid Transitions Are Accepted

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/invalid-transitions-are-accepted

**The Payment State Machine**

### intro

A small layered payment backend: repositories/ hold in-memory state, services/ implement a payment state machine. A payment starts PENDING, moves to AUTHORIZED once funds are held, then CAPTURED once the charge is finalized, then REFUNDED if money is returned.

### contract

- capture(paymentId) must only succeed when the payment is currently AUTHORIZED.
- Calling capture() on a payment that is PENDING, already CAPTURED, or REFUNDED must return INVALID_TRANSITION and leave the payment's state completely unchanged.
- A payment must never skip the AUTHORIZED step on its way to CAPTURED.

### symptom

A payment that was already refunded gets 'captured' again just by calling capture() on it, moving a closed, refunded payment back into a CAPTURED state as if it were still an open charge.

### task

Fix the payment service so capture() only succeeds when the payment is currently in the AUTHORIZED state, rejecting every other state as an invalid transition.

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
