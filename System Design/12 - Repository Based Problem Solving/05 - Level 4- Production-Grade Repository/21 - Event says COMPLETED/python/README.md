# Event Service

A small layered event backend: repositories/ hold in-memory published events, services/ implement
the business logic. notify_order_completion(order_id, order_status) is supposed to publish an
event that reflects the order's actual final status, not assume every order finished
successfully.

A CANCELLED order must publish a CANCELLED event, not a COMPLETED one. Fix
src/services/event_service.py.
