# Bug Exists Between Read And Write

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/bug-exists-between-read-and-write

**The Wallet That Passes Every Normal Test**

### intro

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the business logic. Both deposit and withdrawal read the current balance, then write back a new balance, a real round trip to storage happens between those two steps.

### contract

- deposit(amount) reads the balance, adds amount, and writes the new balance back.
- withdraw(amount) reads the balance, subtracts amount (if there's enough), and writes the new balance back.
- If a deposit and a withdrawal happen close together, the final balance must reflect BOTH changes, regardless of which operation type they are.

### symptom

The team already 'fixed' the withdrawal race by locking withdrawals against each other. In production, a deposit and a withdrawal still occasionally race each other and one of them gets silently lost, because the bug was never really about two withdrawals specifically, it's the gap between any read and its matching write.

### task

Fix the wallet service at the root: eliminate the gap between reading the balance and writing it back, for both deposit and withdraw, so no concurrent balance change can ever be lost.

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
