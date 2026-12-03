# Payment System

*Featured* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/payment-system

> Discount, tax and a flat fee run in the wrong order. Java, Python, C++ & JavaScript.

### intro

PaymentService.processPayment(amount, region, discountPercent) is a pure, in-memory function, no
      network calls, no database, fully deterministic. It is composed from three collaborators, discountService,
      taxService and feeService, each in its own file under src/services/, plus a shared round2 utility.

### contract

- Tax rates are fixed per region: US 8%, EU 20%, IN 18%, UK 20%, CA 13%, AU 10%, NONE 0%.
- A flat processing fee of $2.00 is added to every payment, regardless of region or discount.
- Order of operations: the discount percent is applied to the amount first, tax is calculated on the discounted amount, and the $2.00 fee is added last, after tax, never discounted and never taxed itself.
- Every intermediate amount is rounded to 2 decimal places before it is used in the next step.
- processPayment() returns the final charge as a number rounded to 2 decimal places.

### symptom

Finance flagged that customers with a discount code are being charged the wrong final amount,
      sometimes more than a customer with no discount at all pays for the exact same order.

### task

Fix the service layer under src/services/ so processPayment() produces exactly the amount the contract
      above describes, for every combination of amount, region and discount percent. Do not change any function
      signature the other services depend on.

### Test ids

`P1`, `P2`, `F1`, `F2`, `F6`, `F10`, `F13`, `F17`, `F21`, `F25`, `F28`, `F30`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 9 files · tests: `test/paymentService.test.js` · locked files (do not edit): `test/paymentService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/services/paymentService.js`, `src/services/discountService.js`, `src/services/taxService.js`, `src/services/feeService.js`, `src/utils/round.js`, `test/paymentService.test.js`, `README.md`, `package.json`
- **python**: [`python/`](python) · 9 files · tests: `test/test_payment_service.py` · locked files (do not edit): `test/test_payment_service.py`, `README.md`, `requirements.txt`
  - file order: `src/index.py`, `src/services/payment_service.py`, `src/services/discount_service.py`, `src/services/tax_service.py`, `src/services/fee_service.py`, `src/utils/round_util.py`, `test/test_payment_service.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 9 files · tests: `test/paymentServiceTest.cpp` · locked files (do not edit): `test/paymentServiceTest.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/index.cpp`, `src/services/paymentService.cpp`, `src/services/discountService.cpp`, `src/services/taxService.cpp`, `src/services/feeService.cpp`, `src/utils/round.cpp`, `test/paymentServiceTest.cpp`, `README.md`, `CMakeLists.txt`
- **java**: [`java/`](java) · 8 files · tests: `test/PaymentServiceTest.java` · locked files (do not edit): `test/PaymentServiceTest.java`, `README.md`, `pom.xml`
  - file order: `src/services/PaymentService.java`, `src/services/DiscountService.java`, `src/services/TaxService.java`, `src/services/FeeService.java`, `src/utils/RoundUtil.java`, `test/PaymentServiceTest.java`, `README.md`, `pom.xml`
