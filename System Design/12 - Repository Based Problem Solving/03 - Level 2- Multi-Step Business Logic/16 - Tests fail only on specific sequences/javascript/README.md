# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine.

capture(paymentId) must only succeed based on the payment's actual current state (must be AUTHORIZED),
not an internal hold flag that can go stale. Fix src/services/PaymentService.js so cancel() properly
clears the authorization hold, and capture() checks the payment's real state.
