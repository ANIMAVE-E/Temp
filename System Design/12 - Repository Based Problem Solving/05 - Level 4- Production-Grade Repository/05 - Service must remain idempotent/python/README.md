# Webhook Service

A small layered order backend: repositories/ hold in-memory state, services/ implement the business
logic. Recording an order's revenue is its own durable ledger entry (has_been_credited), separate from
the order's status field.

handle_webhook(order_id, amount) must use a reliable signal for "already processed" that survives a
status update being lost, not just the status field. Fix services/webhook_service.py so an order whose
revenue already landed can't be credited again even if its status looks PENDING.
