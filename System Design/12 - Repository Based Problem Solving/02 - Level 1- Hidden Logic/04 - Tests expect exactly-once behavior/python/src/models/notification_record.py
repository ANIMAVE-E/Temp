def create_notification_record(user_id, message, idempotency_key):
    return {'userId': user_id, 'message': message, 'idempotencyKey': idempotency_key}
