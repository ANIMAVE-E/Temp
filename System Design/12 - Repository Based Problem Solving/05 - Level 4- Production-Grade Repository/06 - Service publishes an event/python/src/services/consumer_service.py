class ConsumerService:
    def __init__(self, order_repository):
        self.order_repository = order_repository
        self.results = {}

    def handle_event(self, order_id):
        found = self.order_repository.record_exists(order_id)
        self.results[order_id] = 'FOUND' if found else 'NOT_FOUND'

    def get_result(self, order_id):
        return self.results.get(order_id)
