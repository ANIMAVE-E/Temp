from repositories.document_repository import DocumentRepository
from services.document_service import DocumentService
from models.document import create_document


def run_case(docs, doc_id, requesting_user_id, new_content, expected):
    repo = DocumentRepository()
    for d in docs:
        repo.save(create_document(d['id'], d['ownerId'], d['content']))
    svc = DocumentService(repo)
    result = svc.update_document(doc_id, requesting_user_id, new_content)
    return result == expected


cases = [
    ('P1', [{'id':'d1','ownerId':'u1','content':'old'}], 'd1', 'u1', 'new', 'UPDATED'),
    ('F1', [{'id':'d1','ownerId':'u1','content':'old'}], 'd1', 'u2', 'hacked', 'FORBIDDEN'),
    ('F2', [], 'd1', 'u1', 'new', 'NOT_FOUND'),
]
passed = 0
for case_id, docs, doc_id, requesting_user_id, new_content, expected in cases:
    ok = run_case(docs, doc_id, requesting_user_id, new_content, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
