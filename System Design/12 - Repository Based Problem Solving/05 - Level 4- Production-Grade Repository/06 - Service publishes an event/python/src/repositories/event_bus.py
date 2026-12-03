class EventBus:
    def __init__(self):
        self.listener = None

    def subscribe(self, listener):
        self.listener = listener

    def publish(self, order_id):
        if self.listener:
            self.listener(order_id)
