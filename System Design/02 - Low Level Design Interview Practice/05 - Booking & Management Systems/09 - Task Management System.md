# Task Management System

*Low Level Design Interview Practice › Booking & Management Systems*

Difficulty: **N/A** · Asked: **Medium** · Companies: Atlassian, Asana, Microsoft · Full Access

Source: https://algorithmxlr8.io/lld-problems/task-management-system

## Content

## 1. Problem Statement

Design a **Task Management System** that lets users create tasks, declare **dependencies** between them ("this task cannot start until that one is done"), and pick the next task to work on. A task cannot be started while any of its dependencies are incomplete, and the system must **reject any new dependency that would create a cycle** in the dependency graph (a task indirectly depending on itself). When choosing what to work on next, the system picks the **highest-priority task among those that are currently unblocked**.- **Actors:** User (creates tasks, adds dependencies, starts and completes work), TaskManagementService (the core orchestrator).
- **Scope:** a single workspace of tasks with a directed dependency graph, priority-based next-task selection, and status lifecycle tracking.

The distinguishing mechanic is graph-based: dependencies form a directed graph over tasks, and adding an edge requires a reachability check to detect and reject cycles, something no prior LLD problem in this set has needed.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Task creation:** create a task with a title and a priority (LOW, MEDIUM, HIGH), starting in TODO status.
- **Dependencies:** declare that one task depends on another; the system rejects the dependency if it would create a cycle.
- **Starting work:** a task can move to IN_PROGRESS only if every task it depends on is already DONE.
- **Completing work:** an IN_PROGRESS task can be marked DONE.
- **Next task selection:** among unblocked TODO tasks (all dependencies DONE), return the highest-priority one to work on next.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/task-management-system/1784903394403-106280610.png)

- **Scalability:** supporting many tasks and dependency edges must not require touching existing workflow logic.
- **Extensibility:** a different next-task selection policy should plug in without rewriting the service.
- **Maintainability:** prioritization, notification, and task creation are isolated in their own classes.
- **Performance:** the cycle check is a graph traversal bounded by the number of tasks and edges, which stays small for a single workspace.
- **Thread safety:** two requests starting the same task concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Can a task have multiple dependencies, or just one?
- Should completing a task automatically unblock and notify dependents, or is that discovered lazily on the next startTask call?
- Should removing a dependency be supported, in addition to adding one?
- Is priority the only factor in next-task selection, or should task age or assignee workload also matter?
- Should a task be allowed to depend on itself directly (a self-loop), or is that always rejected as a trivial cycle?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- A task may depend on any number of other tasks; the dependency graph is a general directed graph, not restricted to a tree.
- Completing a task does not eagerly notify or unblock dependents; whether a task is unblocked is computed on demand, when startTask or getNextAvailableTask is called.
- Removing a dependency once added is out of scope for this design.
- A direct self-dependency (a task depending on itself) is treated as a cycle of length one and rejected by the same check as any longer cycle.

---

## 6. Core Entities

The design centers on **three core entities**:

![](../images/task-management-system/1784903396065-208347862.png)

- **Task:** a unit of work with a title, priority, status, and a set of dependency task ids.
- **TaskStatus:** an enum (TODO, IN_PROGRESS, DONE).
- **TaskPriority:** an enum (LOW, MEDIUM, HIGH).

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/task-management-system/1784903397468-646034901.png)

- **Task to Task (depends on)** is many-to-many, forming a directed graph.
- **Task to TaskStatus** is one-to-one.
- **Task to TaskPriority** is one-to-one.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/task-management-system/1784903409925-410974862.png)

---

## 9. Design Patterns Used

Three patterns keep prioritization, notification, and task creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Next-Task Prioritization)

**Why needed:** how the "next task to work on" is chosen among unblocked tasks is a policy decision (highest priority first today, perhaps oldest-first or assignee-aware tomorrow) that changes independently of the dependency-tracking workflow.

![](../images/task-management-system/1784903398872-775591652.png)

**Why it is the best fit:** a new selection policy is a new strategy implementation, with zero changes to TaskManagementService. **What it solves:** it isolates a frequently-revised planning policy from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** task creation, dependency rejections, starts, blocks, and completions are all events a real project-tracking system would want to react to (activity feeds, notifications).

![](../images/task-management-system/1784903400589-520216692.png)

**Why it is the best fit:** TaskManagementService does not need to know who is listening. **What it solves:** it decouples the core workflow from side effects.

### 9.3 Factory Pattern (Task Creation)

**Why needed:** task id generation should not be scattered across calling code.

![](../images/task-management-system/1784903402104-34805571.png)

**Why it is the best fit:** creating tasks always goes through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Task:** attributes taskId, title, priority, status, dependencies; responsibility: represent one unit of work and its prerequisites.
- **TaskFactory:** method createTask(title, priority); responsibility: generate sequential task ids.
- **TaskManagementService:** the orchestrator; responsibility: manage the dependency graph, enforce the cycle check, gate task starts, select the next task, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/task-management-system/1784903403724-741290592.png)

- **TaskPrioritizationStrategy:** pickNext(unblockedTodoTasks): returns the task to work on next among the eligible candidates, or null if none are eligible.
- **TaskObserver:** onTaskCreated / onDependencyRejected / onTaskStarted / onTaskBlocked / onTaskCompleted: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **dependency successfully added**, a **dependency rejected for creating a cycle**, and a **blocked start that later succeeds once the dependency completes**.

### 12.1 Dependency Added

![](../images/task-management-system/1784903412128-540708286.png)

### 12.2 Dependency Rejected for Creating a Cycle

![](../images/task-management-system/1784903414188-115941166.png)

### 12.3 Blocked Start, Then Success After Dependency Completes

![](../images/task-management-system/1784903415870-588861824.png)

---

## 13. Important Workflows

The **end-to-end workflows**, alongside their rejection branches, look like this:

![](../images/task-management-system/1784903405199-2054299.png)

- **Dependency path:** add dependency → reachability check finds no existing path back → edge added.
- **Cycle rejection path:** add dependency → reachability check finds an existing path back → rejected.
- **Start path:** start task → all dependencies DONE → mark IN_PROGRESS, or → an incomplete dependency exists → rejected as blocked.
- **Selection path:** pick next task → filter to unblocked TODO tasks → choose the highest-priority one.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **createTask(title, priority):** creates a new task in TODO status with no dependencies.
- **addDependency(taskId, dependsOnId):** records that taskId depends on dependsOnId, or throws if that would create a cycle.
- **startTask(taskId):** transitions a task to IN_PROGRESS if every dependency is DONE, or throws if blocked.
- **completeTask(taskId):** transitions an IN_PROGRESS task to DONE.
- **getNextAvailableTask():** returns the highest-priority unblocked TODO task, or null if none qualify.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/task-management-system/1784903406836-327517501.png)

- **DependencyCycleException:** the requested dependency edge would create a cycle in the dependency graph.
- **TaskBlockedException:** startTask is called while at least one dependency is not yet DONE.
- **InvalidTaskException:** an unknown task id, or completeTask called on a task that is not IN_PROGRESS.

---

## 16. Concurrency Considerations

The **critical race** is two requests starting the exact same task at the same moment.

![](../images/task-management-system/1784903408368-222767760.png)

Synchronizing the dependency-check-and-status-update step per task ensures the check and the transition happen **atomically**, so a task cannot be started twice.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new prioritization policy (oldest-first, assignee-aware) is a new TaskPrioritizationStrategy implementation.
- A new notification channel (activity feed, email digest) is a new TaskObserver implementation.
- Eager unblocking (notifying dependents the moment a dependency completes) can be added inside completeTask without changing the public API.
- Dependency removal can be added as a new service method, reusing the same reachability check in reverse to keep the graph consistent.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Task tracks state and its own dependency set, TaskPrioritizationStrategy decides ordering, TaskObserver reacts to events, each for one reason to change.
- **Open/Closed:** new prioritization or notification behavior extends via new classes, not edits to TaskManagementService.
- **Liskov Substitution:** any TaskPrioritizationStrategy or TaskObserver implementation can replace another without breaking the service.
- **Interface Segregation:** TaskObserver exposes only the five lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** TaskManagementService depends on the TaskPrioritizationStrategy and TaskObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A task with zero dependencies is always eligible to start immediately.
- A direct self-dependency (a task depending on itself) is caught by the same reachability check as a longer cycle and rejected.
- getNextAvailableTask returns null when every TODO task has at least one incomplete dependency.
- Completing a task that is not currently IN_PROGRESS (e.g., still TODO) throws InvalidTaskException.

---

## 20. Complexity Analysis

- **addDependency:** O(tasks plus edges) for the reachability check (a graph traversal from the prospective dependency back toward the task).
- **startTask:** O(direct dependencies of the task) to check completeness.
- **getNextAvailableTask:** O(tasks times average dependency count) to filter unblocked tasks, then O(unblocked tasks) to pick the highest priority.
- **Space:** O(tasks plus dependency edges) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/task-management-system/1784903418255-721716428.png)

- TaskDependency is a self-referencing join table on Task, recording each (taskId, dependsOnTaskId) edge.
- An index on TaskDependency(dependsOnTaskId) speeds up the reachability traversal used by the cycle check.

---

## 22. Improvements & Follow-Up Questions

- Eagerly notify and re-evaluate dependents the moment a dependency completes, instead of only checking lazily on startTask.
- Support dependency removal, reusing the reachability logic to keep the graph valid.
- Add assignee-aware prioritization (e.g., balance workload across users) as an alternative TaskPrioritizationStrategy.
- In a distributed deployment, move task-status locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

TaskStatus, TaskPriority, Task and TaskFactory:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        TaskFactory factory = new TaskFactory();
        Task design = factory.createTask("Design API", TaskPriority.HIGH);
        Task implement = factory.createTask("Implement API", TaskPriority.MEDIUM);
        implement.addDependency(design.getTaskId());

        System.out.println(design.getTaskId() + " | " + design.getTitle() + " | " + design.getPriority() + " | " + design.getStatus());
        System.out.println(implement.getTaskId() + " | " + implement.getTitle() + " | " + implement.getPriority() + " | " + implement.getStatus());
        for (String dep : implement.getDependencies()) {
            System.out.println(implement.getTaskId() + " depends on " + dep);
        }
        design.setStatus(TaskStatus.IN_PROGRESS);
        System.out.println(design.getTaskId() + " is now " + design.getStatus());
    }
}

// Lifecycle status of a single task.
enum TaskStatus {
    TODO,        // not started yet
    IN_PROGRESS, // currently being worked on
    DONE         // finished
}

// How urgently a task should be worked on.
enum TaskPriority {
    LOW, MEDIUM, HIGH
}

// A single unit of work with its own dependency set.
class Task {
    private final String taskId;              // unique id, e.g. TASK-1
    private final String title;               // display title
    private final TaskPriority priority;       // urgency tier
    private TaskStatus status;                 // current lifecycle state
    private final java.util.Set<String> dependencies = new java.util.HashSet<>(); // task ids that must be DONE first

    public Task(String taskId, String title, TaskPriority priority) {
        this.taskId = taskId;      // store id
        this.title = title;         // store title
        this.priority = priority;   // store priority
        this.status = TaskStatus.TODO; // new tasks start as TODO
    }

    public String getTaskId() { return taskId; }               // id getter
    public String getTitle() { return title; }                  // title getter
    public TaskPriority getPriority() { return priority; }       // priority getter
    public TaskStatus getStatus() { return status; }              // status getter
    public void setStatus(TaskStatus status) { this.status = status; } // status setter
    public java.util.Set<String> getDependencies() { return dependencies; } // dependencies getter
    public void addDependency(String dependsOnId) { dependencies.add(dependsOnId); } // record a new dependency
}

// Creates tasks with sequential ids.
class TaskFactory {
    private int counter = 0; // running id counter across all tasks created

    public Task createTask(String title, TaskPriority priority) {
        counter++;                                   // bump id counter
        return new Task("TASK-" + counter, title, priority); // e.g. TASK-1
    }
}
```

**python**

```python
from enum import Enum

# Lifecycle status of a single task.
class TaskStatus(Enum):
    TODO = "TODO"                 # not started yet
    IN_PROGRESS = "IN_PROGRESS"  # currently being worked on
    DONE = "DONE"                  # finished

# How urgently a task should be worked on.
class TaskPriority(Enum):
    LOW = 1
    MEDIUM = 2
    HIGH = 3

# A single unit of work with its own dependency set.
class Task:
    def __init__(self, task_id, title, priority):
        self.task_id = task_id      # unique id, e.g. TASK-1
        self.title = title            # display title
        self.priority = priority      # urgency tier
        self.status = TaskStatus.TODO  # new tasks start as TODO
        self.dependencies = set()      # task ids that must be DONE first

    def add_dependency(self, depends_on_id):
        self.dependencies.add(depends_on_id)  # record a new dependency

# Creates tasks with sequential ids.
class TaskFactory:
    def __init__(self):
        self.counter = 0  # running id counter across all tasks created

    def create_task(self, title, priority):
        self.counter += 1  # bump id counter
        return Task(f"TASK-{self.counter}", title, priority)  # e.g. TASK-1


