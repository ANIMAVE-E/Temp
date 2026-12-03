# Payment Says SUCCESS

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/payment-says-success

**The Order That Became Impossible**

### intro

A small layered payment backend: repositories/ hold in-memory state and simulate a real payment gateway call, services/ implement the business logic. processPayment(orderId, amount, cardIsValid) is supposed to record the payment's true outcome after actually attempting the charge.

### contract

- processPayment() must check whether the gateway charge actually succeeded before recording a status.
- A failed charge (an invalid card, or a non-positive amount) must be recorded as FAILED, not SUCCESS.
- The returned status and the status recorded in the repository must always agree with the real outcome of the charge.

### symptom

A customer's card is declined, or the charge amount is invalid. The gateway call reports failure. But the payment record still says SUCCESS, because the code never checks the gateway's result, it just assumes the charge went through and writes SUCCESS every time. The customer wasn't charged, but every downstream system believes they were.

### task

Fix processPayment() so it only records SUCCESS when the gateway charge actually succeeds, and FAILED otherwise.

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
