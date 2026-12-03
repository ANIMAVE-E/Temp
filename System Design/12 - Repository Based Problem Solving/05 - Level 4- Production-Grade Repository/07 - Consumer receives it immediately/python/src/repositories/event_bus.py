class EventBus:
    def __init__(self):
        self.listener = None

    def subscribe(self, listener):
        self.listener = listener

    def publish(self, user_id):
        if self.listener:
            self.listener(user_id)
