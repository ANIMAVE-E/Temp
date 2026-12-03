class CommentRepository {
  constructor() { this.comments = {}; }
  save(comment) { this.comments[comment.id] = comment; }
  findById(id) { return this.comments[id] || null; }
  delete(id) { delete this.comments[id]; }
}
module.exports = { CommentRepository };
