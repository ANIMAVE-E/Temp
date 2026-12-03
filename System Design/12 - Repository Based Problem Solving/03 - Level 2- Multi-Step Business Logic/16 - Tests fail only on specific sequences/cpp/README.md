# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine.

capturePayment(paymentId) must only succeed based on the payment's actual current state (must be
AUTHORIZED), not an internal hold flag that can go stale. Fix services/paymentService.cpp so
cancelPayment() properly clears the authorization hold, and capturePayment() checks the payment's real
state.
