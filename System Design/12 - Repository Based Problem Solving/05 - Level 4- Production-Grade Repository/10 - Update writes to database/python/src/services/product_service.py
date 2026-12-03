# BUG: update_price() writes the new price to the database but never
# touches the cache. The database is correct, but any reader going
# through the cache keeps seeing the old price indefinitely.
class ProductService:
    def __init__(self, product_repository):
        self.product_repository = product_repository

    def update_price(self, product_id, new_price):
        self.product_repository.write_to_database(product_id, new_price)
        return 'UPDATED'

    def get_price(self, product_id):
        cached = self.product_repository.read_from_cache(product_id)
        if cached is not None:
            return cached
        from_db = self.product_repository.read_from_database(product_id)
        self.product_repository.write_to_cache(product_id, from_db)
        return from_db
