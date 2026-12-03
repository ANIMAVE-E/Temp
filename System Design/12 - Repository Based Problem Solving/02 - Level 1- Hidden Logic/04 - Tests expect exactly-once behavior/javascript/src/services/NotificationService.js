const { createNotificationRecord } = require('../models/NotificationRecord');

class NotificationService {
  constructor(keyStore) {
    this.keyStore = keyStore;
    this.sentCount = 0;
  }

  // BUG: no idempotency check, every call sends again, even a retry of
  // the exact same request with the same key.
  sendNotification(userId, message, idempotencyKey) {
    this.sentCount++;
    this.keyStore.set(idempotencyKey, createNotificationRecord(userId, message, idempotencyKey));
    return this.sentCount;
  }
}
module.exports = { NotificationService };
