#include <string>
#include <map>

struct Document { std::string id, ownerId, content; };

std::map<std::string, Document>& getDocuments() {
    static std::map<std::string, Document> documents;
    return documents;
}

void resetDocuments() {
    getDocuments().clear();
}

void saveDocument(const std::string& id, const std::string& ownerId, const std::string& content) {
    getDocuments()[id] = Document{id, ownerId, content};
}

bool findDocument(const std::string& id, Document& out) {
    auto& docs = getDocuments();
    auto it = docs.find(id);
    if (it == docs.end()) return false;
    out = it->second;
    return true;
}
