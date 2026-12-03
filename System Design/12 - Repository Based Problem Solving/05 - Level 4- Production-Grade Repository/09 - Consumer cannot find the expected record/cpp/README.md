# Consumer Service

A small layered order backend: repositories/ hold in-memory state, services/ implement the business
logic. A record can take a few read attempts before it actually becomes visible after being written, an
eventual-consistency lag.

handleEvent(orderId, out) must retry the lookup a few times before concluding the record is really
missing, not give up after a single check. Fix handleEvent() in services/consumerService.cpp.
