# Item Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

get_page(page_number, page_size) must paginate items sorted by id, never relying on whatever order the
storage layer happens to return. Fix services/item_service.py to sort before paginating.
