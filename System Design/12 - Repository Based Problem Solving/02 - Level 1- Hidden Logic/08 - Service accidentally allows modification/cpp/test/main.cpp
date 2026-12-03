#include <iostream>
#include <string>
#include <vector>

struct Setting { std::string key, value; };

void resetSettings();
void saveSetting(const std::string& key, const std::string& value);
std::string updateSetting(const std::string& key, const std::string& newValue, const std::string& requestingUserRole);

bool runCase(std::vector<Setting> settings, std::string key, std::string newValue, std::string role, std::string expected) {
    resetSettings();
    for (auto& s : settings) saveSetting(s.key, s.value);
    std::string result = updateSetting(key, newValue, role);
    return result == expected;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"maxUsers","10"}}, "maxUsers", "20", "ADMIN", "UPDATED");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"maxUsers","10"}}, "maxUsers", "999", "VIEWER", "FORBIDDEN");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({}, "maxUsers", "20", "ADMIN", "NOT_FOUND");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
