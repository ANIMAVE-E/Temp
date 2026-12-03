# Order Service

A small order-processing backend: services/ implement the business logic for merging order line items.

get_merged_quantities(items) must sum the quantities of every line item that shares the same product_id,
not just keep the last one. Fix services/order_service.py to accumulate quantities instead of overwriting
them.
