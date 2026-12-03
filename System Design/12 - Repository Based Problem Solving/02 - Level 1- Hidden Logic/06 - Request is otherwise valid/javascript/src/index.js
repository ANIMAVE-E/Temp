const { CommentRepository } = require('./repositories/CommentRepository');
const { CommentService } = require('./services/CommentService');

const commentRepository = new CommentRepository();
const commentService = new CommentService(commentRepository);
module.exports = { commentRepository, commentService };
