#include <string>
#include <map>

std::map<std::string, std::string>& getSettings() {
    static std::map<std::string, std::string> settings;
    return settings;
}

void resetSettings() {
    getSettings().clear();
}

void saveSetting(const std::string& key, const std::string& value) {
    getSettings()[key] = value;
}

bool findSetting(const std::string& key, std::string& out) {
    auto& s = getSettings();
    auto it = s.find(key);
    if (it == s.end()) return false;
    out = it->second;
    return true;
}
