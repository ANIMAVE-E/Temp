# Order Service

A small layered order backend: repositories/ hold in-memory order status, services/ implement the
business logic. finalize_order(order_id, payment_success, inventory_reserved) is supposed to
confirm an order when both the payment succeeded and the inventory was reserved, and cancel it
otherwise.

An order must be able to reach CONFIRMED when both payment and inventory truly succeeded, not be
cancelled no matter what. Fix src/services/order_service.py.
