# Payment Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic,
utils/ has shared helpers.

processPayment() accepts an idempotency key so a retried request (same key) never charges twice. Fix
processPayment() in services/paymentService.cpp so a duplicate call with the same key returns the existing
result instead of charging again.
