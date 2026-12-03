# Item Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

getPage(pageNumber, pageSize) must paginate items sorted by id, never relying on whatever order the
storage layer happens to return. Fix getPage() in services/itemService.cpp to sort before paginating.
