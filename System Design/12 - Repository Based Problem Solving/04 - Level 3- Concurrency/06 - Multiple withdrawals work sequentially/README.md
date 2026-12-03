# Multiple Withdrawals Work Sequentially

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/multiple-withdrawals-work-sequentially

**The Wallet That Passes Every Normal Test**

### intro

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the business logic.

### contract

- withdraw(amount) subtracts amount from the CURRENT balance, not from whatever balance existed when the service was first created.
- Two withdrawals made one after another must each be computed from the balance left over after the previous one.
- The balance after a sequence of withdrawals must equal the starting balance minus the sum of all of them.

### symptom

A single withdrawal works exactly as expected. But make a second withdrawal right after the first, and the second one seems to 'forget' that the first one ever happened, the account ends up with more money left than it should.

### task

Fix the wallet service so every withdrawal is computed from the current balance, not a value cached back when the service was first created.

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