def main():
    factory = TaskFactory()
    design = factory.create_task("Design API", TaskPriority.HIGH)
    implement = factory.create_task("Implement API", TaskPriority.MEDIUM)
    implement.add_dependency(design.task_id)

    print(f"{design.task_id} | {design.title} | {design.priority.name} | {design.status.name}")
    print(f"{implement.task_id} | {implement.title} | {implement.priority.name} | {implement.status.name}")
    for dep in implement.dependencies:
        print(f"{implement.task_id} depends on {dep}")
    design.status = TaskStatus.IN_PROGRESS
    print(f"{design.task_id} is now {design.status.name}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <set>
using namespace std;

// Lifecycle status of a single task.
enum class TaskStatus { TODO, IN_PROGRESS, DONE };

// How urgently a task should be worked on.
enum class TaskPriority { LOW, MEDIUM, HIGH };

// A single unit of work with its own dependency set.
class Task {
public:
    string taskId;             // unique id, e.g. TASK-1
    string title;                // display title
    TaskPriority priority;       // urgency tier
    TaskStatus status;           // current lifecycle state
    set<string> dependencies;    // task ids that must be DONE first

    Task() {}
    Task(string id, string t, TaskPriority p)
        : taskId(id), title(t), priority(p), status(TaskStatus::TODO) {}
    // constructor stores id, title, and priority; starts the task as TODO

    void addDependency(string dependsOnId) { dependencies.insert(dependsOnId); } // record a new dependency
};

// Creates tasks with sequential ids.
class TaskFactory {
    int counter = 0; // running id counter across all tasks created

public:
    Task createTask(string title, TaskPriority priority) {
        counter++;                                          // bump id counter
        return Task("TASK-" + to_string(counter), title, priority); // e.g. TASK-1
    }
};

string priorityName(TaskPriority p) {
    switch (p) {
        case TaskPriority::LOW: return "LOW";
        case TaskPriority::MEDIUM: return "MEDIUM";
        case TaskPriority::HIGH: return "HIGH";
    }
    return "UNKNOWN";
}

string statusName(TaskStatus s) {
    switch (s) {
        case TaskStatus::TODO: return "TODO";
        case TaskStatus::IN_PROGRESS: return "IN_PROGRESS";
        case TaskStatus::DONE: return "DONE";
    }
    return "UNKNOWN";
}

int main() {
    TaskFactory factory;
    Task design = factory.createTask("Design API", TaskPriority::HIGH);
    Task implement = factory.createTask("Implement API", TaskPriority::MEDIUM);
    implement.addDependency(design.taskId);

    cout << design.taskId << " | " << design.title << " | " << priorityName(design.priority) << " | " << statusName(design.status) << endl;
    cout << implement.taskId << " | " << implement.title << " | " << priorityName(implement.priority) << " | " << statusName(implement.status) << endl;
    for (const string& dep : implement.dependencies) {
        cout << implement.taskId << " depends on " << dep << endl;
    }
    design.status = TaskStatus::IN_PROGRESS;
    cout << design.taskId << " is now " << statusName(design.status) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum TaskStatus
{
    TODO,
    IN_PROGRESS,
    DONE
}

enum TaskPriority
{
    LOW,
    MEDIUM,
    HIGH
}

class Task
{
    private readonly HashSet<string> dependencies = new HashSet<string>();

    public Task(string taskId, string title, TaskPriority priority)
    {
        TaskId = taskId;
        Title = title;
        Priority = priority;
        Status = TaskStatus.TODO;
    }

    public string TaskId { get; private set; }
    public string Title { get; private set; }
    public TaskPriority Priority { get; private set; }
    public TaskStatus Status { get; set; }
    public HashSet<string> Dependencies { get { return dependencies; } }

    public void AddDependency(string dependsOnId)
    {
        dependencies.Add(dependsOnId);
    }
}

class TaskFactory
{
    private int counter = 0;

    public Task CreateTask(string title, TaskPriority priority)
    {
        counter++;
        return new Task("TASK-" + counter, title, priority);
    }
}

class Program
{
    static void Main(string[] args)
    {
        TaskFactory factory = new TaskFactory();
        Task design = factory.CreateTask("Design API", TaskPriority.HIGH);
        Task implement = factory.CreateTask("Implement API", TaskPriority.MEDIUM);
        implement.AddDependency(design.TaskId);

        Console.WriteLine(design.TaskId + " | " + design.Title + " | " + design.Priority + " | " + design.Status);
        Console.WriteLine(implement.TaskId + " | " + implement.Title + " | " + implement.Priority + " | " + implement.Status);
        foreach (string dep in implement.Dependencies)
        {
            Console.WriteLine(implement.TaskId + " depends on " + dep);
        }
        design.Status = TaskStatus.IN_PROGRESS;
        Console.WriteLine(design.TaskId + " is now " + design.Status);
    }
}

```

**go**

```go
package main

import "fmt"

type TaskStatus int

const (
	Todo TaskStatus = iota
	InProgress
	Done
)

func (s TaskStatus) String() string {
	switch s {
	case Todo:
		return "TODO"
	case InProgress:
		return "IN_PROGRESS"
	case Done:
		return "DONE"
	}
	return "UNKNOWN"
}

type TaskPriority int

const (
	Low TaskPriority = iota
	Medium
	High
)

func (p TaskPriority) String() string {
	switch p {
	case Low:
		return "LOW"
	case Medium:
		return "MEDIUM"
	case High:
		return "HIGH"
	}
	return "UNKNOWN"
}

type Task struct {
	taskID       string
	title        string
	priority     TaskPriority
	status       TaskStatus
	dependencies map[string]bool
}

func NewTask(taskID, title string, priority TaskPriority) *Task {
	return &Task{taskID: taskID, title: title, priority: priority, status: Todo, dependencies: map[string]bool{}}
}

func (t *Task) TaskID() string                   { return t.taskID }
func (t *Task) Title() string                    { return t.title }
func (t *Task) Priority() TaskPriority           { return t.priority }
func (t *Task) Status() TaskStatus               { return t.status }
func (t *Task) SetStatus(status TaskStatus)      { t.status = status }
func (t *Task) Dependencies() map[string]bool    { return t.dependencies }
func (t *Task) AddDependency(dependsOnID string) { t.dependencies[dependsOnID] = true }

type TaskFactory struct {
	counter int
}

func (f *TaskFactory) CreateTask(title string, priority TaskPriority) *Task {
	f.counter++
	return NewTask(fmt.Sprintf("TASK-%d", f.counter), title, priority)
}

func main() {
	factory := &TaskFactory{}
	design := factory.CreateTask("Design API", High)
	implement := factory.CreateTask("Implement API", Medium)
	implement.AddDependency(design.TaskID())

	fmt.Println(design.TaskID() + " | " + design.Title() + " | " + design.Priority().String() + " | " + design.Status().String())
	fmt.Println(implement.TaskID() + " | " + implement.Title() + " | " + implement.Priority().String() + " | " + implement.Status().String())
	for dep := range implement.Dependencies() {
		fmt.Println(implement.TaskID() + " depends on " + dep)
	}
	design.SetStatus(InProgress)
	fmt.Println(design.TaskID() + " is now " + design.Status().String())
}

```

TaskPrioritizationStrategy and HighestPriorityFirstStrategy:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<Task> candidates = new ArrayList<>();
        candidates.add(new Task("TASK-3", "Write Tests", TaskPriority.MEDIUM));
        candidates.add(new Task("TASK-2", "Implement API", TaskPriority.HIGH));
        candidates.add(new Task("TASK-1", "Design API", TaskPriority.HIGH));
        candidates.add(new Task("TASK-4", "Deploy", TaskPriority.LOW));

        TaskPrioritizationStrategy strategy = new HighestPriorityFirstStrategy();
        Task next = strategy.pickNext(candidates);
        System.out.println("Next task: " + next.getTaskId() + " " + next.getTitle() + " (" + next.getPriority() + ")");

        Task none = strategy.pickNext(new ArrayList<>());
        System.out.println("Next from empty list: " + (none == null ? "none" : none.getTaskId()));
    }
}

// Strategy interface: how the next task to work on is chosen.
interface TaskPrioritizationStrategy {
    // Returns the chosen task, or null if the candidate list is empty.
    Task pickNext(java.util.List<Task> unblockedTodoTasks);
}

// Picks the highest-priority candidate, breaking ties by lowest task id (earliest created).
class HighestPriorityFirstStrategy implements TaskPrioritizationStrategy {
    @Override
    public Task pickNext(java.util.List<Task> unblockedTodoTasks) {
        Task best = null;                                        // best candidate found so far
        for (Task t : unblockedTodoTasks) {                        // scan all eligible tasks
            if (best == null
                    || t.getPriority().ordinal() > best.getPriority().ordinal() // strictly higher priority wins
                    || (t.getPriority() == best.getPriority() && t.getTaskId().compareTo(best.getTaskId()) < 0)) { // tie: earlier id wins
                best = t; // remember it
            }
        }
        return best; // the chosen task, or null if the list was empty
    }
}

enum TaskStatus { TODO, IN_PROGRESS, DONE }
enum TaskPriority { LOW, MEDIUM, HIGH }

class Task {
    private final String taskId;
    private final String title;
    private final TaskPriority priority;
    private TaskStatus status;
    private final Set<String> dependencies = new HashSet<>();

    public Task(String taskId, String title, TaskPriority priority) {
        this.taskId = taskId;
        this.title = title;
        this.priority = priority;
        this.status = TaskStatus.TODO;
    }

    public String getTaskId() { return taskId; }
    public String getTitle() { return title; }
    public TaskPriority getPriority() { return priority; }
    public TaskStatus getStatus() { return status; }
    public void setStatus(TaskStatus status) { this.status = status; }
    public Set<String> getDependencies() { return dependencies; }
    public void addDependency(String dependsOnId) { dependencies.add(dependsOnId); }
}

```

**python**

```python
from enum import Enum


class TaskStatus(Enum):
    TODO = "TODO"
    IN_PROGRESS = "IN_PROGRESS"
    DONE = "DONE"


class TaskPriority(Enum):
    LOW = 1
    MEDIUM = 2
    HIGH = 3


class Task:
    def __init__(self, task_id, title, priority):
        self.task_id = task_id
        self.title = title
        self.priority = priority
        self.status = TaskStatus.TODO
        self.dependencies = set()

    def add_dependency(self, depends_on_id):
        self.dependencies.add(depends_on_id)


# Strategy interface: how the next task to work on is chosen.
class TaskPrioritizationStrategy:
    def pick_next(self, unblocked_todo_tasks):
        raise NotImplementedError  # returns the chosen task, or None if the candidate list is empty

# Picks the highest-priority candidate, breaking ties by lowest task id (earliest created).
class HighestPriorityFirstStrategy(TaskPrioritizationStrategy):
    def pick_next(self, unblocked_todo_tasks):
        best = None                                              # best candidate found so far
        for t in unblocked_todo_tasks:                              # scan all eligible tasks
            if (best is None
                    or t.priority.value > best.priority.value          # strictly higher priority wins
                    or (t.priority == best.priority and t.task_id < best.task_id)): # tie: earlier id wins
                best = t  # remember it
        return best  # the chosen task, or None if the list was empty


def main():
    candidates = [
        Task("TASK-3", "Write Tests", TaskPriority.MEDIUM),
        Task("TASK-2", "Implement API", TaskPriority.HIGH),
        Task("TASK-1", "Design API", TaskPriority.HIGH),
        Task("TASK-4", "Deploy", TaskPriority.LOW),
    ]

    strategy = HighestPriorityFirstStrategy()
    next_task = strategy.pick_next(candidates)
    print(f"Next task: {next_task.task_id} {next_task.title} ({next_task.priority.name})")

    none_task = strategy.pick_next([])
    print(f"Next from empty list: {'none' if none_task is None else none_task.task_id}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <stdexcept>
using namespace std;

enum class TaskStatus { TODO, IN_PROGRESS, DONE };
enum class TaskPriority { LOW, MEDIUM, HIGH };

string priorityName(TaskPriority p) {
    switch (p) {
        case TaskPriority::LOW: return "LOW";
        case TaskPriority::MEDIUM: return "MEDIUM";
        case TaskPriority::HIGH: return "HIGH";
    }
    return "UNKNOWN";
}

string statusName(TaskStatus s) {
    switch (s) {
        case TaskStatus::TODO: return "TODO";
        case TaskStatus::IN_PROGRESS: return "IN_PROGRESS";
        case TaskStatus::DONE: return "DONE";
    }
    return "UNKNOWN";
}

class Task {
public:
    string taskId;
    string title;
    TaskPriority priority;
    TaskStatus status;
    set<string> dependencies;

    Task() {}
    Task(string id, string t, TaskPriority p)
        : taskId(id), title(t), priority(p), status(TaskStatus::TODO) {}

    void addDependency(string dependsOnId) { dependencies.insert(dependsOnId); }
};

#include <vector>
using namespace std;

// Strategy interface: how the next task to work on is chosen.
class TaskPrioritizationStrategy {
public:
    // Returns a pointer to the chosen task, or nullptr if the candidate list is empty.
    virtual Task* pickNext(vector<Task*>& unblockedTodoTasks) = 0;
    virtual ~TaskPrioritizationStrategy() {}
};

// Picks the highest-priority candidate, breaking ties by lowest task id (earliest created).
class HighestPriorityFirstStrategy : public TaskPrioritizationStrategy {
public:
    Task* pickNext(vector<Task*>& unblockedTodoTasks) override {
        Task* best = nullptr;                                       // best candidate found so far
        for (Task* t : unblockedTodoTasks) {                          // scan all eligible tasks
            if (best == nullptr
                    || (int)t->priority > (int)best->priority             // strictly higher priority wins
                    || (t->priority == best->priority && t->taskId < best->taskId)) { // tie: earlier id wins
                best = t; // remember it
            }
        }
        return best; // the chosen task, or nullptr if the list was empty
    }
};

int main() {
    Task t3("TASK-3", "Write Tests", TaskPriority::MEDIUM);
    Task t2("TASK-2", "Implement API", TaskPriority::HIGH);
    Task t1("TASK-1", "Design API", TaskPriority::HIGH);
    Task t4("TASK-4", "Deploy", TaskPriority::LOW);
    vector<Task*> candidates = { &t3, &t2, &t1, &t4 };

    HighestPriorityFirstStrategy strategy;
    Task* next = strategy.pickNext(candidates);
    cout << "Next task: " << next->taskId << " " << next->title << " (" << priorityName(next->priority) << ")" << endl;

    vector<Task*> empty;
    Task* none = strategy.pickNext(empty);
    cout << "Next from empty list: " << (none == nullptr ? string("none") : none->taskId) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum TaskStatus
{
    TODO,
    IN_PROGRESS,
    DONE
}

enum TaskPriority
{
    LOW,
    MEDIUM,
    HIGH
}

class Task
{
    private readonly HashSet<string> dependencies = new HashSet<string>();

    public Task(string taskId, string title, TaskPriority priority)
    {
        TaskId = taskId;
        Title = title;
        Priority = priority;
        Status = TaskStatus.TODO;
    }

    public string TaskId { get; private set; }
    public string Title { get; private set; }
    public TaskPriority Priority { get; private set; }
    public TaskStatus Status { get; set; }
    public HashSet<string> Dependencies { get { return dependencies; } }

    public void AddDependency(string dependsOnId)
    {
        dependencies.Add(dependsOnId);
    }
}

interface ITaskPrioritizationStrategy
{
    Task PickNext(List<Task> unblockedTodoTasks);
}

class HighestPriorityFirstStrategy : ITaskPrioritizationStrategy
{
    public Task PickNext(List<Task> unblockedTodoTasks)
    {
        Task best = null;
        foreach (Task t in unblockedTodoTasks)
        {
            if (best == null
                    || (int)t.Priority > (int)best.Priority
                    || (t.Priority == best.Priority && string.CompareOrdinal(t.TaskId, best.TaskId) < 0))
            {
                best = t;
            }
        }
        return best;
    }
}

class Program
{
    static void Main(string[] args)
    {
        List<Task> candidates = new List<Task>();
        candidates.Add(new Task("TASK-3", "Write Tests", TaskPriority.MEDIUM));
        candidates.Add(new Task("TASK-2", "Implement API", TaskPriority.HIGH));
        candidates.Add(new Task("TASK-1", "Design API", TaskPriority.HIGH));
        candidates.Add(new Task("TASK-4", "Deploy", TaskPriority.LOW));

        ITaskPrioritizationStrategy strategy = new HighestPriorityFirstStrategy();
        Task next = strategy.PickNext(candidates);
        Console.WriteLine("Next task: " + next.TaskId + " " + next.Title + " (" + next.Priority + ")");

        Task none = strategy.PickNext(new List<Task>());
        Console.WriteLine("Next from empty list: " + (none == null ? "none" : none.TaskId));
    }
}

```

**go**

```go
package main

import "fmt"

type TaskStatus int

const (
	Todo TaskStatus = iota
	InProgress
	Done
)

func (s TaskStatus) String() string {
	switch s {
	case Todo:
		return "TODO"
	case InProgress:
		return "IN_PROGRESS"
	case Done:
		return "DONE"
	}
	return "UNKNOWN"
}

type TaskPriority int

const (
	Low TaskPriority = iota
	Medium
	High
)

func (p TaskPriority) String() string {
	switch p {
	case Low:
		return "LOW"
	case Medium:
		return "MEDIUM"
	case High:
		return "HIGH"
	}
	return "UNKNOWN"
}

type Task struct {
	taskID       string
	title        string
	priority     TaskPriority
	status       TaskStatus
	dependencies map[string]bool
}

func NewTask(taskID, title string, priority TaskPriority) *Task {
	return &Task{taskID: taskID, title: title, priority: priority, status: Todo, dependencies: map[string]bool{}}
}

func (t *Task) TaskID() string                   { return t.taskID }
func (t *Task) Title() string                    { return t.title }
func (t *Task) Priority() TaskPriority           { return t.priority }
func (t *Task) Status() TaskStatus               { return t.status }
func (t *Task) SetStatus(status TaskStatus)      { t.status = status }
func (t *Task) Dependencies() map[string]bool    { return t.dependencies }
func (t *Task) AddDependency(dependsOnID string) { t.dependencies[dependsOnID] = true }

type TaskPrioritizationStrategy interface {
	PickNext(unblockedTodoTasks []*Task) *Task
}

type HighestPriorityFirstStrategy struct{}

func (HighestPriorityFirstStrategy) PickNext(unblockedTodoTasks []*Task) *Task {
	var best *Task
	for _, t := range unblockedTodoTasks {
		if best == nil ||
			t.Priority() > best.Priority() ||
			(t.Priority() == best.Priority() && t.TaskID() < best.TaskID()) {
			best = t
		}
	}
	return best
}

func main() {
	candidates := []*Task{
		NewTask("TASK-3", "Write Tests", Medium),
		NewTask("TASK-2", "Implement API", High),
		NewTask("TASK-1", "Design API", High),
		NewTask("TASK-4", "Deploy", Low),
	}

	var strategy TaskPrioritizationStrategy = HighestPriorityFirstStrategy{}
	next := strategy.PickNext(candidates)
	fmt.Println("Next task: " + next.TaskID() + " " + next.Title() + " (" + next.Priority().String() + ")")

	none := strategy.PickNext([]*Task{})
	if none == nil {
		fmt.Println("Next from empty list: none")
	} else {
		fmt.Println("Next from empty list: " + none.TaskID())
	}
}

```

TaskObserver, ConsoleTaskObserver and TaskManagementService:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        TaskManagementService service = new TaskManagementService(new HighestPriorityFirstStrategy());
        service.addObserver(new ConsoleTaskObserver());
        TaskFactory factory = new TaskFactory();

        Task design = service.createTask("Design API", TaskPriority.HIGH, factory);
        Task implement = service.createTask("Implement API", TaskPriority.MEDIUM, factory);
        service.addDependency(implement.getTaskId(), design.getTaskId());

        try {
            service.addDependency(design.getTaskId(), implement.getTaskId());
        } catch (DependencyCycleException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        System.out.println("Next available task: " + service.getNextAvailableTask().getTaskId());

        try {
            service.startTask(implement.getTaskId());
        } catch (TaskBlockedException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        service.startTask(design.getTaskId());
        service.completeTask(design.getTaskId());
        service.startTask(implement.getTaskId());
        service.completeTask(implement.getTaskId());

        Task none = service.getNextAvailableTask();
        System.out.println("Next available task: " + (none == null ? "none" : none.getTaskId()));

        try {
            service.completeTask(design.getTaskId());
        } catch (InvalidTaskException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

enum TaskStatus { TODO, IN_PROGRESS, DONE }
enum TaskPriority { LOW, MEDIUM, HIGH }

class Task {
    private final String taskId;
    private final String title;
    private final TaskPriority priority;
    private TaskStatus status;
    private final Set<String> dependencies = new HashSet<>();

    public Task(String taskId, String title, TaskPriority priority) {
        this.taskId = taskId;
        this.title = title;
        this.priority = priority;
        this.status = TaskStatus.TODO;
    }

    public String getTaskId() { return taskId; }
    public String getTitle() { return title; }
    public TaskPriority getPriority() { return priority; }
    public TaskStatus getStatus() { return status; }
    public void setStatus(TaskStatus status) { this.status = status; }
    public Set<String> getDependencies() { return dependencies; }
    public void addDependency(String dependsOnId) { dependencies.add(dependsOnId); }
}

class TaskFactory {
    private int counter = 0;

    public Task createTask(String title, TaskPriority priority) {
        counter++;
        return new Task("TASK-" + counter, title, priority);
    }
}

interface TaskPrioritizationStrategy {
    Task pickNext(List<Task> unblockedTodoTasks);
}

class HighestPriorityFirstStrategy implements TaskPrioritizationStrategy {
    @Override
    public Task pickNext(List<Task> unblockedTodoTasks) {
        Task best = null;
        for (Task t : unblockedTodoTasks) {
            if (best == null
                    || t.getPriority().ordinal() > best.getPriority().ordinal()
                    || (t.getPriority() == best.getPriority() && t.getTaskId().compareTo(best.getTaskId()) < 0)) {
                best = t;
            }
        }
        return best;
    }
}

// Observer interface: reacts to task lifecycle events.
interface TaskObserver {
    void onTaskCreated(Task task);                                   // new task created
    void onDependencyRejected(String taskId, String dependsOnId);      // would-be cycle rejected
    void onTaskStarted(Task task);                                     // task moved to IN_PROGRESS
    void onTaskBlocked(String taskId, String reason);                  // start attempt rejected
    void onTaskCompleted(Task task);                                    // task moved to DONE
}

// Simple observer that prints events to the console.
class ConsoleTaskObserver implements TaskObserver {
    @Override
    public void onTaskCreated(Task task) {
        System.out.println("Task " + task.getTaskId() + " created: " + task.getTitle() + " (" + task.getPriority() + ")");
    }

    @Override
    public void onDependencyRejected(String taskId, String dependsOnId) {
        System.out.println("Dependency rejected: " + taskId + " depends on " + dependsOnId + " would create a cycle");
    }

    @Override
    public void onTaskStarted(Task task) {
        System.out.println("Task " + task.getTaskId() + " started");
    }

    @Override
    public void onTaskBlocked(String taskId, String reason) {
        System.out.println("Task " + taskId + " blocked: " + reason);
    }

    @Override
    public void onTaskCompleted(Task task) {
        System.out.println("Task " + task.getTaskId() + " completed");
    }
}

// Custom exceptions for the realistic failure modes.
class DependencyCycleException extends RuntimeException {
    public DependencyCycleException(String msg) { super(msg); }
}
class TaskBlockedException extends RuntimeException {
    public TaskBlockedException(String msg) { super(msg); }
}
class InvalidTaskException extends RuntimeException {
    public InvalidTaskException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class TaskManagementService {
    private final java.util.Map<String, Task> tasks = new java.util.HashMap<>(); // taskId -> Task
    private final TaskPrioritizationStrategy prioritizationStrategy; // pluggable selection policy
    private final java.util.List<TaskObserver> observers = new java.util.ArrayList<>(); // listeners

    public TaskManagementService(TaskPrioritizationStrategy prioritizationStrategy) {
        this.prioritizationStrategy = prioritizationStrategy; // store chosen policy
    }

    public void addObserver(TaskObserver observer) { observers.add(observer); } // register a listener

    public Task createTask(String title, TaskPriority priority, TaskFactory factory) {
        Task task = factory.createTask(title, priority); // build the task
        tasks.put(task.getTaskId(), task);                 // store it
        for (TaskObserver obs : observers) obs.onTaskCreated(task); // notify
        return task; // hand back to caller
    }

    // True if 'to' is reachable from 'from' by following dependency edges.
    private boolean reachable(String from, String to) {
        java.util.Set<String> visited = new java.util.HashSet<>();  // nodes already explored
        java.util.Deque<String> stack = new java.util.ArrayDeque<>(); // DFS stack
        stack.push(from);                                              // start from 'from'
        while (!stack.isEmpty()) {                                      // explore until exhausted
            String current = stack.pop();                                 // next node to check
            if (current.equals(to)) return true;                           // found the target
            if (!visited.add(current)) continue;                           // skip already-visited nodes
            Task currentTask = tasks.get(current);                          // look up its dependencies
            if (currentTask != null) {
                for (String dep : currentTask.getDependencies()) stack.push(dep); // explore each dependency
            }
        }
        return false; // 'to' is not reachable from 'from'
    }

    // Adds a dependency edge if it would not create a cycle.
    public synchronized void addDependency(String taskId, String dependsOnId) {
        if (reachable(dependsOnId, taskId)) {                          // dependsOnId already leads back to taskId
            for (TaskObserver obs : observers) obs.onDependencyRejected(taskId, dependsOnId); // notify
            throw new DependencyCycleException("Adding " + taskId + " depends on " + dependsOnId + " would create a cycle");
        }
        tasks.get(taskId).addDependency(dependsOnId); // safe to add: no cycle
    }

    // Starts a task if every dependency is already DONE.
    public synchronized void startTask(String taskId) {
        Task task = tasks.get(taskId);                                  // look up task
        if (task == null) throw new InvalidTaskException("Unknown task: " + taskId);
        for (String depId : task.getDependencies()) {                     // check every dependency
            if (tasks.get(depId).getStatus() != TaskStatus.DONE) {           // one is not finished
                for (TaskObserver obs : observers) obs.onTaskBlocked(taskId, "Blocked by incomplete dependencies"); // notify
                throw new TaskBlockedException("Task " + taskId + " is blocked by incomplete dependencies");
            }
        }
        task.setStatus(TaskStatus.IN_PROGRESS);                            // all dependencies satisfied
        for (TaskObserver obs : observers) obs.onTaskStarted(task);       // notify
    }

    // Completes a task that is currently IN_PROGRESS.
    public synchronized void completeTask(String taskId) {
        Task task = tasks.get(taskId);                                  // look up task
        if (task == null || task.getStatus() != TaskStatus.IN_PROGRESS) {
            throw new InvalidTaskException("Task " + taskId + " is not in progress");
        }
        task.setStatus(TaskStatus.DONE);                                  // mark done
        for (TaskObserver obs : observers) obs.onTaskCompleted(task);    // notify
    }

    // Returns the highest-priority task among those with all dependencies DONE.
    public Task getNextAvailableTask() {
        java.util.List<Task> candidates = new java.util.ArrayList<>();  // eligible tasks
        for (Task task : tasks.values()) {                                // scan all tasks
            if (task.getStatus() != TaskStatus.TODO) continue;              // must still be TODO
            boolean unblocked = true;                                       // assume unblocked until proven otherwise
            for (String depId : task.getDependencies()) {                    // check every dependency
                if (tasks.get(depId).getStatus() != TaskStatus.DONE) { unblocked = false; break; } // one incomplete blocks it
            }
            if (unblocked) candidates.add(task);                              // this task is eligible
        }
        return prioritizationStrategy.pickNext(candidates); // delegate the final choice to the strategy
    }
}
```

**python**

```python
from enum import Enum


class TaskStatus(Enum):
    TODO = "TODO"
    IN_PROGRESS = "IN_PROGRESS"
    DONE = "DONE"


class TaskPriority(Enum):
    LOW = 1
    MEDIUM = 2
    HIGH = 3


class Task:
    def __init__(self, task_id, title, priority):
        self.task_id = task_id
        self.title = title
        self.priority = priority
        self.status = TaskStatus.TODO
        self.dependencies = set()

    def add_dependency(self, depends_on_id):
        self.dependencies.add(depends_on_id)


class TaskFactory:
    def __init__(self):
        self.counter = 0

    def create_task(self, title, priority):
        self.counter += 1
        return Task(f"TASK-{self.counter}", title, priority)


class TaskPrioritizationStrategy:
    def pick_next(self, unblocked_todo_tasks):
        raise NotImplementedError


class HighestPriorityFirstStrategy(TaskPrioritizationStrategy):
    def pick_next(self, unblocked_todo_tasks):
        best = None
        for t in unblocked_todo_tasks:
            if (best is None
                    or t.priority.value > best.priority.value
                    or (t.priority == best.priority and t.task_id < best.task_id)):
                best = t
        return best


# Observer interface: reacts to task lifecycle events.
class TaskObserver:
    def on_task_created(self, task): raise NotImplementedError
    def on_dependency_rejected(self, task_id, depends_on_id): raise NotImplementedError
    def on_task_started(self, task): raise NotImplementedError
    def on_task_blocked(self, task_id, reason): raise NotImplementedError
    def on_task_completed(self, task): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleTaskObserver(TaskObserver):
    def on_task_created(self, task):
        print(f"Task {task.task_id} created: {task.title} ({task.priority.name})")

    def on_dependency_rejected(self, task_id, depends_on_id):
        print(f"Dependency rejected: {task_id} depends on {depends_on_id} would create a cycle")

    def on_task_started(self, task):
        print(f"Task {task.task_id} started")

    def on_task_blocked(self, task_id, reason):
        print(f"Task {task_id} blocked: {reason}")

    def on_task_completed(self, task):
        print(f"Task {task.task_id} completed")

# Custom exceptions for the realistic failure modes.
class DependencyCycleException(Exception): pass
class TaskBlockedException(Exception): pass
class InvalidTaskException(Exception): pass

# The core orchestrator tying every piece together.
class TaskManagementService:
    def __init__(self, prioritization_strategy):
        self.tasks = {}  # taskId -> Task
        self.prioritization_strategy = prioritization_strategy  # pluggable selection policy
        self.observers = []  # listeners

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def create_task(self, title, priority, factory):
        task = factory.create_task(title, priority)  # build the task
        self.tasks[task.task_id] = task                # store it
        for obs in self.observers:
            obs.on_task_created(task)  # notify
        return task  # hand back to caller

    def _reachable(self, from_id, to_id):
        visited = set()          # nodes already explored
        stack = [from_id]          # DFS stack, start from 'from_id'
        while stack:                # explore until exhausted
            current = stack.pop()      # next node to check
            if current == to_id:
                return True              # found the target
            if current in visited:
                continue                  # skip already-visited nodes
            visited.add(current)
            current_task = self.tasks.get(current)  # look up its dependencies
            if current_task is not None:
                for dep in current_task.dependencies:
                    stack.append(dep)  # explore each dependency
        return False  # 'to_id' is not reachable from 'from_id'

    def add_dependency(self, task_id, depends_on_id):
        if self._reachable(depends_on_id, task_id):  # depends_on_id already leads back to task_id
            for obs in self.observers:
                obs.on_dependency_rejected(task_id, depends_on_id)  # notify
            raise DependencyCycleException(f"Adding {task_id} depends on {depends_on_id} would create a cycle")
        self.tasks[task_id].add_dependency(depends_on_id)  # safe to add: no cycle

    def start_task(self, task_id):
        task = self.tasks.get(task_id)  # look up task
        if task is None:
            raise InvalidTaskException(f"Unknown task: {task_id}")
        for dep_id in task.dependencies:  # check every dependency
            if self.tasks[dep_id].status != TaskStatus.DONE:  # one is not finished
                for obs in self.observers:
                    obs.on_task_blocked(task_id, "Blocked by incomplete dependencies")  # notify
                raise TaskBlockedException(f"Task {task_id} is blocked by incomplete dependencies")
        task.status = TaskStatus.IN_PROGRESS  # all dependencies satisfied
        for obs in self.observers:
            obs.on_task_started(task)  # notify

    def complete_task(self, task_id):
        task = self.tasks.get(task_id)  # look up task
        if task is None or task.status != TaskStatus.IN_PROGRESS:
            raise InvalidTaskException(f"Task {task_id} is not in progress")
        task.status = TaskStatus.DONE  # mark done
        for obs in self.observers:
            obs.on_task_completed(task)  # notify

    def get_next_available_task(self):
        candidates = []  # eligible tasks
        for task in self.tasks.values():  # scan all tasks
            if task.status != TaskStatus.TODO:
                continue  # must still be TODO
            unblocked = True  # assume unblocked until proven otherwise
            for dep_id in task.dependencies:  # check every dependency
                if self.tasks[dep_id].status != TaskStatus.DONE:
                    unblocked = False
                    break  # one incomplete blocks it
            if unblocked:
                candidates.append(task)  # this task is eligible
        return self.prioritization_strategy.pick_next(candidates)  # delegate the final choice to the strategy


def main():
    service = TaskManagementService(HighestPriorityFirstStrategy())
    service.add_observer(ConsoleTaskObserver())
    factory = TaskFactory()

    design = service.create_task("Design API", TaskPriority.HIGH, factory)
    implement = service.create_task("Implement API", TaskPriority.MEDIUM, factory)
    service.add_dependency(implement.task_id, design.task_id)

    try:
        service.add_dependency(design.task_id, implement.task_id)
    except DependencyCycleException as e:
        print(f"Caught: {e}")

    print(f"Next available task: {service.get_next_available_task().task_id}")

    try:
        service.start_task(implement.task_id)
    except TaskBlockedException as e:
        print(f"Caught: {e}")

    service.start_task(design.task_id)
    service.complete_task(design.task_id)
    service.start_task(implement.task_id)
    service.complete_task(implement.task_id)

    none_task = service.get_next_available_task()
    print(f"Next available task: {'none' if none_task is None else none_task.task_id}")

    try:
        service.complete_task(design.task_id)
    except InvalidTaskException as e:
        print(f"Caught: {e}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <stdexcept>
using namespace std;

enum class TaskStatus { TODO, IN_PROGRESS, DONE };
enum class TaskPriority { LOW, MEDIUM, HIGH };

string priorityName(TaskPriority p) {
    switch (p) {
        case TaskPriority::LOW: return "LOW";
        case TaskPriority::MEDIUM: return "MEDIUM";
        case TaskPriority::HIGH: return "HIGH";
    }
    return "UNKNOWN";
}

string statusName(TaskStatus s) {
    switch (s) {
        case TaskStatus::TODO: return "TODO";
        case TaskStatus::IN_PROGRESS: return "IN_PROGRESS";
        case TaskStatus::DONE: return "DONE";
    }
    return "UNKNOWN";
}

class Task {
public:
    string taskId;
    string title;
    TaskPriority priority;
    TaskStatus status;
    set<string> dependencies;

    Task() {}
    Task(string id, string t, TaskPriority p)
        : taskId(id), title(t), priority(p), status(TaskStatus::TODO) {}

    void addDependency(string dependsOnId) { dependencies.insert(dependsOnId); }
};

class TaskFactory {
    int counter = 0;

public:
    Task createTask(string title, TaskPriority priority) {
        counter++;
        return Task("TASK-" + to_string(counter), title, priority);
    }
};

class TaskPrioritizationStrategy {
public:
    virtual Task* pickNext(vector<Task*>& unblockedTodoTasks) = 0;
    virtual ~TaskPrioritizationStrategy() {}
};

class HighestPriorityFirstStrategy : public TaskPrioritizationStrategy {
public:
    Task* pickNext(vector<Task*>& unblockedTodoTasks) override {
        Task* best = nullptr;
        for (Task* t : unblockedTodoTasks) {
            if (best == nullptr
                    || (int)t->priority > (int)best->priority
                    || (t->priority == best->priority && t->taskId < best->taskId)) {
                best = t;
            }
        }
        return best;
    }
};

#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <stdexcept>
#include <iostream>
using namespace std;

// Observer interface: reacts to task lifecycle events.
class TaskObserver {
public:
    virtual void onTaskCreated(const Task& task) = 0;
    virtual void onDependencyRejected(const string& taskId, const string& dependsOnId) = 0;
    virtual void onTaskStarted(const Task& task) = 0;
    virtual void onTaskBlocked(const string& taskId, const string& reason) = 0;
    virtual void onTaskCompleted(const Task& task) = 0;
    virtual ~TaskObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleTaskObserver : public TaskObserver {
public:
    void onTaskCreated(const Task& task) override {
        cout << "Task " << task.taskId << " created: " << task.title << " (" << priorityName(task.priority) << ")" << endl;
    }
    void onDependencyRejected(const string& taskId, const string& dependsOnId) override {
        cout << "Dependency rejected: " << taskId << " depends on " << dependsOnId << " would create a cycle" << endl;
    }
    void onTaskStarted(const Task& task) override {
        cout << "Task " << task.taskId << " started" << endl;
    }
    void onTaskBlocked(const string& taskId, const string& reason) override {
        cout << "Task " << taskId << " blocked: " << reason << endl;
    }
    void onTaskCompleted(const Task& task) override {
        cout << "Task " << task.taskId << " completed" << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class DependencyCycleException : public runtime_error {
public: DependencyCycleException(const string& msg) : runtime_error(msg) {}
};
class TaskBlockedException : public runtime_error {
public: TaskBlockedException(const string& msg) : runtime_error(msg) {}
};
class InvalidTaskException : public runtime_error {
public: InvalidTaskException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class TaskManagementService {
    map<string, Task> tasks;                                    // taskId -> Task
    shared_ptr<TaskPrioritizationStrategy> prioritizationStrategy; // pluggable selection policy
    vector<shared_ptr<TaskObserver>> observers;                   // listeners

    // True if 'to' is reachable from 'from' by following dependency edges.
    bool reachable(string from, string to) {
        set<string> visited;               // nodes already explored
        vector<string> stack;                // DFS stack
        stack.push_back(from);                 // start from 'from'
        while (!stack.empty()) {                 // explore until exhausted
            string current = stack.back();          // next node to check
            stack.pop_back();
            if (current == to) return true;           // found the target
            if (visited.count(current)) continue;      // skip already-visited nodes
            visited.insert(current);
            auto it = tasks.find(current);               // look up its dependencies
            if (it != tasks.end()) {
                for (auto& dep : it->second.dependencies) stack.push_back(dep); // explore each dependency
            }
        }
        return false; // 'to' is not reachable from 'from'
    }

public:
    TaskManagementService(shared_ptr<TaskPrioritizationStrategy> strategy) : prioritizationStrategy(strategy) {}

    void addObserver(shared_ptr<TaskObserver> observer) { observers.push_back(observer); } // register a listener

    Task createTask(string title, TaskPriority priority, TaskFactory& factory) {
        Task task = factory.createTask(title, priority); // build the task
        tasks.insert({task.taskId, task});                 // store it
        for (auto& obs : observers) obs->onTaskCreated(tasks.at(task.taskId)); // notify
        return tasks.at(task.taskId); // hand back to caller
    }

    void addDependency(string taskId, string dependsOnId) {
        if (reachable(dependsOnId, taskId)) {              // dependsOnId already leads back to taskId
            for (auto& obs : observers) obs->onDependencyRejected(taskId, dependsOnId); // notify
            throw DependencyCycleException("Adding " + taskId + " depends on " + dependsOnId + " would create a cycle");
        }
        tasks.at(taskId).addDependency(dependsOnId); // safe to add: no cycle
    }

    void startTask(string taskId) {
        auto it = tasks.find(taskId);                        // look up task
        if (it == tasks.end()) throw InvalidTaskException("Unknown task: " + taskId);
        Task& task = it->second;
        for (auto& depId : task.dependencies) {                 // check every dependency
            if (tasks.at(depId).status != TaskStatus::DONE) {      // one is not finished
                for (auto& obs : observers) obs->onTaskBlocked(taskId, "Blocked by incomplete dependencies"); // notify
                throw TaskBlockedException("Task " + taskId + " is blocked by incomplete dependencies");
            }
        }
        task.status = TaskStatus::IN_PROGRESS;                   // all dependencies satisfied
        for (auto& obs : observers) obs->onTaskStarted(task);   // notify
    }

    void completeTask(string taskId) {
        auto it = tasks.find(taskId);                          // look up task
        if (it == tasks.end() || it->second.status != TaskStatus::IN_PROGRESS) {
            throw InvalidTaskException("Task " + taskId + " is not in progress");
        }
        it->second.status = TaskStatus::DONE;                    // mark done
        for (auto& obs : observers) obs->onTaskCompleted(it->second); // notify
    }

    Task* getNextAvailableTask() {
        vector<Task*> candidates;                               // eligible tasks
        for (auto& entry : tasks) {                                // scan all tasks
            Task& task = entry.second;
            if (task.status != TaskStatus::TODO) continue;           // must still be TODO
            bool unblocked = true;                                    // assume unblocked until proven otherwise
            for (auto& depId : task.dependencies) {                     // check every dependency
                if (tasks.at(depId).status != TaskStatus::DONE) { unblocked = false; break; } // one incomplete blocks it
            }
            if (unblocked) candidates.push_back(&task);               // this task is eligible
        }
        return prioritizationStrategy->pickNext(candidates); // delegate the final choice to the strategy
    }
};

int main() {
    TaskManagementService service(make_shared<HighestPriorityFirstStrategy>());
    service.addObserver(make_shared<ConsoleTaskObserver>());
    TaskFactory factory;

    Task design = service.createTask("Design API", TaskPriority::HIGH, factory);
    Task implement = service.createTask("Implement API", TaskPriority::MEDIUM, factory);
    service.addDependency(implement.taskId, design.taskId);

    try {
        service.addDependency(design.taskId, implement.taskId);
    } catch (DependencyCycleException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    cout << "Next available task: " << service.getNextAvailableTask()->taskId << endl;

    try {
        service.startTask(implement.taskId);
    } catch (TaskBlockedException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    service.startTask(design.taskId);
    service.completeTask(design.taskId);
    service.startTask(implement.taskId);
    service.completeTask(implement.taskId);

    Task* none = service.getNextAvailableTask();
    cout << "Next available task: " << (none == nullptr ? string("none") : none->taskId) << endl;

    try {
        service.completeTask(design.taskId);
    } catch (InvalidTaskException& e) {
        cout << "Caught: " << e.what() << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum TaskStatus
{
    TODO,
    IN_PROGRESS,
    DONE
}

enum TaskPriority
{
    LOW,
    MEDIUM,
    HIGH
}

class Task
{
    private readonly HashSet<string> dependencies = new HashSet<string>();

    public Task(string taskId, string title, TaskPriority priority)
    {
        TaskId = taskId;
        Title = title;
        Priority = priority;
        Status = TaskStatus.TODO;
    }

    public string TaskId { get; private set; }
    public string Title { get; private set; }
    public TaskPriority Priority { get; private set; }
    public TaskStatus Status { get; set; }
    public HashSet<string> Dependencies { get { return dependencies; } }

    public void AddDependency(string dependsOnId)
    {
        dependencies.Add(dependsOnId);
    }
}

class TaskFactory
{
    private int counter = 0;

    public Task CreateTask(string title, TaskPriority priority)
    {
        counter++;
        return new Task("TASK-" + counter, title, priority);
    }
}

interface ITaskPrioritizationStrategy
{
    Task PickNext(List<Task> unblockedTodoTasks);
}

class HighestPriorityFirstStrategy : ITaskPrioritizationStrategy
{
    public Task PickNext(List<Task> unblockedTodoTasks)
    {
        Task best = null;
        foreach (Task t in unblockedTodoTasks)
        {
            if (best == null
                    || (int)t.Priority > (int)best.Priority
                    || (t.Priority == best.Priority && string.CompareOrdinal(t.TaskId, best.TaskId) < 0))
            {
                best = t;
            }
        }
        return best;
    }
}

interface ITaskObserver
{
    void OnTaskCreated(Task task);
    void OnDependencyRejected(string taskId, string dependsOnId);
    void OnTaskStarted(Task task);
    void OnTaskBlocked(string taskId, string reason);
    void OnTaskCompleted(Task task);
}

class ConsoleTaskObserver : ITaskObserver
{
    public void OnTaskCreated(Task task)
    {
        Console.WriteLine("Task " + task.TaskId + " created: " + task.Title + " (" + task.Priority + ")");
    }

    public void OnDependencyRejected(string taskId, string dependsOnId)
    {
        Console.WriteLine("Dependency rejected: " + taskId + " depends on " + dependsOnId + " would create a cycle");
    }

    public void OnTaskStarted(Task task)
    {
        Console.WriteLine("Task " + task.TaskId + " started");
    }

    public void OnTaskBlocked(string taskId, string reason)
    {
        Console.WriteLine("Task " + taskId + " blocked: " + reason);
    }

    public void OnTaskCompleted(Task task)
    {
        Console.WriteLine("Task " + task.TaskId + " completed");
    }
}

class DependencyCycleException : Exception
{
    public DependencyCycleException(string msg) : base(msg) { }
}

class TaskBlockedException : Exception
{
    public TaskBlockedException(string msg) : base(msg) { }
}

class InvalidTaskException : Exception
{
    public InvalidTaskException(string msg) : base(msg) { }
}

class TaskManagementService
{
    private readonly Dictionary<string, Task> tasks = new Dictionary<string, Task>();
    private readonly ITaskPrioritizationStrategy prioritizationStrategy;
    private readonly List<ITaskObserver> observers = new List<ITaskObserver>();
    private readonly object sync = new object();
    private const string NotInProgress = "not in progress";

    public TaskManagementService(ITaskPrioritizationStrategy prioritizationStrategy)
    {
        this.prioritizationStrategy = prioritizationStrategy;
    }

    public void AddObserver(ITaskObserver observer)
    {
        observers.Add(observer);
    }

    public Task CreateTask(string title, TaskPriority priority, TaskFactory factory)
    {
        Task task = factory.CreateTask(title, priority);
        tasks[task.TaskId] = task;
        foreach (ITaskObserver obs in observers) obs.OnTaskCreated(task);
        return task;
    }

    private bool Reachable(string from, string to)
    {
        HashSet<string> visited = new HashSet<string>();
        Stack<string> stack = new Stack<string>();
        stack.Push(from);
        while (stack.Count > 0)
        {
            string current = stack.Pop();
            if (current == to) return true;
            if (!visited.Add(current)) continue;
            Task currentTask;
            if (tasks.TryGetValue(current, out currentTask))
            {
                foreach (string dep in currentTask.Dependencies) stack.Push(dep);
            }
        }
        return false;
    }

    public void AddDependency(string taskId, string dependsOnId)
    {
        lock (sync)
        {
            if (Reachable(dependsOnId, taskId))
            {
                foreach (ITaskObserver obs in observers) obs.OnDependencyRejected(taskId, dependsOnId);
                throw new DependencyCycleException("Adding " + taskId + " depends on " + dependsOnId + " would create a cycle");
            }
            tasks[taskId].AddDependency(dependsOnId);
        }
    }

    public void StartTask(string taskId)
    {
        lock (sync)
        {
            Task task;
            if (!tasks.TryGetValue(taskId, out task)) throw new InvalidTaskException("Unknown task: " + taskId);
            foreach (string depId in task.Dependencies)
            {
                if (tasks[depId].Status != TaskStatus.DONE)
                {
                    foreach (ITaskObserver obs in observers) obs.OnTaskBlocked(taskId, "Blocked by incomplete dependencies");
                    throw new TaskBlockedException("Task " + taskId + " is blocked by incomplete dependencies");
                }
            }
            task.Status = TaskStatus.IN_PROGRESS;
            foreach (ITaskObserver obs in observers) obs.OnTaskStarted(task);
        }
    }

    public void CompleteTask(string taskId)
    {
        lock (sync)
        {
            Task task;
            if (!tasks.TryGetValue(taskId, out task) || task.Status != TaskStatus.IN_PROGRESS)
            {
                throw new InvalidTaskException("Task " + taskId + " is " + NotInProgress);
            }
            task.Status = TaskStatus.DONE;
            foreach (ITaskObserver obs in observers) obs.OnTaskCompleted(task);
        }
    }

    public Task GetNextAvailableTask()
    {
        List<Task> candidates = new List<Task>();
        foreach (Task task in tasks.Values)
        {
            if (task.Status != TaskStatus.TODO) continue;
            bool unblocked = true;
            foreach (string depId in task.Dependencies)
            {
                if (tasks[depId].Status != TaskStatus.DONE) { unblocked = false; break; }
            }
            if (unblocked) candidates.Add(task);
        }
        return prioritizationStrategy.PickNext(candidates);
    }
}

class Program
{
    static void Main(string[] args)
    {
        TaskManagementService service = new TaskManagementService(new HighestPriorityFirstStrategy());
        service.AddObserver(new ConsoleTaskObserver());
        TaskFactory factory = new TaskFactory();

        Task design = service.CreateTask("Design API", TaskPriority.HIGH, factory);
        Task implement = service.CreateTask("Implement API", TaskPriority.MEDIUM, factory);
        service.AddDependency(implement.TaskId, design.TaskId);

        try
        {
            service.AddDependency(design.TaskId, implement.TaskId);
        }
        catch (DependencyCycleException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        Console.WriteLine("Next available task: " + service.GetNextAvailableTask().TaskId);

        try
        {
            service.StartTask(implement.TaskId);
        }
        catch (TaskBlockedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        service.StartTask(design.TaskId);
        service.CompleteTask(design.TaskId);
        service.StartTask(implement.TaskId);
        service.CompleteTask(implement.TaskId);

        Task none = service.GetNextAvailableTask();
        Console.WriteLine("Next available task: " + (none == null ? "none" : none.TaskId));

        try
        {
            service.CompleteTask(design.TaskId);
        }
        catch (InvalidTaskException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type TaskStatus int

const (
	Todo TaskStatus = iota
	InProgress
	Done
)

func (s TaskStatus) String() string {
	switch s {
	case Todo:
		return "TODO"
	case InProgress:
		return "IN_PROGRESS"
	case Done:
		return "DONE"
	}
	return "UNKNOWN"
}

type TaskPriority int

const (
	Low TaskPriority = iota
	Medium
	High
)

func (p TaskPriority) String() string {
	switch p {
	case Low:
		return "LOW"
	case Medium:
		return "MEDIUM"
	case High:
		return "HIGH"
	}
	return "UNKNOWN"
}

type Task struct {
	taskID       string
	title        string
	priority     TaskPriority
	status       TaskStatus
	dependencies map[string]bool
}

func NewTask(taskID, title string, priority TaskPriority) *Task {
	return &Task{taskID: taskID, title: title, priority: priority, status: Todo, dependencies: map[string]bool{}}
}

func (t *Task) TaskID() string                   { return t.taskID }
func (t *Task) Title() string                    { return t.title }
func (t *Task) Priority() TaskPriority           { return t.priority }
func (t *Task) Status() TaskStatus               { return t.status }
func (t *Task) SetStatus(status TaskStatus)      { t.status = status }
func (t *Task) Dependencies() map[string]bool    { return t.dependencies }
func (t *Task) AddDependency(dependsOnID string) { t.dependencies[dependsOnID] = true }

type TaskFactory struct {
	counter int
}

func (f *TaskFactory) CreateTask(title string, priority TaskPriority) *Task {
	f.counter++
	return NewTask(fmt.Sprintf("TASK-%d", f.counter), title, priority)
}

type TaskPrioritizationStrategy interface {
	PickNext(unblockedTodoTasks []*Task) *Task
}

type HighestPriorityFirstStrategy struct{}

func (HighestPriorityFirstStrategy) PickNext(unblockedTodoTasks []*Task) *Task {
	var best *Task
	for _, t := range unblockedTodoTasks {
		if best == nil ||
			t.Priority() > best.Priority() ||
			(t.Priority() == best.Priority() && t.TaskID() < best.TaskID()) {
			best = t
		}
	}
	return best
}

type TaskObserver interface {
	OnTaskCreated(task *Task)
	OnDependencyRejected(taskID, dependsOnID string)
	OnTaskStarted(task *Task)
	OnTaskBlocked(taskID, reason string)
	OnTaskCompleted(task *Task)
}

type ConsoleTaskObserver struct{}

func (ConsoleTaskObserver) OnTaskCreated(task *Task) {
	fmt.Println("Task " + task.TaskID() + " created: " + task.Title() + " (" + task.Priority().String() + ")")
}

func (ConsoleTaskObserver) OnDependencyRejected(taskID, dependsOnID string) {
	fmt.Println("Dependency rejected: " + taskID + " depends on " + dependsOnID + " would create a cycle")
}

func (ConsoleTaskObserver) OnTaskStarted(task *Task) {
	fmt.Println("Task " + task.TaskID() + " started")
}

func (ConsoleTaskObserver) OnTaskBlocked(taskID, reason string) {
	fmt.Println("Task " + taskID + " blocked: " + reason)
}

func (ConsoleTaskObserver) OnTaskCompleted(task *Task) {
	fmt.Println("Task " + task.TaskID() + " completed")
}

type DependencyCycleError struct{ msg string }

func (e *DependencyCycleError) Error() string { return e.msg }

type TaskBlockedError struct{ msg string }

func (e *TaskBlockedError) Error() string { return e.msg }

type InvalidTaskError struct{ msg string }

func (e *InvalidTaskError) Error() string { return e.msg }

type TaskManagementService struct {
	mu                     sync.Mutex
	tasks                  map[string]*Task
	prioritizationStrategy TaskPrioritizationStrategy
	observers              []TaskObserver
}

func NewTaskManagementService(prioritizationStrategy TaskPrioritizationStrategy) *TaskManagementService {
	return &TaskManagementService{tasks: map[string]*Task{}, prioritizationStrategy: prioritizationStrategy}
}

func (s *TaskManagementService) AddObserver(observer TaskObserver) {
	s.observers = append(s.observers, observer)
}

func (s *TaskManagementService) CreateTask(title string, priority TaskPriority, factory *TaskFactory) *Task {
	task := factory.CreateTask(title, priority)
	s.tasks[task.TaskID()] = task
	for _, obs := range s.observers {
		obs.OnTaskCreated(task)
	}
	return task
}

func (s *TaskManagementService) reachable(from, to string) bool {
	visited := map[string]bool{}
	stack := []string{from}
	for len(stack) > 0 {
		current := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		if current == to {
			return true
		}
		if visited[current] {
			continue
		}
		visited[current] = true
		if currentTask, ok := s.tasks[current]; ok {
			for dep := range currentTask.Dependencies() {
				stack = append(stack, dep)
			}
		}
	}
	return false
}

func (s *TaskManagementService) AddDependency(taskID, dependsOnID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.reachable(dependsOnID, taskID) {
		for _, obs := range s.observers {
			obs.OnDependencyRejected(taskID, dependsOnID)
		}
		return &DependencyCycleError{"Adding " + taskID + " depends on " + dependsOnID + " would create a cycle"}
	}
	s.tasks[taskID].AddDependency(dependsOnID)
	return nil
}

func (s *TaskManagementService) StartTask(taskID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	task, ok := s.tasks[taskID]
	if !ok {
		return &InvalidTaskError{"Unknown task: " + taskID}
	}
	for depID := range task.Dependencies() {
		if s.tasks[depID].Status() != Done {
			for _, obs := range s.observers {
				obs.OnTaskBlocked(taskID, "Blocked by incomplete dependencies")
			}
			return &TaskBlockedError{"Task " + taskID + " is blocked by incomplete dependencies"}
		}
	}
	task.SetStatus(InProgress)
	for _, obs := range s.observers {
		obs.OnTaskStarted(task)
	}
	return nil
}

func (s *TaskManagementService) CompleteTask(taskID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	task, ok := s.tasks[taskID]
	if !ok || task.Status() != InProgress {
		return &InvalidTaskError{"Task " + taskID + " is not in progress"}
	}
	task.SetStatus(Done)
	for _, obs := range s.observers {
		obs.OnTaskCompleted(task)
	}
	return nil
}

func (s *TaskManagementService) GetNextAvailableTask() *Task {
	var candidates []*Task
	for _, task := range s.tasks {
		if task.Status() != Todo {
			continue
		}
		unblocked := true
		for depID := range task.Dependencies() {
			if s.tasks[depID].Status() != Done {
				unblocked = false
				break
			}
		}
		if unblocked {
			candidates = append(candidates, task)
		}
	}
	return s.prioritizationStrategy.PickNext(candidates)
}

func main() {
	service := NewTaskManagementService(HighestPriorityFirstStrategy{})
	service.AddObserver(ConsoleTaskObserver{})
	factory := &TaskFactory{}

	design := service.CreateTask("Design API", High, factory)
	implement := service.CreateTask("Implement API", Medium, factory)
	service.AddDependency(implement.TaskID(), design.TaskID())

	if err := service.AddDependency(design.TaskID(), implement.TaskID()); err != nil {
		fmt.Println("Caught: " + err.Error())
	}

	fmt.Println("Next available task: " + service.GetNextAvailableTask().TaskID())

	if err := service.StartTask(implement.TaskID()); err != nil {
		fmt.Println("Caught: " + err.Error())
	}

	service.StartTask(design.TaskID())
	service.CompleteTask(design.TaskID())
	service.StartTask(implement.TaskID())
	service.CompleteTask(implement.TaskID())

	none := service.GetNextAvailableTask()
	if none == nil {
		fmt.Println("Next available task: none")
	} else {
		fmt.Println("Next available task: " + none.TaskID())
	}

	if err := service.CompleteTask(design.TaskID()); err != nil {
		fmt.Println("Caught: " + err.Error())
	}
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a dependency chain, a rejected cycle, priority-based next-task selection, and a blocked start that later succeeds:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        TaskManagementService service = new TaskManagementService(new HighestPriorityFirstStrategy());
        service.addObserver(new ConsoleTaskObserver());
        TaskFactory factory = new TaskFactory();

        Task t1 = service.createTask("Design API", TaskPriority.HIGH, factory);
        Task t2 = service.createTask("Implement API", TaskPriority.HIGH, factory);
        Task t3 = service.createTask("Write Tests", TaskPriority.MEDIUM, factory);
        Task t4 = service.createTask("Deploy", TaskPriority.LOW, factory);
        Task t5 = service.createTask("Write Docs", TaskPriority.LOW, factory);

        service.addDependency(t2.getTaskId(), t1.getTaskId());
        service.addDependency(t3.getTaskId(), t2.getTaskId());
        service.addDependency(t4.getTaskId(), t3.getTaskId());

        try {
            service.addDependency(t1.getTaskId(), t4.getTaskId());
        } catch (DependencyCycleException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        Task next = service.getNextAvailableTask();
        System.out.println("Next available task: " + next.getTaskId());

        try {
            service.startTask(t2.getTaskId());
        } catch (TaskBlockedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.startTask(t1.getTaskId());
        service.completeTask(t1.getTaskId());
        service.startTask(t2.getTaskId());
    }
}

enum TaskStatus { TODO, IN_PROGRESS, DONE }
enum TaskPriority { LOW, MEDIUM, HIGH }

class Task {
    private final String taskId;
    private final String title;
    private final TaskPriority priority;
    private TaskStatus status;
    private final Set<String> dependencies = new HashSet<>();

    public Task(String taskId, String title, TaskPriority priority) {
        this.taskId = taskId;
        this.title = title;
        this.priority = priority;
        this.status = TaskStatus.TODO;
    }

    public String getTaskId() { return taskId; }
    public String getTitle() { return title; }
    public TaskPriority getPriority() { return priority; }
    public TaskStatus getStatus() { return status; }
    public void setStatus(TaskStatus status) { this.status = status; }
    public Set<String> getDependencies() { return dependencies; }
    public void addDependency(String dependsOnId) { dependencies.add(dependsOnId); }
}

class TaskFactory {
    private int counter = 0;

    public Task createTask(String title, TaskPriority priority) {
        counter++;
        return new Task("TASK-" + counter, title, priority);
    }
}

interface TaskPrioritizationStrategy {
    Task pickNext(List<Task> unblockedTodoTasks);
}

class HighestPriorityFirstStrategy implements TaskPrioritizationStrategy {
    @Override
    public Task pickNext(List<Task> unblockedTodoTasks) {
        Task best = null;
        for (Task t : unblockedTodoTasks) {
            if (best == null
                    || t.getPriority().ordinal() > best.getPriority().ordinal()
                    || (t.getPriority() == best.getPriority() && t.getTaskId().compareTo(best.getTaskId()) < 0)) {
                best = t;
            }
        }
        return best;
    }
}

interface TaskObserver {
    void onTaskCreated(Task task);
    void onDependencyRejected(String taskId, String dependsOnId);
    void onTaskStarted(Task task);
    void onTaskBlocked(String taskId, String reason);
    void onTaskCompleted(Task task);
}

class ConsoleTaskObserver implements TaskObserver {
    @Override
    public void onTaskCreated(Task task) {
        System.out.println("Task " + task.getTaskId() + " created: " + task.getTitle() + " (" + task.getPriority() + ")");
    }

    @Override
    public void onDependencyRejected(String taskId, String dependsOnId) {
        System.out.println("Dependency rejected: " + taskId + " depends on " + dependsOnId + " would create a cycle");
    }

    @Override
    public void onTaskStarted(Task task) {
        System.out.println("Task " + task.getTaskId() + " started");
    }

    @Override
    public void onTaskBlocked(String taskId, String reason) {
        System.out.println("Task " + taskId + " blocked: " + reason);
    }

    @Override
    public void onTaskCompleted(Task task) {
        System.out.println("Task " + task.getTaskId() + " completed");
    }
}

class DependencyCycleException extends RuntimeException {
    public DependencyCycleException(String msg) { super(msg); }
}
class TaskBlockedException extends RuntimeException {
    public TaskBlockedException(String msg) { super(msg); }
}
class InvalidTaskException extends RuntimeException {
    public InvalidTaskException(String msg) { super(msg); }
}

class TaskManagementService {
    private final Map<String, Task> tasks = new HashMap<>();
    private final TaskPrioritizationStrategy prioritizationStrategy;
    private final List<TaskObserver> observers = new ArrayList<>();

    public TaskManagementService(TaskPrioritizationStrategy prioritizationStrategy) {
        this.prioritizationStrategy = prioritizationStrategy;
    }

    public void addObserver(TaskObserver observer) { observers.add(observer); }

    public Task createTask(String title, TaskPriority priority, TaskFactory factory) {
        Task task = factory.createTask(title, priority);
        tasks.put(task.getTaskId(), task);
        for (TaskObserver obs : observers) obs.onTaskCreated(task);
        return task;
    }

    private boolean reachable(String from, String to) {
        Set<String> visited = new HashSet<>();
        Deque<String> stack = new ArrayDeque<>();
        stack.push(from);
        while (!stack.isEmpty()) {
            String current = stack.pop();
            if (current.equals(to)) return true;
            if (!visited.add(current)) continue;
            Task currentTask = tasks.get(current);
            if (currentTask != null) {
                for (String dep : currentTask.getDependencies()) stack.push(dep);
            }
        }
        return false;
    }

    public synchronized void addDependency(String taskId, String dependsOnId) {
        if (reachable(dependsOnId, taskId)) {
            for (TaskObserver obs : observers) obs.onDependencyRejected(taskId, dependsOnId);
            throw new DependencyCycleException("Adding " + taskId + " depends on " + dependsOnId + " would create a cycle");
        }
        tasks.get(taskId).addDependency(dependsOnId);
    }

    public synchronized void startTask(String taskId) {
        Task task = tasks.get(taskId);
        if (task == null) throw new InvalidTaskException("Unknown task: " + taskId);
        for (String depId : task.getDependencies()) {
            if (tasks.get(depId).getStatus() != TaskStatus.DONE) {
                for (TaskObserver obs : observers) obs.onTaskBlocked(taskId, "Blocked by incomplete dependencies");
                throw new TaskBlockedException("Task " + taskId + " is blocked by incomplete dependencies");
            }
        }
        task.setStatus(TaskStatus.IN_PROGRESS);
        for (TaskObserver obs : observers) obs.onTaskStarted(task);
    }

    public synchronized void completeTask(String taskId) {
        Task task = tasks.get(taskId);
        if (task == null || task.getStatus() != TaskStatus.IN_PROGRESS) {
            throw new InvalidTaskException("Task " + taskId + " is not in progress");
        }
        task.setStatus(TaskStatus.DONE);
        for (TaskObserver obs : observers) obs.onTaskCompleted(task);
    }

    public Task getNextAvailableTask() {
        List<Task> candidates = new ArrayList<>();
        for (Task task : tasks.values()) {
            if (task.getStatus() != TaskStatus.TODO) continue;
            boolean unblocked = true;
            for (String depId : task.getDependencies()) {
                if (tasks.get(depId).getStatus() != TaskStatus.DONE) { unblocked = false; break; }
            }
            if (unblocked) candidates.add(task);
        }
        return prioritizationStrategy.pickNext(candidates);
    }
}
```

**python**

```python
from enum import Enum


class TaskStatus(Enum):
    TODO = "TODO"
    IN_PROGRESS = "IN_PROGRESS"
    DONE = "DONE"

class TaskPriority(Enum):
    LOW = 1
    MEDIUM = 2
    HIGH = 3

class Task:
    def __init__(self, task_id, title, priority):
        self.task_id = task_id
        self.title = title
        self.priority = priority
        self.status = TaskStatus.TODO
        self.dependencies = set()

    def add_dependency(self, depends_on_id):
        self.dependencies.add(depends_on_id)

class TaskFactory:
    def __init__(self):
        self.counter = 0

    def create_task(self, title, priority):
        self.counter += 1
        return Task(f"TASK-{self.counter}", title, priority)

class TaskPrioritizationStrategy:
    def pick_next(self, unblocked_todo_tasks):
        raise NotImplementedError

class HighestPriorityFirstStrategy(TaskPrioritizationStrategy):
    def pick_next(self, unblocked_todo_tasks):
        best = None
        for t in unblocked_todo_tasks:
            if (best is None
                    or t.priority.value > best.priority.value
                    or (t.priority == best.priority and t.task_id < best.task_id)):
                best = t
        return best

class TaskObserver:
    def on_task_created(self, task): raise NotImplementedError
    def on_dependency_rejected(self, task_id, depends_on_id): raise NotImplementedError
    def on_task_started(self, task): raise NotImplementedError
    def on_task_blocked(self, task_id, reason): raise NotImplementedError
    def on_task_completed(self, task): raise NotImplementedError

class ConsoleTaskObserver(TaskObserver):
    def on_task_created(self, task):
        print(f"Task {task.task_id} created: {task.title} ({task.priority.name})")

    def on_dependency_rejected(self, task_id, depends_on_id):
        print(f"Dependency rejected: {task_id} depends on {depends_on_id} would create a cycle")

    def on_task_started(self, task):
        print(f"Task {task.task_id} started")

    def on_task_blocked(self, task_id, reason):
        print(f"Task {task_id} blocked: {reason}")

    def on_task_completed(self, task):
        print(f"Task {task.task_id} completed")

class DependencyCycleException(Exception): pass
class TaskBlockedException(Exception): pass
class InvalidTaskException(Exception): pass

class TaskManagementService:
    def __init__(self, prioritization_strategy):
        self.tasks = {}
        self.prioritization_strategy = prioritization_strategy
        self.observers = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def create_task(self, title, priority, factory):
        task = factory.create_task(title, priority)
        self.tasks[task.task_id] = task
        for obs in self.observers:
            obs.on_task_created(task)
        return task

    def _reachable(self, from_id, to_id):
        visited = set()
        stack = [from_id]
        while stack:
            current = stack.pop()
            if current == to_id:
                return True
            if current in visited:
                continue
            visited.add(current)
            current_task = self.tasks.get(current)
            if current_task is not None:
                for dep in current_task.dependencies:
                    stack.append(dep)
        return False

    def add_dependency(self, task_id, depends_on_id):
        if self._reachable(depends_on_id, task_id):
            for obs in self.observers:
                obs.on_dependency_rejected(task_id, depends_on_id)
            raise DependencyCycleException(f"Adding {task_id} depends on {depends_on_id} would create a cycle")
        self.tasks[task_id].add_dependency(depends_on_id)

    def start_task(self, task_id):
        task = self.tasks.get(task_id)
        if task is None:
            raise InvalidTaskException(f"Unknown task: {task_id}")
        for dep_id in task.dependencies:
            if self.tasks[dep_id].status != TaskStatus.DONE:
                for obs in self.observers:
                    obs.on_task_blocked(task_id, "Blocked by incomplete dependencies")
                raise TaskBlockedException(f"Task {task_id} is blocked by incomplete dependencies")
        task.status = TaskStatus.IN_PROGRESS
        for obs in self.observers:
            obs.on_task_started(task)

    def complete_task(self, task_id):
        task = self.tasks.get(task_id)
        if task is None or task.status != TaskStatus.IN_PROGRESS:
            raise InvalidTaskException(f"Task {task_id} is not in progress")
        task.status = TaskStatus.DONE
        for obs in self.observers:
            obs.on_task_completed(task)

    def get_next_available_task(self):
        candidates = []
        for task in self.tasks.values():
            if task.status != TaskStatus.TODO:
                continue
            unblocked = True
            for dep_id in task.dependencies:
                if self.tasks[dep_id].status != TaskStatus.DONE:
                    unblocked = False
                    break
            if unblocked:
                candidates.append(task)
        return self.prioritization_strategy.pick_next(candidates)

def main():
    service = TaskManagementService(HighestPriorityFirstStrategy())
    service.add_observer(ConsoleTaskObserver())
    factory = TaskFactory()

    t1 = service.create_task("Design API", TaskPriority.HIGH, factory)
    t2 = service.create_task("Implement API", TaskPriority.HIGH, factory)
    t3 = service.create_task("Write Tests", TaskPriority.MEDIUM, factory)
    t4 = service.create_task("Deploy", TaskPriority.LOW, factory)
    t5 = service.create_task("Write Docs", TaskPriority.LOW, factory)

    service.add_dependency(t2.task_id, t1.task_id)
    service.add_dependency(t3.task_id, t2.task_id)
    service.add_dependency(t4.task_id, t3.task_id)

    try:
        service.add_dependency(t1.task_id, t4.task_id)
    except DependencyCycleException as e:
        print(f"Caught expected: {e}")

    next_task = service.get_next_available_task()
    print(f"Next available task: {next_task.task_id}")

    try:
        service.start_task(t2.task_id)
    except TaskBlockedException as e:
        print(f"Caught expected: {e}")

    service.start_task(t1.task_id)
    service.complete_task(t1.task_id)
    service.start_task(t2.task_id)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <stdexcept>
using namespace std;

enum class TaskStatus { TODO, IN_PROGRESS, DONE };
enum class TaskPriority { LOW, MEDIUM, HIGH };

string priorityName(TaskPriority p) {
    switch (p) {
        case TaskPriority::LOW: return "LOW";
        case TaskPriority::MEDIUM: return "MEDIUM";
        case TaskPriority::HIGH: return "HIGH";
    }
    return "UNKNOWN";
}

class Task {
public:
    string taskId;
    string title;
    TaskPriority priority;
    TaskStatus status;
    set<string> dependencies;

    Task() {}
    Task(string id, string t, TaskPriority p)
        : taskId(id), title(t), priority(p), status(TaskStatus::TODO) {}

    void addDependency(string dependsOnId) { dependencies.insert(dependsOnId); }
};

class TaskFactory {
    int counter = 0;

public:
    Task createTask(string title, TaskPriority priority) {
        counter++;
        return Task("TASK-" + to_string(counter), title, priority);
    }
};

class TaskPrioritizationStrategy {
public:
    virtual Task* pickNext(vector<Task*>& unblockedTodoTasks) = 0;
    virtual ~TaskPrioritizationStrategy() {}
};

class HighestPriorityFirstStrategy : public TaskPrioritizationStrategy {
public:
    Task* pickNext(vector<Task*>& unblockedTodoTasks) override {
        Task* best = nullptr;
        for (Task* t : unblockedTodoTasks) {
            if (best == nullptr
                    || (int)t->priority > (int)best->priority
                    || (t->priority == best->priority && t->taskId < best->taskId)) {
                best = t;
            }
        }
        return best;
    }
};

class TaskObserver {
public:
    virtual void onTaskCreated(const Task& task) = 0;
    virtual void onDependencyRejected(const string& taskId, const string& dependsOnId) = 0;
    virtual void onTaskStarted(const Task& task) = 0;
    virtual void onTaskBlocked(const string& taskId, const string& reason) = 0;
    virtual void onTaskCompleted(const Task& task) = 0;
    virtual ~TaskObserver() {}
};

class ConsoleTaskObserver : public TaskObserver {
public:
    void onTaskCreated(const Task& task) override {
        cout << "Task " << task.taskId << " created: " << task.title << " (" << priorityName(task.priority) << ")" << endl;
    }
    void onDependencyRejected(const string& taskId, const string& dependsOnId) override {
        cout << "Dependency rejected: " << taskId << " depends on " << dependsOnId << " would create a cycle" << endl;
    }
    void onTaskStarted(const Task& task) override {
        cout << "Task " << task.taskId << " started" << endl;
    }
    void onTaskBlocked(const string& taskId, const string& reason) override {
        cout << "Task " << taskId << " blocked: " << reason << endl;
    }
    void onTaskCompleted(const Task& task) override {
        cout << "Task " << task.taskId << " completed" << endl;
    }
};

class DependencyCycleException : public runtime_error {
public: DependencyCycleException(const string& msg) : runtime_error(msg) {}
};
class TaskBlockedException : public runtime_error {
public: TaskBlockedException(const string& msg) : runtime_error(msg) {}
};
class InvalidTaskException : public runtime_error {
public: InvalidTaskException(const string& msg) : runtime_error(msg) {}
};

class TaskManagementService {
    map<string, Task> tasks;
    shared_ptr<TaskPrioritizationStrategy> prioritizationStrategy;
    vector<shared_ptr<TaskObserver>> observers;

    bool reachable(string from, string to) {
        set<string> visited;
        vector<string> stack;
        stack.push_back(from);
        while (!stack.empty()) {
            string current = stack.back();
            stack.pop_back();
            if (current == to) return true;
            if (visited.count(current)) continue;
            visited.insert(current);
            auto it = tasks.find(current);
            if (it != tasks.end()) {
                for (auto& dep : it->second.dependencies) stack.push_back(dep);
            }
        }
        return false;
    }

public:
    TaskManagementService(shared_ptr<TaskPrioritizationStrategy> strategy) : prioritizationStrategy(strategy) {}

    void addObserver(shared_ptr<TaskObserver> observer) { observers.push_back(observer); }

    Task createTask(string title, TaskPriority priority, TaskFactory& factory) {
        Task task = factory.createTask(title, priority);
        tasks.insert({task.taskId, task});
        for (auto& obs : observers) obs->onTaskCreated(tasks.at(task.taskId));
        return tasks.at(task.taskId);
    }

    void addDependency(string taskId, string dependsOnId) {
        if (reachable(dependsOnId, taskId)) {
            for (auto& obs : observers) obs->onDependencyRejected(taskId, dependsOnId);
            throw DependencyCycleException("Adding " + taskId + " depends on " + dependsOnId + " would create a cycle");
        }
        tasks.at(taskId).addDependency(dependsOnId);
    }

    void startTask(string taskId) {
        auto it = tasks.find(taskId);
        if (it == tasks.end()) throw InvalidTaskException("Unknown task: " + taskId);
        Task& task = it->second;
        for (auto& depId : task.dependencies) {
            if (tasks.at(depId).status != TaskStatus::DONE) {
                for (auto& obs : observers) obs->onTaskBlocked(taskId, "Blocked by incomplete dependencies");
                throw TaskBlockedException("Task " + taskId + " is blocked by incomplete dependencies");
            }
        }
        task.status = TaskStatus::IN_PROGRESS;
        for (auto& obs : observers) obs->onTaskStarted(task);
    }

    void completeTask(string taskId) {
        auto it = tasks.find(taskId);
        if (it == tasks.end() || it->second.status != TaskStatus::IN_PROGRESS) {
            throw InvalidTaskException("Task " + taskId + " is not in progress");
        }
        it->second.status = TaskStatus::DONE;
        for (auto& obs : observers) obs->onTaskCompleted(it->second);
    }

    Task* getNextAvailableTask() {
        vector<Task*> candidates;
        for (auto& entry : tasks) {
            Task& task = entry.second;
            if (task.status != TaskStatus::TODO) continue;
            bool unblocked = true;
            for (auto& depId : task.dependencies) {
                if (tasks.at(depId).status != TaskStatus::DONE) { unblocked = false; break; }
            }
            if (unblocked) candidates.push_back(&task);
        }
        return prioritizationStrategy->pickNext(candidates);
    }
};

int main() {
    auto service = TaskManagementService(make_shared<HighestPriorityFirstStrategy>());
    service.addObserver(make_shared<ConsoleTaskObserver>());
    TaskFactory factory;

    Task t1 = service.createTask("Design API", TaskPriority::HIGH, factory);
    Task t2 = service.createTask("Implement API", TaskPriority::HIGH, factory);
    Task t3 = service.createTask("Write Tests", TaskPriority::MEDIUM, factory);
    Task t4 = service.createTask("Deploy", TaskPriority::LOW, factory);
    Task t5 = service.createTask("Write Docs", TaskPriority::LOW, factory);

    service.addDependency(t2.taskId, t1.taskId);
    service.addDependency(t3.taskId, t2.taskId);
    service.addDependency(t4.taskId, t3.taskId);

    try {
        service.addDependency(t1.taskId, t4.taskId);
    } catch (DependencyCycleException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    Task* next = service.getNextAvailableTask();
    cout << "Next available task: " << next->taskId << endl;

    try {
        service.startTask(t2.taskId);
    } catch (TaskBlockedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.startTask(t1.taskId);
    service.completeTask(t1.taskId);
    service.startTask(t2.taskId);

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum TaskStatus
{
    TODO,
    IN_PROGRESS,
    DONE
}

enum TaskPriority
{
    LOW,
    MEDIUM,
    HIGH
}

class Task
{
    private readonly HashSet<string> dependencies = new HashSet<string>();

    public Task(string taskId, string title, TaskPriority priority)
    {
        TaskId = taskId;
        Title = title;
        Priority = priority;
        Status = TaskStatus.TODO;
    }

    public string TaskId { get; private set; }
    public string Title { get; private set; }
    public TaskPriority Priority { get; private set; }
    public TaskStatus Status { get; set; }
    public HashSet<string> Dependencies { get { return dependencies; } }

    public void AddDependency(string dependsOnId)
    {
        dependencies.Add(dependsOnId);
    }
}

class TaskFactory
{
    private int counter = 0;

    public Task CreateTask(string title, TaskPriority priority)
    {
        counter++;
        return new Task("TASK-" + counter, title, priority);
    }
}

interface ITaskPrioritizationStrategy
{
    Task PickNext(List<Task> unblockedTodoTasks);
}

class HighestPriorityFirstStrategy : ITaskPrioritizationStrategy
{
    public Task PickNext(List<Task> unblockedTodoTasks)
    {
        Task best = null;
        foreach (Task t in unblockedTodoTasks)
        {
            if (best == null
                    || (int)t.Priority > (int)best.Priority
                    || (t.Priority == best.Priority && string.CompareOrdinal(t.TaskId, best.TaskId) < 0))
            {
                best = t;
            }
        }
        return best;
    }
}

interface ITaskObserver
{
    void OnTaskCreated(Task task);
    void OnDependencyRejected(string taskId, string dependsOnId);
    void OnTaskStarted(Task task);
    void OnTaskBlocked(string taskId, string reason);
    void OnTaskCompleted(Task task);
}

class ConsoleTaskObserver : ITaskObserver
{
    public void OnTaskCreated(Task task)
    {
        Console.WriteLine("Task " + task.TaskId + " created: " + task.Title + " (" + task.Priority + ")");
    }

    public void OnDependencyRejected(string taskId, string dependsOnId)
    {
        Console.WriteLine("Dependency rejected: " + taskId + " depends on " + dependsOnId + " would create a cycle");
    }

    public void OnTaskStarted(Task task)
    {
        Console.WriteLine("Task " + task.TaskId + " started");
    }

    public void OnTaskBlocked(string taskId, string reason)
    {
        Console.WriteLine("Task " + taskId + " blocked: " + reason);
    }

    public void OnTaskCompleted(Task task)
    {
        Console.WriteLine("Task " + task.TaskId + " completed");
    }
}

class DependencyCycleException : Exception
{
    public DependencyCycleException(string msg) : base(msg) { }
}

class TaskBlockedException : Exception
{
    public TaskBlockedException(string msg) : base(msg) { }
}

class InvalidTaskException : Exception
{
    public InvalidTaskException(string msg) : base(msg) { }
}

class TaskManagementService
{
    private readonly Dictionary<string, Task> tasks = new Dictionary<string, Task>();
    private readonly ITaskPrioritizationStrategy prioritizationStrategy;
    private readonly List<ITaskObserver> observers = new List<ITaskObserver>();
    private readonly object sync = new object();
    private const string NotInProgress = "not in progress";

    public TaskManagementService(ITaskPrioritizationStrategy prioritizationStrategy)
    {
        this.prioritizationStrategy = prioritizationStrategy;
    }

    public void AddObserver(ITaskObserver observer)
    {
        observers.Add(observer);
    }

    public Task CreateTask(string title, TaskPriority priority, TaskFactory factory)
    {
        Task task = factory.CreateTask(title, priority);
        tasks[task.TaskId] = task;
        foreach (ITaskObserver obs in observers) obs.OnTaskCreated(task);
        return task;
    }

    private bool Reachable(string from, string to)
    {
        HashSet<string> visited = new HashSet<string>();
        Stack<string> stack = new Stack<string>();
        stack.Push(from);
        while (stack.Count > 0)
        {
            string current = stack.Pop();
            if (current == to) return true;
            if (!visited.Add(current)) continue;
            Task currentTask;
            if (tasks.TryGetValue(current, out currentTask))
            {
                foreach (string dep in currentTask.Dependencies) stack.Push(dep);
            }
        }
        return false;
    }

    public void AddDependency(string taskId, string dependsOnId)
    {
        lock (sync)
        {
            if (Reachable(dependsOnId, taskId))
            {
                foreach (ITaskObserver obs in observers) obs.OnDependencyRejected(taskId, dependsOnId);
                throw new DependencyCycleException("Adding " + taskId + " depends on " + dependsOnId + " would create a cycle");
            }
            tasks[taskId].AddDependency(dependsOnId);
        }
    }

    public void StartTask(string taskId)
    {
        lock (sync)
        {
            Task task;
            if (!tasks.TryGetValue(taskId, out task)) throw new InvalidTaskException("Unknown task: " + taskId);
            foreach (string depId in task.Dependencies)
            {
                if (tasks[depId].Status != TaskStatus.DONE)
                {
                    foreach (ITaskObserver obs in observers) obs.OnTaskBlocked(taskId, "Blocked by incomplete dependencies");
                    throw new TaskBlockedException("Task " + taskId + " is blocked by incomplete dependencies");
                }
            }
            task.Status = TaskStatus.IN_PROGRESS;
            foreach (ITaskObserver obs in observers) obs.OnTaskStarted(task);
        }
    }

    public void CompleteTask(string taskId)
    {
        lock (sync)
        {
            Task task;
            if (!tasks.TryGetValue(taskId, out task) || task.Status != TaskStatus.IN_PROGRESS)
            {
                throw new InvalidTaskException("Task " + taskId + " is " + NotInProgress);
            }
            task.Status = TaskStatus.DONE;
            foreach (ITaskObserver obs in observers) obs.OnTaskCompleted(task);
        }
    }

    public Task GetNextAvailableTask()
    {
        List<Task> candidates = new List<Task>();
        foreach (Task task in tasks.Values)
        {
            if (task.Status != TaskStatus.TODO) continue;
            bool unblocked = true;
            foreach (string depId in task.Dependencies)
            {
                if (tasks[depId].Status != TaskStatus.DONE) { unblocked = false; break; }
            }
            if (unblocked) candidates.Add(task);
        }
        return prioritizationStrategy.PickNext(candidates);
    }
}

class Program
{
    static void Main(string[] args)
    {
        TaskManagementService service = new TaskManagementService(new HighestPriorityFirstStrategy());
        service.AddObserver(new ConsoleTaskObserver());
        TaskFactory factory = new TaskFactory();

        Task t1 = service.CreateTask("Design API", TaskPriority.HIGH, factory);
        Task t2 = service.CreateTask("Implement API", TaskPriority.HIGH, factory);
        Task t3 = service.CreateTask("Write Tests", TaskPriority.MEDIUM, factory);
        Task t4 = service.CreateTask("Deploy", TaskPriority.LOW, factory);
        Task t5 = service.CreateTask("Write Docs", TaskPriority.LOW, factory);

        service.AddDependency(t2.TaskId, t1.TaskId);
        service.AddDependency(t3.TaskId, t2.TaskId);
        service.AddDependency(t4.TaskId, t3.TaskId);

        try
        {
            service.AddDependency(t1.TaskId, t4.TaskId);
        }
        catch (DependencyCycleException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Task next = service.GetNextAvailableTask();
        Console.WriteLine("Next available task: " + next.TaskId);

        try
        {
            service.StartTask(t2.TaskId);
        }
        catch (TaskBlockedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.StartTask(t1.TaskId);
        service.CompleteTask(t1.TaskId);
        service.StartTask(t2.TaskId);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type TaskStatus int

const (
	Todo TaskStatus = iota
	InProgress
	Done
)

func (s TaskStatus) String() string {
	switch s {
	case Todo:
		return "TODO"
	case InProgress:
		return "IN_PROGRESS"
	case Done:
		return "DONE"
	}
	return "UNKNOWN"
}

type TaskPriority int

const (
	Low TaskPriority = iota
	Medium
	High
)

func (p TaskPriority) String() string {
	switch p {
	case Low:
		return "LOW"
	case Medium:
		return "MEDIUM"
	case High:
		return "HIGH"
	}
	return "UNKNOWN"
}

type Task struct {
	taskID       string
	title        string
	priority     TaskPriority
	status       TaskStatus
	dependencies map[string]bool
}

func NewTask(taskID, title string, priority TaskPriority) *Task {
	return &Task{taskID: taskID, title: title, priority: priority, status: Todo, dependencies: map[string]bool{}}
}

func (t *Task) TaskID() string                   { return t.taskID }
func (t *Task) Title() string                    { return t.title }
func (t *Task) Priority() TaskPriority           { return t.priority }
func (t *Task) Status() TaskStatus               { return t.status }
func (t *Task) SetStatus(status TaskStatus)      { t.status = status }
func (t *Task) Dependencies() map[string]bool    { return t.dependencies }
func (t *Task) AddDependency(dependsOnID string) { t.dependencies[dependsOnID] = true }

type TaskFactory struct {
	counter int
}

func (f *TaskFactory) CreateTask(title string, priority TaskPriority) *Task {
	f.counter++
	return NewTask(fmt.Sprintf("TASK-%d", f.counter), title, priority)
}

type TaskPrioritizationStrategy interface {
	PickNext(unblockedTodoTasks []*Task) *Task
}

type HighestPriorityFirstStrategy struct{}

func (HighestPriorityFirstStrategy) PickNext(unblockedTodoTasks []*Task) *Task {
	var best *Task
	for _, t := range unblockedTodoTasks {
		if best == nil ||
			t.Priority() > best.Priority() ||
			(t.Priority() == best.Priority() && t.TaskID() < best.TaskID()) {
			best = t
		}
	}
	return best
}

type TaskObserver interface {
	OnTaskCreated(task *Task)
	OnDependencyRejected(taskID, dependsOnID string)
	OnTaskStarted(task *Task)
	OnTaskBlocked(taskID, reason string)
	OnTaskCompleted(task *Task)
}

type ConsoleTaskObserver struct{}

func (ConsoleTaskObserver) OnTaskCreated(task *Task) {
	fmt.Println("Task " + task.TaskID() + " created: " + task.Title() + " (" + task.Priority().String() + ")")
}

func (ConsoleTaskObserver) OnDependencyRejected(taskID, dependsOnID string) {
	fmt.Println("Dependency rejected: " + taskID + " depends on " + dependsOnID + " would create a cycle")
}

func (ConsoleTaskObserver) OnTaskStarted(task *Task) {
	fmt.Println("Task " + task.TaskID() + " started")
}

func (ConsoleTaskObserver) OnTaskBlocked(taskID, reason string) {
	fmt.Println("Task " + taskID + " blocked: " + reason)
}

func (ConsoleTaskObserver) OnTaskCompleted(task *Task) {
	fmt.Println("Task " + task.TaskID() + " completed")
}

type DependencyCycleError struct{ msg string }

func (e *DependencyCycleError) Error() string { return e.msg }

type TaskBlockedError struct{ msg string }

func (e *TaskBlockedError) Error() string { return e.msg }

type InvalidTaskError struct{ msg string }

func (e *InvalidTaskError) Error() string { return e.msg }

type TaskManagementService struct {
	mu                     sync.Mutex
	tasks                  map[string]*Task
	prioritizationStrategy TaskPrioritizationStrategy
	observers              []TaskObserver
}

func NewTaskManagementService(prioritizationStrategy TaskPrioritizationStrategy) *TaskManagementService {
	return &TaskManagementService{tasks: map[string]*Task{}, prioritizationStrategy: prioritizationStrategy}
}

func (s *TaskManagementService) AddObserver(observer TaskObserver) {
	s.observers = append(s.observers, observer)
}

func (s *TaskManagementService) CreateTask(title string, priority TaskPriority, factory *TaskFactory) *Task {
	task := factory.CreateTask(title, priority)
	s.tasks[task.TaskID()] = task
	for _, obs := range s.observers {
		obs.OnTaskCreated(task)
	}
	return task
}

func (s *TaskManagementService) reachable(from, to string) bool {
	visited := map[string]bool{}
	stack := []string{from}
	for len(stack) > 0 {
		current := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		if current == to {
			return true
		}
		if visited[current] {
			continue
		}
		visited[current] = true
		if currentTask, ok := s.tasks[current]; ok {
			for dep := range currentTask.Dependencies() {
				stack = append(stack, dep)
			}
		}
	}
	return false
}

func (s *TaskManagementService) AddDependency(taskID, dependsOnID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.reachable(dependsOnID, taskID) {
		for _, obs := range s.observers {
			obs.OnDependencyRejected(taskID, dependsOnID)
		}
		return &DependencyCycleError{"Adding " + taskID + " depends on " + dependsOnID + " would create a cycle"}
	}
	s.tasks[taskID].AddDependency(dependsOnID)
	return nil
}

func (s *TaskManagementService) StartTask(taskID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	task, ok := s.tasks[taskID]
	if !ok {
		return &InvalidTaskError{"Unknown task: " + taskID}
	}
	for depID := range task.Dependencies() {
		if s.tasks[depID].Status() != Done {
			for _, obs := range s.observers {
				obs.OnTaskBlocked(taskID, "Blocked by incomplete dependencies")
			}
			return &TaskBlockedError{"Task " + taskID + " is blocked by incomplete dependencies"}
		}
	}
	task.SetStatus(InProgress)
	for _, obs := range s.observers {
		obs.OnTaskStarted(task)
	}
	return nil
}

func (s *TaskManagementService) CompleteTask(taskID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	task, ok := s.tasks[taskID]
	if !ok || task.Status() != InProgress {
		return &InvalidTaskError{"Task " + taskID + " is not in progress"}
	}
	task.SetStatus(Done)
	for _, obs := range s.observers {
		obs.OnTaskCompleted(task)
	}
	return nil
}

func (s *TaskManagementService) GetNextAvailableTask() *Task {
	var candidates []*Task
	for _, task := range s.tasks {
		if task.Status() != Todo {
			continue
		}
		unblocked := true
		for depID := range task.Dependencies() {
			if s.tasks[depID].Status() != Done {
				unblocked = false
				break
			}
		}
		if unblocked {
			candidates = append(candidates, task)
		}
	}
	return s.prioritizationStrategy.PickNext(candidates)
}

func main() {
	service := NewTaskManagementService(HighestPriorityFirstStrategy{})
	service.AddObserver(ConsoleTaskObserver{})
	factory := &TaskFactory{}

	t1 := service.CreateTask("Design API", High, factory)
	t2 := service.CreateTask("Implement API", High, factory)
	t3 := service.CreateTask("Write Tests", Medium, factory)
	t4 := service.CreateTask("Deploy", Low, factory)
	service.CreateTask("Write Docs", Low, factory)

	service.AddDependency(t2.TaskID(), t1.TaskID())
	service.AddDependency(t3.TaskID(), t2.TaskID())
	service.AddDependency(t4.TaskID(), t3.TaskID())

	if err := service.AddDependency(t1.TaskID(), t4.TaskID()); err != nil {
		if _, ok := err.(*DependencyCycleError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	next := service.GetNextAvailableTask()
	fmt.Println("Next available task: " + next.TaskID())

	if err := service.StartTask(t2.TaskID()); err != nil {
		if _, ok := err.(*TaskBlockedError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	service.StartTask(t1.TaskID())
	service.CompleteTask(t1.TaskID())
	service.StartTask(t2.TaskID())
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/taskmanagement/
  Task.java
  TaskStatus.java
  TaskPriority.java
  TaskFactory.java
  TaskPrioritizationStrategy.java
  HighestPriorityFirstStrategy.java
  TaskObserver.java
  ConsoleTaskObserver.java
  TaskManagementService.java
  exceptions/
    DependencyCycleException.java
    TaskBlockedException.java
    InvalidTaskException.java
  Main.java
```

**python**

```python
taskmanagement/
  __init__.py
  task.py
  task_factory.py
  prioritization_strategy.py
  task_observer.py
  exceptions.py
  task_management_service.py
  main.py
```

**cpp**

```cpp
taskmanagement/
  include/
    Task.h
    TaskFactory.h
    TaskPrioritizationStrategy.h
    TaskObserver.h
    Exceptions.h
    TaskManagementService.h
  src/
    TaskFactory.cpp
    HighestPriorityFirstStrategy.cpp
    TaskManagementService.cpp
    main.cpp
```

**csharp**

```csharp
taskmanagement/
  Task.cs
  TaskFactory.cs
  PrioritizationStrategy.cs
  TaskObserver.cs
  Exceptions.cs
  TaskManagementService.cs
  Program.cs
```

**go**

```go
taskmanagement/
  task.go
  task_factory.go
  prioritization_strategy.go
  task_observer.go
  exceptions.go
  task_management_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] lines = {
            "src/main/java/taskmanagement/",
            "  Task.java",
            "  TaskStatus.java",
            "  TaskPriority.java",
            "  TaskFactory.java",
            "  TaskPrioritizationStrategy.java",
            "  HighestPriorityFirstStrategy.java",
            "  TaskObserver.java",
            "  ConsoleTaskObserver.java",
            "  TaskManagementService.java",
            "  exceptions/",
            "    DependencyCycleException.java",
            "    TaskBlockedException.java",
            "    InvalidTaskException.java",
            "  Main.java"
        };
        for (String line : lines) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why check reachability from dependsOnId back to taskId, rather than the other direction? Because the new edge is taskId depends-on dependsOnId; a cycle only forms if dependsOnId can already reach taskId through existing edges, closing the loop.
- Why compute "unblocked" lazily instead of maintaining a live count of incomplete dependencies per task? Lazy computation is simpler to reason about and avoids keeping counters in sync across every dependency mutation, at the cost of a scan on every call.
- How would you extend this to support removing a dependency? Simply remove the id from the dependency set; no cycle check is needed for removal since removing an edge can never create a cycle.

---

## Trade-offs & Alternative Designs

- **DFS reachability check on every addDependency call vs maintaining a topological order incrementally:** the DFS check is simple and correct but costs O(tasks plus edges) per call; an incrementally maintained topological order (as used in some build systems) would make cycle checks faster at the cost of significantly more bookkeeping complexity.
- **Lazy unblocked-check vs eager dependent notification:** lazy keeps completeTask simple (it does not need to know who depends on it), while eager notification could proactively alert dependents the moment they become unblocked, which is more responsive but more complex.
- **Priority-only next-task selection vs multi-factor scoring:** priority alone is easy to reason about and test; a real system might blend in task age, assignee workload, or due dates.

---

## Production Considerations & Best Practices

- Persist tasks and dependency edges in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit task lifecycle events to a message queue so downstream systems (activity feeds, notifications, analytics) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to createTask so retried network requests cannot create duplicate tasks.
- Expose metrics on how often addDependency is rejected for cycles, which can reveal confusing or error-prone areas of a team's workflow.
