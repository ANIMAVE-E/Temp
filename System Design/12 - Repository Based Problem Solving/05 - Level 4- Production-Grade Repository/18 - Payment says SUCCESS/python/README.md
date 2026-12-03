# Payment Service

A small layered payment backend: repositories/ hold in-memory state and simulate a real payment
gateway call, services/ implement the business logic. process_payment(order_id, amount,
card_is_valid) must record the payment's true outcome, not just assume it always worked.

If the gateway charge fails (an invalid card, or an invalid amount), the recorded status and the
return value must both say FAILED, not SUCCESS. Fix src/services/payment_service.py.
