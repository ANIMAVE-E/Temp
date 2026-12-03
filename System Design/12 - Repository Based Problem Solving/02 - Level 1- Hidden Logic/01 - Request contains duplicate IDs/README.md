# Request Contains Duplicate IDs

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/request-contains-duplicate-ids

**The Duplicate That Looks Valid**

> A batch shipping request with a repeated order id ships that order twice from a single call.

### intro

ShippingService.markShipped(orderIds) is a layered service: exceptions/ has a DomainException hierarchy, models/ define the Order entity and its status enum, repositories/ hold in-memory state, services/ implement the business logic. No network calls, no database, fully deterministic.

### contract

- markShipped(orderIds) marks each distinct order id in the list as shipped exactly once, incrementing that order's shipmentCount by exactly 1.
- If the same id appears more than once in a single call's list, it must still only be shipped once, not once per occurrence.
- Every distinct id in the input must still be processed, duplicates must be collapsed, not dropped entirely.
- markShipped(orderIds) throws NotFoundException if any id in the list does not correspond to an existing order.

### symptom

A warehouse batch tool lets a picker scan a stack of labels, and it is not unusual for the same label to get scanned twice by mistake. Support noticed a handful of orders with a shipmentCount of 2 or 3 from a single batch run, all traced back to duplicate ids inside one markShipped() call, not separate calls.

### task

Fix markShipped() in src/services/ShippingService.js so a duplicate id within the same call only ships that order once, without changing behavior for calls that have no duplicates.

### Test ids

`P1`, `F1`, `F2`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 10 files · tests: `test/shippingService.test.js` · locked files (do not edit): `test/shippingService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/exceptions/DomainException.js`, `src/exceptions/NotFoundException.js`, `src/models/Order.js`, `src/models/ShipmentStatus.js`, `src/repositories/OrderRepository.js`, `src/services/ShippingService.js`, `test/shippingService.test.js`, `README.md`, `package.json`
- **python**: [`python/`](python) · 13 files · tests: `test/test_shipping_service.py` · locked files (do not edit): `test/test_shipping_service.py`, `README.md`, `requirements.txt`
  - file order: `src/exceptions/__init__.py`, `src/exceptions/domain_exception.py`, `src/exceptions/not_found_exception.py`, `src/models/__init__.py`, `src/models/order.py`, `src/models/shipment_status.py`, `src/repositories/__init__.py`, `src/repositories/order_repository.py`, `src/services/__init__.py`, `src/services/shipping_service.py`, `test/test_shipping_service.py`, `README.md`, `requirements.txt`
- **java**: [`java/`](java) · 9 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/exceptions/DomainException.java`, `src/exceptions/NotFoundException.java`, `src/models/Order.java`, `src/models/ShipmentStatus.java`, `src/repositories/OrderRepository.java`, `src/services/ShippingService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/shippingServiceTest.cpp` · locked files (do not edit): `test/shippingServiceTest.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/orderRepository.cpp`, `src/services/shippingService.cpp`, `test/shippingServiceTest.cpp`, `README.md`, `CMakeLists.txt`
