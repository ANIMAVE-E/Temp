class TaskModel {
  String id, projectId, createdByUserId, title;
  TaskModel(String id, String projectId, String createdByUserId, String title) {
    this.id=id; this.projectId=projectId; this.createdByUserId=createdByUserId; this.title=title;
  }
}
