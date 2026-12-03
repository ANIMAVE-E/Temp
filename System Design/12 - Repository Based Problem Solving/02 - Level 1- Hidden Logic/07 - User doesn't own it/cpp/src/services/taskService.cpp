#include <string>

struct Task { std::string id, projectId, createdByUserId, title; };

bool findTask(const std::string& id, Task& out);
void deleteTask_repo(const std::string& id);

// BUG: checks whether the requesting user created the TASK itself,
// instead of checking whether they own the PROJECT the task belongs to.
std::string deleteTask(const std::string& taskId, const std::string& requestingUserId) {
    Task task;
    if (!findTask(taskId, task)) return "NOT_FOUND";
    if (task.createdByUserId != requestingUserId) return "FORBIDDEN";
    deleteTask_repo(taskId);
    return "DELETED";
}
