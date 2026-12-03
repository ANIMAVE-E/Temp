class ProductService:
    def __init__(self, product_repository):
        self.product_repository = product_repository

    def get_price(self, product_id):
        cached = self.product_repository.read_from_cache(product_id)
        if cached is not None:
            return cached
        from_db = self.product_repository.read_from_database(product_id)
        self.product_repository.write_to_cache(product_id, from_db)
        return from_db

    # BUG: apply_discount computes a discounted price and writes it straight
    # to the cache so the next read sees it immediately, but never persists
    # the discount to the database. The database silently keeps the old
    # price, and anyone reading it directly (or after a cache eviction)
    # gets a stale, undiscounted price.
    def apply_discount(self, product_id, discount_percent):
        current_price = self.get_price(product_id)
        discounted_price = round(current_price * (1 - discount_percent / 100))
        self.product_repository.write_to_cache(product_id, discounted_price)
        return discounted_price
