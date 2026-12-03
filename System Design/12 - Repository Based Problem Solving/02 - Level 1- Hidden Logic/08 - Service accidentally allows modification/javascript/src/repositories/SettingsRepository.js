class SettingsRepository {
  constructor() { this.settings = {}; }
  save(setting) { this.settings[setting.key] = setting; }
  findByKey(key) { return this.settings[key] || null; }
}
module.exports = { SettingsRepository };
