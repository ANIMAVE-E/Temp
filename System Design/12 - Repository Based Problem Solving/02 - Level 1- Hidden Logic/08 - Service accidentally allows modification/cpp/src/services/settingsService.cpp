#include <string>

bool findSetting(const std::string& key, std::string& out);
void saveSetting(const std::string& key, const std::string& value);

// BUG: the role check is inverted, it rejects the role that SHOULD be
// allowed and lets every other role through.
std::string updateSetting(const std::string& key, const std::string& newValue, const std::string& requestingUserRole) {
    if (requestingUserRole == "ADMIN") {
        return "FORBIDDEN";
    }
    std::string existing;
    if (!findSetting(key, existing)) return "NOT_FOUND";
    saveSetting(key, newValue);
    return "UPDATED";
}
