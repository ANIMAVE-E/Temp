class CommentService:
    def __init__(self, comment_repository):
        self.comment_repository = comment_repository

    def is_valid_delete_request(self, comment_id, requesting_user_id):
        return isinstance(comment_id, str) and len(comment_id) > 0 and \
               isinstance(requesting_user_id, str) and len(requesting_user_id) > 0

    def delete_comment(self, comment_id, requesting_user_id):
        if not self.is_valid_delete_request(comment_id, requesting_user_id):
            return 'INVALID_REQUEST'
        comment = self.comment_repository.find_by_id(comment_id)
        if not comment:
            return 'NOT_FOUND'
        self.comment_repository.delete(comment_id)
        return 'DELETED'
