# Product Service

A small layered product-pricing backend: repositories/ hold in-memory state (a database and a
cache), services/ implement the business logic. get_price(product_id) reads the cache first,
falling back to the database and populating the cache only when the cache has nothing.

apply_discount(product_id, discount_percent) must leave the database and the cache agreeing on the
new, discounted price, not just update whichever one happens to be convenient. Fix
src/services/product_service.py.
