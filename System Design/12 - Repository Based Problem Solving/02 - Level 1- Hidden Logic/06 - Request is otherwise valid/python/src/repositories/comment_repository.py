class CommentRepository:
    def __init__(self):
        self.comments = {}

    def save(self, comment):
        self.comments[comment['id']] = comment

    def find_by_id(self, comment_id):
        return self.comments.get(comment_id)

    def delete(self, comment_id):
        self.comments.pop(comment_id, None)
