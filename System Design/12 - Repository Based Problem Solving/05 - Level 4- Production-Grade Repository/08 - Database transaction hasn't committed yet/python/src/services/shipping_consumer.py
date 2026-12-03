class ShippingConsumer:
    def __init__(self, reservation_repository):
        self.reservation_repository = reservation_repository
        self.results = {}

    def handle_event(self, reservation_id):
        sku = self.reservation_repository.get_sku(reservation_id)
        self.results[reservation_id] = sku

    def get_result(self, reservation_id):
        return self.results.get(reservation_id)
