# Operation Should Actually Fail Completely

*Level 2: Multi-Step Business Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/operation-should-actually-fail-completely

**The Reservation That Half Works**

### intro

A small layered checkout backend: repositories/ hold in-memory seat and wallet state, services/ implement the business logic. Checkout first reserves the requested seats, then charges the customer's wallet for the cost.

### contract

- checkout(seatIds, cost) reserves the seats, then charges the wallet, and returns SUCCESS only if both steps succeed.
- If the wallet doesn't have enough balance, checkout must return PAYMENT_FAILED.
- If payment fails after the seats were already reserved, those seats must be released back, the customer walks away with nothing reserved and nothing charged.

### symptom

A customer's card is declined at checkout. They see an error and try again, or give up. Either way, the seats they were browsing are now stuck as reserved forever, even though they never paid for anything and were correctly told the purchase failed.

### task

Fix the checkout service so a failed payment releases any seats that were reserved earlier in that same checkout, leaving no partial reservation behind.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/checkoutService.test.js` · locked files (do not edit): `test/checkoutService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/SeatRepository.js`, `src/repositories/WalletRepository.js`, `src/services/SeatService.js`, `src/services/CheckoutService.js`, `test/checkoutService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 7 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/SeatRepository.java`, `src/repositories/WalletRepository.java`, `src/services/SeatService.java`, `src/services/CheckoutService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/seat_repository.py`, `src/repositories/wallet_repository.py`, `src/services/__init__.py`, `src/services/seat_service.py`, `src/services/checkout_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 6 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/seatWalletRepository.cpp`, `src/services/seatService.cpp`, `src/services/checkoutService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
