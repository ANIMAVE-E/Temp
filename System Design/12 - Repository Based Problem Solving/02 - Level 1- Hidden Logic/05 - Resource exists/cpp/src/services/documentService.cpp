#include <string>

struct Document { std::string id, ownerId, content; };

bool findDocument(const std::string& id, Document& out);
void saveDocument(const std::string& id, const std::string& ownerId, const std::string& content);

// BUG: only checks that the document exists, never checks that the
// requesting user actually owns it.
std::string updateDocument(const std::string& docId, const std::string& requestingUserId, const std::string& newContent) {
    Document doc;
    if (!findDocument(docId, doc)) return "NOT_FOUND";
    saveDocument(doc.id, doc.ownerId, newContent);
    return "UPDATED";
}
