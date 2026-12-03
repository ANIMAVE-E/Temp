#include <iostream>
#include <string>
#include <vector>

struct Project { std::string id, ownerId; };
struct Task { std::string id, projectId, createdByUserId, title; };

void resetAll();
void saveProject(const std::string& id, const std::string& ownerId);
void saveTask(const std::string& id, const std::string& projectId, const std::string& createdByUserId, const std::string& title);
std::string deleteTask(const std::string& taskId, const std::string& requestingUserId);

bool runCase(std::vector<Project> projects, std::vector<Task> tasks, std::string taskId, std::string requestingUserId, std::string expected) {
    resetAll();
    for (auto& p : projects) saveProject(p.id, p.ownerId);
    for (auto& t : tasks) saveTask(t.id, t.projectId, t.createdByUserId, t.title);
    std::string result = deleteTask(taskId, requestingUserId);
    return result == expected;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"proj1","u1"}}, {{"t1","proj1","u2","x"}}, "t1", "u1", "DELETED");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"proj1","u1"}}, {{"t1","proj1","u2","x"}}, "t1", "u2", "FORBIDDEN");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"proj1","u1"}}, {}, "t1", "u1", "NOT_FOUND");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
