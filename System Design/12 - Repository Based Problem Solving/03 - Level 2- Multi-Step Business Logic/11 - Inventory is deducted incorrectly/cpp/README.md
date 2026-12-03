# Inventory Service

A small order-processing backend: repositories/ hold in-memory stock, services/ implement the business
logic for deducting inventory when an order is placed.

deductForOrder(items) must merge quantities for the same product across all line items and check the
COMBINED total against stock before deducting anything. If stock is insufficient for the combined
quantity, nothing should be deducted. Fix deductForOrder() in services/inventoryService.cpp.
