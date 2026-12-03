class EventBus:
    def __init__(self):
        self.listener = None

    def subscribe(self, listener):
        self.listener = listener

    def publish(self, reservation_id):
        if self.listener:
            self.listener(reservation_id)
