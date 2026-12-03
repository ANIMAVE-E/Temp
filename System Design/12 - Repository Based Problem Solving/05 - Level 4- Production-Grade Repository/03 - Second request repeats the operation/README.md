# Payment Idempotency Failure

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/payment-idempotency-failure

**The Webhook That Arrives Three Times**

> The payment service's idempotency key check has a gap that allows double charges.

### intro

Same processPayment(orderId, amount, idempotencyKey) contract as the basic idempotency key store,
      except here the store's has(key) lookup is async, it simulates a real database read, and processPayment()
      itself is async, so multiple calls can be in flight for the same key at the same time.

### contract

- The first call to finish for a given idempotencyKey charges the amount.
- Any other call for that same idempotencyKey, whether it arrives before or after the first one finishes, must not add its amount to totalCharged, no matter how many arrive concurrently.
- This must hold even when several calls for the same key start at effectively the same instant, not only for calls that run strictly one after another.

### symptom

Under load, on-call started seeing customers double and triple charged even though the idempotency
      check was clearly in the code and clearly being run for every request.

### task

Fix processPayment() in src/services/PaymentService.js so the check for the idempotency key and the
      charge that follows it behave as a single atomic step per key, no matter how many concurrent calls share
      that key.

### Test ids

`P1`, `F1`, `F2`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/paymentService.test.js` · locked files (do not edit): `test/paymentService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/PaymentRecord.js`, `src/repositories/IdempotencyKeyStore.js`, `src/utils/money.js`, `src/services/PaymentService.js`, `test/paymentService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 7 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/PaymentRecord.java`, `src/utils/MoneyUtil.java`, `src/repositories/IdempotencyKeyStore.java`, `src/services/PaymentService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 11 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/payment_record.py`, `src/repositories/__init__.py`, `src/repositories/idempotency_key_store.py`, `src/services/__init__.py`, `src/services/payment_service.py`, `src/utils/__init__.py`, `src/utils/money.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 6 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/idempotencyKeyStore.cpp`, `src/utils/moneyUtil.cpp`, `src/services/paymentService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
