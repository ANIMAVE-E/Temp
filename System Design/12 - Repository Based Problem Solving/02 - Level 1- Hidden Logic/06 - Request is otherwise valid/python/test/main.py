from repositories.comment_repository import CommentRepository
from services.comment_service import CommentService
from models.comment import create_comment


def run_case(comments, comment_id, requesting_user_id, expected):
    repo = CommentRepository()
    for c in comments:
        repo.save(create_comment(c['id'], c['authorId'], c['text']))
    svc = CommentService(repo)
    result = svc.delete_comment(comment_id, requesting_user_id)
    return result == expected


cases = [
    ('P1', [{'id':'c1','authorId':'u1','text':'hi'}], 'c1', 'u1', 'DELETED'),
    ('F1', [{'id':'c1','authorId':'u1','text':'hi'}], 'c1', 'u2', 'FORBIDDEN'),
    ('F2', [], 'c1', 'u1', 'NOT_FOUND'),
]
passed = 0
for case_id, comments, comment_id, requesting_user_id, expected in cases:
    ok = run_case(comments, comment_id, requesting_user_id, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
