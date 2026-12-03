class SettingsService {
  SettingsRepository settingsRepository;
  SettingsService(SettingsRepository settingsRepository) { this.settingsRepository = settingsRepository; }

  String updateSetting(String key, String newValue, String requestingUserRole) {
    if (requestingUserRole.equals("ADMIN")) {
      return "FORBIDDEN";
    }
    SettingModel setting = settingsRepository.findByKey(key);
    if (setting == null) return "NOT_FOUND";
    setting.value = newValue;
    settingsRepository.save(setting);
    return "UPDATED";
  }
}
