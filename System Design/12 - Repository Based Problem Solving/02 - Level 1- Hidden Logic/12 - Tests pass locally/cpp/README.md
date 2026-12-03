# Item Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

listItemsSortedById() must always return items sorted by id, never relying on whatever order the storage
layer happens to return. Fix listItemsSortedById() in services/itemService.cpp to explicitly sort.
