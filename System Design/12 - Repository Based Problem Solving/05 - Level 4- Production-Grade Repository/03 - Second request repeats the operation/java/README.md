# Payment Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state (including an
async, DB-like idempotency key lookup), services/ implement the business logic, utils/ has shared helpers.

processPayment() checks an idempotency key before charging, but concurrent retries with the same key can
still double-charge. Fix PaymentService.processPayment() so the check-and-charge is atomic per key, even
under concurrent calls.
