# Order Service

A small order-processing backend: services/ implement the business logic for building an order summary.

get_order_summary(items) must merge line items that share the same product_id into a single summary entry
with their combined quantity. Fix services/order_service.py so repeated products are merged instead of
listed separately.
