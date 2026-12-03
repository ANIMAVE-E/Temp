# BUG: delete_product() removes the row from the database but never
# clears the cache entry. Anyone reading through the cache keeps
# seeing the deleted product's old price as if it still existed.
class ProductService:
    def __init__(self, product_repository):
        self.product_repository = product_repository

    def delete_product(self, product_id):
        self.product_repository.delete_from_database(product_id)
        return 'DELETED'

    def get_price(self, product_id):
        if self.product_repository.is_cached(product_id):
            return self.product_repository.read_from_cache(product_id)
        from_db = self.product_repository.read_from_database(product_id)
        if from_db is not None:
            self.product_repository.write_to_cache(product_id, from_db)
        return from_db
