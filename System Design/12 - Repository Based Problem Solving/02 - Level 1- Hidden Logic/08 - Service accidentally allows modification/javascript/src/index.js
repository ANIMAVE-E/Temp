const { SettingsRepository } = require('./repositories/SettingsRepository');
const { SettingsService } = require('./services/SettingsService');

const settingsRepository = new SettingsRepository();
const settingsService = new SettingsService(settingsRepository);
module.exports = { settingsRepository, settingsService };
