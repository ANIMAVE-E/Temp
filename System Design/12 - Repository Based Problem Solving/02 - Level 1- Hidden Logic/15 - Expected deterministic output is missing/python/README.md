# Item Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

get_item_with_lowest_id() must always return the item with the lowest id, never relying on whatever order
the storage layer happens to return. Fix services/item_service.py to explicitly find the minimum.
