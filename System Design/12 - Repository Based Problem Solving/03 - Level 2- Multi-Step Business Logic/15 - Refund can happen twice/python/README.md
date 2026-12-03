# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine.

refund(payment_id) must be idempotent: refunding an already-refunded payment must return
ALREADY_REFUNDED and must NOT credit the wallet again. Fix services/payment_service.py to distinguish
"currently CAPTURED" from "already REFUNDED".
