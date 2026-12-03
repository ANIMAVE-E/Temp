const { CommentRepository } = require('./repositories/CommentRepository');
const { CommentService } = require('./services/CommentService');
const { createComment } = require('./models/Comment');

function runCase(id, comments, commentId, requestingUserId, expected) {
  const repo = new CommentRepository();
  for (const c of comments) repo.save(createComment(c.id, c.authorId, c.text));
  const svc = new CommentService(repo);
  const result = svc.deleteComment(commentId, requestingUserId);
  return result === expected;
}

const cases = [
  { id: 'P1', comments: [{id:'c1', authorId:'u1', text:'hi'}], commentId:'c1', requestingUserId:'u1', expected: 'DELETED' },
  { id: 'F1', comments: [{id:'c1', authorId:'u1', text:'hi'}], commentId:'c1', requestingUserId:'u2', expected: 'FORBIDDEN' },
  { id: 'F2', comments: [], commentId:'c1', requestingUserId:'u1', expected: 'NOT_FOUND' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.comments, c.commentId, c.requestingUserId, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
