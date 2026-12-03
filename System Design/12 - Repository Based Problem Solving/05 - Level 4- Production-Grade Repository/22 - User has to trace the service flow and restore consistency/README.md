# User Has To Trace The Service Flow And Restore Consistency

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/user-has-to-trace-the-service-flow-and-restore-consistency

**The Order That Became Impossible**

### intro

A small layered order backend with four cooperating services: PaymentService, InventoryService, OrderService, and EventService, each with its own repository. processOrder(orderId, sku, qty, amount, cardIsValid) runs the full flow for one order: charge the card, reserve the stock, finalize the order based on both results, then publish a completion event for the order's real final status.

### contract

- A successful order (valid card, sufficient stock) must end with payment SUCCESS, inventory RESERVED, order CONFIRMED, and event COMPLETED, all agreeing with each other.
- Reserving stock must actually deduct it, so the same units can't be reserved twice.
- An order can only be confirmed when the payment truly succeeded and the inventory was truly reserved.
- The published event must always reflect the order's actual final status.

### symptom

A customer's payment goes through and their stock is reserved, everything a normal, successful order needs. But trace the four services and you'll find each one telling a different story: payment says SUCCESS, inventory still says the stock is fully AVAILABLE (never actually deducted), the order itself says CANCELLED, and the event stream says COMPLETED anyway. None of these four signals agree with each other or with what actually happened, and each service is telling the truth about its own narrow view while the overall system state is impossible.

### task

Trace the flow through PaymentService, InventoryService, OrderService, and EventService, and fix each one so that a genuinely successful order produces a consistent result across all four: payment SUCCESS, inventory RESERVED (with stock actually deducted), order CONFIRMED, and event COMPLETED.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 13 files · tests: `test/orderProcessor.test.js` · locked files (do not edit): `test/orderProcessor.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/PaymentRepository.js`, `src/repositories/InventoryRepository.js`, `src/repositories/OrderRepository.js`, `src/repositories/EventRepository.js`, `src/services/PaymentService.js`, `src/services/InventoryService.js`, `src/services/OrderService.js`, `src/services/EventService.js`, `src/services/OrderProcessor.js`, `test/orderProcessor.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 12 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/PaymentRepository.java`, `src/repositories/InventoryRepository.java`, `src/repositories/OrderRepository.java`, `src/repositories/EventRepository.java`, `src/services/PaymentService.java`, `src/services/InventoryService.java`, `src/services/OrderService.java`, `src/services/EventService.java`, `src/services/OrderProcessor.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 14 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/payment_repository.py`, `src/repositories/inventory_repository.py`, `src/repositories/order_repository.py`, `src/repositories/event_repository.py`, `src/services/__init__.py`, `src/services/payment_service.py`, `src/services/inventory_service.py`, `src/services/order_service.py`, `src/services/event_service.py`, `src/services/order_processor.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 12 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/paymentRepository.cpp`, `src/repositories/inventoryRepository.cpp`, `src/repositories/orderRepository.cpp`, `src/repositories/eventRepository.cpp`, `src/services/paymentService.cpp`, `src/services/inventoryService.cpp`, `src/services/orderService.cpp`, `src/services/eventService.cpp`, `src/services/orderProcessor.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
