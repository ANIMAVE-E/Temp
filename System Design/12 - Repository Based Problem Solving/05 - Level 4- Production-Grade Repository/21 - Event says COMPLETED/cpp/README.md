# Event Service

A small layered event backend: repositories/ hold in-memory published events, services/ implement
the business logic. notifyOrderCompletion(orderId, orderStatus) is supposed to publish an event
that reflects the order's actual final status, not assume every order finished successfully.

A CANCELLED order must publish a CANCELLED event, not a COMPLETED one. Fix
notifyOrderCompletion() in services/eventService.cpp.
