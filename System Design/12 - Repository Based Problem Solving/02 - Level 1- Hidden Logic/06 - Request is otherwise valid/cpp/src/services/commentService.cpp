#include <string>

struct Comment { std::string id, authorId, text; };

bool findComment(const std::string& id, Comment& out);
void deleteComment_repo(const std::string& id);

bool isValidDeleteRequest(const std::string& commentId, const std::string& requestingUserId) {
    return !commentId.empty() && !requestingUserId.empty();
}

// BUG: request payload validation passing is treated as equivalent to
// authorization, the actual authorship check is never done.
std::string deleteComment(const std::string& commentId, const std::string& requestingUserId) {
    if (!isValidDeleteRequest(commentId, requestingUserId)) return "INVALID_REQUEST";
    Comment comment;
    if (!findComment(commentId, comment)) return "NOT_FOUND";
    deleteComment_repo(commentId);
    return "DELETED";
}
