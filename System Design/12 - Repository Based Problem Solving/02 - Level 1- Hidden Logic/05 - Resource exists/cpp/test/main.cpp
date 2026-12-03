#include <iostream>
#include <string>
#include <vector>

struct Document { std::string id, ownerId, content; };

void resetDocuments();
void saveDocument(const std::string& id, const std::string& ownerId, const std::string& content);
std::string updateDocument(const std::string& docId, const std::string& requestingUserId, const std::string& newContent);

bool runCase(std::vector<Document> docs, std::string docId, std::string requestingUserId, std::string newContent, std::string expected) {
    resetDocuments();
    for (auto& d : docs) saveDocument(d.id, d.ownerId, d.content);
    std::string result = updateDocument(docId, requestingUserId, newContent);
    return result == expected;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"d1","u1","old"}}, "d1", "u1", "new", "UPDATED");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"d1","u1","old"}}, "d1", "u2", "hacked", "FORBIDDEN");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({}, "d1", "u1", "new", "NOT_FOUND");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
