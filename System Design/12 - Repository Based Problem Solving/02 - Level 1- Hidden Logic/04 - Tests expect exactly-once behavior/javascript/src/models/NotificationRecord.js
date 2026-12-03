function createNotificationRecord(userId, message, idempotencyKey) {
  return { userId, message, idempotencyKey };
}
module.exports = { createNotificationRecord };
