# Payment Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic,
utils/ has shared helpers.

processPayments() checks an idempotency key before charging, but concurrent retries with the same key can
still double-charge. Fix processPayments() in services/paymentService.cpp so the check-and-charge is atomic
per key, even when multiple calls target it at once.
