# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine (PENDING -> AUTHORIZED -> CAPTURED -> REFUNDED).

capture(paymentId) must only succeed when the payment is currently AUTHORIZED, returning
INVALID_TRANSITION and leaving the state untouched otherwise. Fix src/services/PaymentService.js to check
the current state before capturing.
