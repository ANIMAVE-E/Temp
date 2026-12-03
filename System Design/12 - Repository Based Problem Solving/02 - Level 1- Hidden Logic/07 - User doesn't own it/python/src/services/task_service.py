class TaskService:
    def __init__(self, task_repository, project_repository):
        self.task_repository = task_repository
        self.project_repository = project_repository

    def delete_task(self, task_id, requesting_user_id):
        task = self.task_repository.find_by_id(task_id)
        if not task:
            return 'NOT_FOUND'
        if task['createdByUserId'] != requesting_user_id:
            return 'FORBIDDEN'
        self.task_repository.delete(task_id)
        return 'DELETED'
