class CommentService {
  CommentRepository commentRepository;
  CommentService(CommentRepository commentRepository) { this.commentRepository = commentRepository; }

  boolean isValidDeleteRequest(String commentId, String requestingUserId) {
    return commentId != null && !commentId.isEmpty() && requestingUserId != null && !requestingUserId.isEmpty();
  }

  String deleteComment(String commentId, String requestingUserId) {
    if (!isValidDeleteRequest(commentId, requestingUserId)) return "INVALID_REQUEST";
    CommentModel comment = commentRepository.findById(commentId);
    if (comment == null) return "NOT_FOUND";
    commentRepository.delete(commentId);
    return "DELETED";
  }
}
