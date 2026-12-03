from models.notification_record import create_notification_record


class NotificationService:
    def __init__(self, key_store):
        self.key_store = key_store
        self.sent_count = 0

    def send_notification(self, user_id, message, idempotency_key):
        self.sent_count += 1
        self.key_store.set(idempotency_key, create_notification_record(user_id, message, idempotency_key))
        return self.sent_count
