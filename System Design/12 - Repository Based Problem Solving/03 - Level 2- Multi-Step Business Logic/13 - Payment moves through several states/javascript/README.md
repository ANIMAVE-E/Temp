# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine (PENDING -> AUTHORIZED -> CAPTURED -> REFUNDED).

capture(paymentId) must record the payment's state as CAPTURED, not some other constant, so later checks
(like refund) can correctly find it in the CAPTURED state. Fix src/services/PaymentService.js.
