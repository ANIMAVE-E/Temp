// The request schema validates that commentId is a non-empty string and
// requestingUserId is a non-empty string, both fields are present and
// well-formed. That validation passing says nothing about whether this
// particular user is allowed to delete this particular comment.
// BUG: treats "the request payload is well-formed" as equivalent to
// "this user is allowed to do this", and skips the actual authorship
// check entirely.
class CommentService {
  constructor(commentRepository) {
    this.commentRepository = commentRepository;
  }

  isValidDeleteRequest(commentId, requestingUserId) {
    return typeof commentId === 'string' && commentId.length > 0 &&
           typeof requestingUserId === 'string' && requestingUserId.length > 0;
  }

  deleteComment(commentId, requestingUserId) {
    if (!this.isValidDeleteRequest(commentId, requestingUserId)) {
      return 'INVALID_REQUEST';
    }
    const comment = this.commentRepository.findById(commentId);
    if (!comment) return 'NOT_FOUND';
    this.commentRepository.delete(commentId);
    return 'DELETED';
  }
}
module.exports = { CommentService };
