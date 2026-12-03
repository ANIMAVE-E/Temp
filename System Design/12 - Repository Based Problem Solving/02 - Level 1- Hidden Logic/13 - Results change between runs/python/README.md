# Item Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

list_items_sorted_by_id() must always return items sorted by id, never relying on whatever order the
storage layer happens to return. Fix services/item_service.py to explicitly sort.
