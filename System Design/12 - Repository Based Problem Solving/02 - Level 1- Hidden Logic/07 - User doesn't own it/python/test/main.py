from repositories.project_repository import ProjectRepository
from repositories.task_repository import TaskRepository
from services.task_service import TaskService
from models.task import create_task


def run_case(projects, tasks, task_id, requesting_user_id, expected):
    project_repo = ProjectRepository()
    for p in projects:
        project_repo.save(p)
    task_repo = TaskRepository()
    for t in tasks:
        task_repo.save(create_task(t['id'], t['projectId'], t['createdByUserId'], t['title']))
    svc = TaskService(task_repo, project_repo)
    result = svc.delete_task(task_id, requesting_user_id)
    return result == expected


cases = [
    ('P1', [{'id':'proj1','ownerId':'u1'}], [{'id':'t1','projectId':'proj1','createdByUserId':'u2','title':'x'}], 't1', 'u1', 'DELETED'),
    ('F1', [{'id':'proj1','ownerId':'u1'}], [{'id':'t1','projectId':'proj1','createdByUserId':'u2','title':'x'}], 't1', 'u2', 'FORBIDDEN'),
    ('F2', [{'id':'proj1','ownerId':'u1'}], [], 't1', 'u1', 'NOT_FOUND'),
]
passed = 0
for case_id, projects, tasks, task_id, requesting_user_id, expected in cases:
    ok = run_case(projects, tasks, task_id, requesting_user_id, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
