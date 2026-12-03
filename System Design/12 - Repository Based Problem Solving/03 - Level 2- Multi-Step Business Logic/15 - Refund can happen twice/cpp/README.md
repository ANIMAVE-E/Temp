# Payment Service

A small layered payment backend: repositories/ hold in-memory state, services/ implement the payment
state machine.

refundPayment(paymentId) must be idempotent: refunding an already-refunded payment must return
ALREADY_REFUNDED and must NOT credit the wallet again. Fix refundPayment() in
services/paymentService.cpp to distinguish "currently CAPTURED" from "already REFUNDED".
