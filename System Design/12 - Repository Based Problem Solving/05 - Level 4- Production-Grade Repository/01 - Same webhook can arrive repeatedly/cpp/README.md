# Webhook Service

A small layered order backend: repositories/ hold in-memory state, services/ implement the business
logic. A payment provider sends a webhook when an order is paid. Webhook delivery is at-least-once: the
same webhook can legitimately arrive more than once for the same order.

handleWebhook(orderId, amount) must be idempotent: if the order is already PAID, it must return
ALREADY_PROCESSED and must NOT add the revenue again. Fix handleWebhook() in
services/webhookService.cpp.
