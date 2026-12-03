# Order Service

A small order-processing backend: services/ implement the business logic for building an order summary.

getOrderSummary(items) must merge line items that share the same productId into a single summary entry
with their combined quantity. Fix getOrderSummary() in services/orderService.cpp so repeated products are
merged instead of listed separately.
