class TaskRepository:
    def __init__(self):
        self.tasks = {}

    def save(self, task):
        self.tasks[task['id']] = task

    def find_by_id(self, task_id):
        return self.tasks.get(task_id)

    def delete(self, task_id):
        self.tasks.pop(task_id, None)
