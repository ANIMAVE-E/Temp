# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine (PENDING -> AUTHORIZED -> CAPTURED -> REFUNDED).

capture(payment_id) must record the payment's state as CAPTURED, not some other constant, so later checks
(like refund) can correctly find it in the CAPTURED state. Fix services/payment_service.py.
