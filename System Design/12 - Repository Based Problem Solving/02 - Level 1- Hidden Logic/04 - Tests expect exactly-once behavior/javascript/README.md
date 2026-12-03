# Notification Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

sendNotification() accepts an idempotency key so a retried request (same key) never sends the notification
twice. Fix src/services/NotificationService.js so a duplicate call with the same key doesn't increase the
sent count again.
