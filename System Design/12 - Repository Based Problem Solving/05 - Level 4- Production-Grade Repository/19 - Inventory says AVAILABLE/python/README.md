# Inventory Service

A small layered inventory backend: repositories/ hold in-memory stock counts, services/ implement
the business logic. reserve_stock(order_id, sku, qty) is supposed to set units aside for an order
by actually deducting them from the available stock.

Reporting RESERVED must mean the stock was actually deducted, not just that there happened to be
enough at the moment of the check. Fix src/services/inventory_service.py.
