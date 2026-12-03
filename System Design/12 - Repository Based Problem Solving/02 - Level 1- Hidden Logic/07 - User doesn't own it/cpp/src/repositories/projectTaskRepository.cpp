#include <string>
#include <map>

struct Project { std::string id, ownerId; };
struct Task { std::string id, projectId, createdByUserId, title; };

std::map<std::string, Project>& getProjects() {
    static std::map<std::string, Project> projects;
    return projects;
}
std::map<std::string, Task>& getTasks() {
    static std::map<std::string, Task> tasks;
    return tasks;
}

void resetAll() {
    getProjects().clear();
    getTasks().clear();
}

void saveProject(const std::string& id, const std::string& ownerId) {
    getProjects()[id] = Project{id, ownerId};
}
bool findProject(const std::string& id, Project& out) {
    auto& p = getProjects();
    auto it = p.find(id);
    if (it == p.end()) return false;
    out = it->second;
    return true;
}

void saveTask(const std::string& id, const std::string& projectId, const std::string& createdByUserId, const std::string& title) {
    getTasks()[id] = Task{id, projectId, createdByUserId, title};
}
bool findTask(const std::string& id, Task& out) {
    auto& t = getTasks();
    auto it = t.find(id);
    if (it == t.end()) return false;
    out = it->second;
    return true;
}
void deleteTask_repo(const std::string& id) {
    getTasks().erase(id);
}
