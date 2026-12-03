class ProductRepository:
    def __init__(self):
        self.database = {}
        self.cache = {}

    def write_to_database(self, product_id, price):
        self.database[product_id] = price

    def read_from_database(self, product_id):
        return self.database.get(product_id)

    def write_to_cache(self, product_id, price):
        self.cache[product_id] = price

    def read_from_cache(self, product_id):
        return self.cache.get(product_id)

    def evict_from_cache(self, product_id):
        self.cache.pop(product_id, None)
