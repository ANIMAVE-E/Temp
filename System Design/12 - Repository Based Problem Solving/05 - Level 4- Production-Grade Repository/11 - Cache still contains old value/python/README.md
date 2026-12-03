# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. get_price(product_id) reads the cache first,
falling back to the database and populating the cache only when the cache has nothing.

delete_product(product_id) must remove the product everywhere it's stored, so that the very next
get_price() call reports it's gone, not a price left behind in the cache. Fix
src/services/product_service.py.
