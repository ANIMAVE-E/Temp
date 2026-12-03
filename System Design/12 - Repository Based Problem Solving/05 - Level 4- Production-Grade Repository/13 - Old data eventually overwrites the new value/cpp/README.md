# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. A read that misses the cache fetches from the
database via startRead(), then finishes populating the cache via commitRead() — split into two
steps to represent a read whose cache-populate step can be delayed.

commitRead() must not let a stale value it fetched earlier overwrite a fresher value that a
concurrent update has since written to the cache. Fix commitRead() in services/productService.cpp.
