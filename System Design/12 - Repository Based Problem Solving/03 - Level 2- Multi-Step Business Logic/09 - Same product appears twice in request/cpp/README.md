# Order Service

A small order-processing backend: services/ implement the business logic for merging order line items.

getMergedQuantities(items) must sum the quantities of every line item that shares the same productId, not
just keep the last one. Fix getMergedQuantities() in services/orderService.cpp to accumulate quantities
instead of overwriting them.
