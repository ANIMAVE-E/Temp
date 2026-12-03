# Order Service

A small layered order backend: repositories/ hold in-memory state, services/ implement the business
logic. Creating an order writes a database record and publishes an "order created" event. A consumer
reacts to the event by immediately looking up the order record.

createOrder(orderId) must not publish the event until the database write has actually committed. Fix
createOrder() in services/orderService.cpp so a fast consumer reacting to the event can always find the
record.
