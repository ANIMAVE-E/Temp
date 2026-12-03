# Pricing Service

A small order-processing backend: services/ implement the business logic for pricing an order. A bulk
discount of 20% applies once a product's TOTAL quantity in the order reaches 5 or more, no matter how
many line items that quantity is split across.

calculateTotal(items) must check the discount threshold against each product's COMBINED quantity across
all its line items, not each line item's own quantity. Fix calculateTotal() in
services/pricingService.cpp.
