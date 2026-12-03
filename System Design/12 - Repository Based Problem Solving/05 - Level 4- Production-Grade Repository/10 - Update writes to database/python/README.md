# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. get_price(product_id) reads the cache first,
falling back to the database and populating the cache only when the cache has nothing.

update_price(product_id, new_price) must leave the database and cache agreeing with each other, so
that the very next get_price() call returns the new price, not a stale cached one. Fix
src/services/product_service.py.
