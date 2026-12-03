# Payment Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic, utils/ has shared helpers.

process_payment() accepts an idempotency key so a retried request (same key) never charges twice. Fix
services/payment_service.py so a duplicate call with the same key returns the existing result instead of
charging again.
