class ProjectRepository:
    def __init__(self):
        self.projects = {}

    def save(self, project):
        self.projects[project['id']] = project

    def find_by_id(self, project_id):
        return self.projects.get(project_id)
