# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. getPrice(productId, out) reads the cache first,
falling back to the database and populating the cache only when the cache has nothing.

deleteProduct(productId) must remove the product everywhere it's stored, so that the very next
getPrice() call reports it's gone, not a price left behind in the cache. Fix
deleteProduct() in services/productService.cpp.
