# Concurrent Withdrawals Produce An Invalid Balance

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/concurrent-withdrawals-produce-an-invalid-balance

**The Wallet That Passes Every Normal Test**

### intro

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the business logic. Withdrawing money isn't instant, reading the current balance and writing back the new balance happen as two separate steps, with a real round trip to storage in between.

### contract

- withdraw(amount) returns WITHDRAWN and deducts the amount if the balance covers it, or INSUFFICIENT_FUNDS otherwise.
- If two withdrawals happen close together and both are individually affordable, the final balance must reflect BOTH deductions.
- The final balance after any sequence or combination of withdrawals must always equal the starting balance minus the sum of every successful withdrawal.

### symptom

A customer withdraws $30, then immediately withdraws $20 more from an app that retried a slow request. Both withdrawals report success. Checking the account afterward, only $20 was actually deducted, the $30 withdrawal vanished from the balance even though the money left the account.

### task

Fix the wallet service so a second withdrawal happening close behind the first one builds on top of it instead of silently overwriting it.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/walletService.test.js` · locked files (do not edit): `test/walletService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/WalletRepository.js`, `src/services/WalletService.js`, `test/walletService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/WalletRepository.java`, `src/services/WalletService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/wallet_repository.py`, `src/services/__init__.py`, `src/services/wallet_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/walletRepository.cpp`, `src/services/walletService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
