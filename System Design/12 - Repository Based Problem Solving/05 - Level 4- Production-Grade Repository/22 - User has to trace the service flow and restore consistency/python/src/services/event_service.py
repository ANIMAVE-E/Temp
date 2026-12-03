class EventService:
    def __init__(self, event_repository):
        self.event_repository = event_repository

    # BUG: notify_order_completion() publishes a COMPLETED event
    # regardless of what the order's actual status is. It never checks
    # order_status.
    def notify_order_completion(self, order_id, order_status):
        self.event_repository.publish_event(order_id, 'COMPLETED')
        return 'COMPLETED'
