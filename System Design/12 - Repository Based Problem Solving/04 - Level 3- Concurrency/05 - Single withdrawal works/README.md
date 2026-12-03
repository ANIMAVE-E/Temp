# Single Withdrawal Works

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/single-withdrawal-works

**The Wallet That Passes Every Normal Test**

### intro

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the business logic.

### contract

- withdraw(amount) subtracts amount from the balance and returns WITHDRAWN if the balance is enough to cover it.
- A withdrawal is enough to cover if the balance is greater than OR EQUAL to the amount, a withdrawal that exactly empties the account is valid.
- It returns INSUFFICIENT_FUNDS, leaving the balance unchanged, only when the balance is strictly less than the amount.

### symptom

A developer tests withdraw(30) against a $100 balance, sees it work, and ships it. A customer with exactly $50 in their account tries to withdraw all $50 of it and gets rejected as insufficient funds, even though they have exactly enough.

### task

Fix the wallet service so a withdrawal that exactly equals the current balance succeeds instead of being wrongly rejected.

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
