# Notification Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

send_notification() accepts an idempotency key so a retried request (same key) never sends the notification
twice. Fix services/notification_service.py so a duplicate call with the same key doesn't increase the sent
count again.
