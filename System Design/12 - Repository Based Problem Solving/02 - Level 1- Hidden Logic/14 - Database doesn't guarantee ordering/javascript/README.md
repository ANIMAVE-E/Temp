# Item Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

getPage(pageNumber, pageSize) must paginate items sorted by id, never relying on whatever order the
storage layer happens to return. Fix src/services/ItemService.js to sort before paginating.
