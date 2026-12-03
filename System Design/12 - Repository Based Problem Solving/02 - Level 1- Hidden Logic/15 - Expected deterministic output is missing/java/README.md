# Item Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

getItemWithLowestId() must always return the item with the lowest id, never relying on whatever order the
storage layer happens to return. Fix ItemService.getItemWithLowestId() to explicitly find the minimum.
