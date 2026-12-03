import java.util.*;

class SettingsRepository {
  Map<String, SettingModel> settings = new HashMap<>();
  void save(SettingModel s) { settings.put(s.key, s); }
  SettingModel findByKey(String key) { return settings.get(key); }
}
