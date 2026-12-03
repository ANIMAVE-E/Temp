#include <string>
#include <map>

struct Comment { std::string id, authorId, text; };

std::map<std::string, Comment>& getComments() {
    static std::map<std::string, Comment> comments;
    return comments;
}

void resetComments() {
    getComments().clear();
}

void saveComment(const std::string& id, const std::string& authorId, const std::string& text) {
    getComments()[id] = Comment{id, authorId, text};
}

bool findComment(const std::string& id, Comment& out) {
    auto& comments = getComments();
    auto it = comments.find(id);
    if (it == comments.end()) return false;
    out = it->second;
    return true;
}

void deleteComment_repo(const std::string& id) {
    getComments().erase(id);
}
