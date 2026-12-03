// Only ADMIN users may change system settings, every other role (VIEWER,
// EDITOR, etc.) must be rejected.
// BUG: the role check is inverted, it rejects the role that SHOULD be
// allowed and lets every other role through, exactly backwards.
class SettingsService {
  constructor(settingsRepository) {
    this.settingsRepository = settingsRepository;
  }

  updateSetting(key, newValue, requestingUserRole) {
    if (requestingUserRole === 'ADMIN') {
      return 'FORBIDDEN';
    }
    const setting = this.settingsRepository.findByKey(key);
    if (!setting) return 'NOT_FOUND';
    setting.value = newValue;
    this.settingsRepository.save(setting);
    return 'UPDATED';
  }
}
module.exports = { SettingsService };
