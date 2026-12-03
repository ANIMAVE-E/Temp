class EventRepository:
    def __init__(self):
        self.events = {}

    def publish_event(self, order_id, event_type):
        self.events[order_id] = event_type

    def get_last_event(self, order_id):
        return self.events.get(order_id)
