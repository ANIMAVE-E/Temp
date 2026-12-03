# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine.

capture(payment_id) must only succeed based on the payment's actual current state (must be AUTHORIZED),
not an internal hold flag that can go stale. Fix services/payment_service.py so cancel() properly clears
the authorization hold, and capture() checks the payment's real state.
