const { SentKeyStore } = require('./repositories/SentKeyStore');
const { NotificationService } = require('./services/NotificationService');

const keyStore = new SentKeyStore();
const notificationService = new NotificationService(keyStore);
module.exports = { keyStore, notificationService };
