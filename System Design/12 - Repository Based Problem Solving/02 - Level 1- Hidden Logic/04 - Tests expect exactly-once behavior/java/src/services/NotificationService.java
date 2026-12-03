class NotificationService {
  SentKeyStore keyStore;
  int sentCount = 0;

  NotificationService(SentKeyStore keyStore) {
    this.keyStore = keyStore;
  }

  int sendNotification(String userId, String message, String idempotencyKey) {
    sentCount++;
    keyStore.set(idempotencyKey, userId + ":" + message);
    return sentCount;
  }
}
