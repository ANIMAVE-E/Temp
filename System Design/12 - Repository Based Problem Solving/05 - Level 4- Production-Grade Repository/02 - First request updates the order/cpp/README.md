# Webhook Service

A small layered order backend: repositories/ hold in-memory state, services/ implement the business
logic. An order record holds more than just payment info, customer details, shipping info, etc.

handleWebhook(orderId, amount) must update ONLY the status and amountPaid fields on the existing order,
without wiping out any other data already stored on it. Fix handleWebhook() in
services/webhookService.cpp to merge into the existing order instead of replacing it wholesale.
