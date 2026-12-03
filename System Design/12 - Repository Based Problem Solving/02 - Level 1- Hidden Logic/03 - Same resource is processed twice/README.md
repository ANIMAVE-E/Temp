# Duplicate Payment Request

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/duplicate-payment-request

**The Duplicate That Looks Valid**

> A retried payment request charges the customer twice.

### intro

PaymentService.processPayment(orderId, amount, idempotencyKey) is backed by an in-memory
      IdempotencyKeyStore keyed by idempotencyKey. No network calls, fully synchronous and deterministic.

### contract

- The first call for a given idempotencyKey charges the amount and adds it to totalCharged.
- Any later call with the exact same idempotencyKey must not charge again, totalCharged must stay exactly what it was after the first successful charge for that key.
- Calls with different idempotencyKeys are independent and both charge normally, even if they share the same orderId or amount.

### symptom

Customers started reporting double charges after brief network hiccups, every retry with the same
      idempotency key was going through as if it were a brand new payment.

### task

Fix processPayment() in src/services/PaymentService.js so a call with an idempotency key that has
      already been used returns without charging again.

### Test ids

`P1`, `F1`, `F2`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/paymentService.test.js` · locked files (do not edit): `test/paymentService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/PaymentRecord.js`, `src/repositories/IdempotencyKeyStore.js`, `src/utils/money.js`, `src/services/PaymentService.js`, `test/paymentService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/IdempotencyKeyStore.java`, `src/services/PaymentService.java`, `src/utils/MoneyUtil.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 11 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/payment_record.py`, `src/repositories/__init__.py`, `src/repositories/idempotency_key_store.py`, `src/services/__init__.py`, `src/services/payment_service.py`, `src/utils/__init__.py`, `src/utils/money.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 6 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/idempotencyKeyStore.cpp`, `src/services/paymentService.cpp`, `src/utils/moneyUtil.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
