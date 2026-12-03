#include <iostream>
#include <string>
#include <vector>

struct Comment { std::string id, authorId, text; };

void resetComments();
void saveComment(const std::string& id, const std::string& authorId, const std::string& text);
std::string deleteComment(const std::string& commentId, const std::string& requestingUserId);

bool runCase(std::vector<Comment> comments, std::string commentId, std::string requestingUserId, std::string expected) {
    resetComments();
    for (auto& c : comments) saveComment(c.id, c.authorId, c.text);
    std::string result = deleteComment(commentId, requestingUserId);
    return result == expected;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"c1","u1","hi"}}, "c1", "u1", "DELETED");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"c1","u1","hi"}}, "c1", "u2", "FORBIDDEN");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({}, "c1", "u1", "NOT_FOUND");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
