# Tests Expect Exactly-Once Behavior

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/tests-expect-exactly-once-behavior

**The Duplicate That Looks Valid**

### intro

A small layered notification service. models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- sendNotification(userId, message, idempotencyKey) sends a notification and returns the running sent count.
- A retried call with the SAME idempotency key must not increase the sent count, it must be recognized as a duplicate of a request already handled.

### symptom

A retry test fires the same request twice with the same idempotency key and expects the sent count to only go up once. It goes up twice instead.

### task

Fix the notification service so a duplicate call with the same idempotency key returns the existing result instead of sending again.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/notificationService.test.js` · locked files (do not edit): `test/notificationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/NotificationRecord.js`, `src/repositories/SentKeyStore.js`, `src/services/NotificationService.js`, `test/notificationService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/SentKeyStore.java`, `src/services/NotificationService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/notification_record.py`, `src/repositories/__init__.py`, `src/repositories/sent_key_store.py`, `src/services/__init__.py`, `src/services/notification_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/sentKeyStore.cpp`, `src/services/notificationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
