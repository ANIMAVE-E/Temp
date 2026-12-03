# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. getPrice(productId) reads the cache first, falling
back to the database and populating the cache only when the cache has nothing.

applyDiscount(productId, discountPercent) must leave the database and the cache agreeing on the
new, discounted price, not just update whichever one happens to be convenient. Fix
applyDiscount() in services/productService.cpp.
