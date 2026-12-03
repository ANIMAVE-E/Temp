class ProductService:
    def __init__(self, product_repository):
        self.product_repository = product_repository

    def update_price(self, product_id, new_price):
        self.product_repository.write_to_database(product_id, new_price)
        self.product_repository.write_to_cache(product_id, new_price)
        return 'UPDATED'

    def get_price(self, product_id):
        if self.product_repository.is_cached(product_id):
            return self.product_repository.read_from_cache(product_id)
        from_db = self.product_repository.read_from_database(product_id)
        self.product_repository.write_to_cache(product_id, from_db)
        return from_db

    # A slow reader: the database fetch happens now, but writing the
    # fetched value into the cache is deferred until commit_read() is
    # called, simulating a read whose cache-populate step lands after
    # some delay (e.g. a slow network hop back from a replica).
    def start_read(self, product_id):
        if self.product_repository.is_cached(product_id):
            return {'product_id': product_id, 'hit': True, 'value': self.product_repository.read_from_cache(product_id)}
        from_db = self.product_repository.read_from_database(product_id)
        return {'product_id': product_id, 'hit': False, 'value': from_db}

    # BUG: commit_read() blindly writes the value it fetched earlier into
    # the cache, even if a concurrent update has since written a fresher
    # value there. A slow reader that finishes after a fast writer silently
    # stomps the fresh value with the stale one it read earlier.
    def commit_read(self, token):
        if not token['hit']:
            self.product_repository.write_to_cache(token['product_id'], token['value'])
        return token['value']
