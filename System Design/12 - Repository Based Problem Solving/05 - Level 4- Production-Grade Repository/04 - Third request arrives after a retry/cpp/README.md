# Webhook Service

A small layered order backend: repositories/ hold in-memory state, services/ implement the business
logic. A payment provider retries a webhook until it gets a satisfactory response, the same webhook can
be delivered three, four, or more times for the same order.

handleWebhook(orderId, amount) must stay idempotent across ANY number of redeliveries, not just the
second one: once an order is PAID, every further delivery must return ALREADY_PROCESSED and add nothing.
Fix handleWebhook() in services/webhookService.cpp.
