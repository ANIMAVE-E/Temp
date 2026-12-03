# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. getPrice(productId, out) reads the cache first,
falling back to the database and populating the cache only when the cache has nothing.

updatePrice(productId, newPrice) must leave the database and cache agreeing with each other, so
that the very next getPrice() call returns the new price, not a stale cached one. Fix
updatePrice() in services/productService.cpp.
