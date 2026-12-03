def create_task(task_id, project_id, created_by_user_id, title):
    return {'id': task_id, 'projectId': project_id, 'createdByUserId': created_by_user_id, 'title': title}
