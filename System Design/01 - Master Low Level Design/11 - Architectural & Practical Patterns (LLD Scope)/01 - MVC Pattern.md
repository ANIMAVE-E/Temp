# MVC Pattern

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/mvc-pattern

Open any beginner project and you will usually find one giant file doing everything: reading form input, checking a password, updating the database, and building the HTML response, all in the same function. It works, until you need to change how a page looks without touching the business rules, or reuse the same logic for a mobile app. **MVC** is the pattern that untangles exactly that mess.

---

## 1. Introduction & Why It Matters

Most beginner projects start with everything jammed into one place: the code that talks to the database, the code that decides what happens when a button is clicked, and the code that draws the screen all live side by side in the same method. That works fine for a toy app, but it falls apart the moment two people need to touch the same feature, or you need to swap the interface without touching the business rules underneath it.

**MVC (Model View Controller)** fixes this by splitting an application into three roles with exactly one job each: the **Model** owns the data and the rules around it, the **View** is responsible only for presenting that data to the user, and the **Controller** sits in between, taking user input and deciding what the Model and the View should do next. Once you notice this split, you start seeing it everywhere, from web frameworks to mobile apps to game engines.

---

## 2. Real-Life Analogy

![Restaurant analogy for MVC: waiter as Controller, kitchen as Model, plated dish as View](../images/mvc-pattern/1784889648612-165365901.png)

Think of a restaurant. You do not walk into the kitchen and cook your own food, and you do not hand the chef instructions directly either. You tell the **waiter** what you want, the waiter relays that order to the **kitchen**, and once the food is ready, the waiter brings back a **plated dish** for you to enjoy. You never see the raw ingredients or the cooking process, only the polished presentation. Map that onto MVC: the **kitchen is the Model** (the actual data and logic, the raw ingredients and the cooking rules), the **plated dish is the View** (the formatted presentation the customer actually sees), and the **waiter is the Controller** (the messenger who takes your request to the kitchen and brings the result back).

![Car dashboard analogy for MVC: pedals and steering as Controller, engine as Model, dashboard as View](../images/mvc-pattern/1784889650480-653268071.png)

A car dashboard tells the same story from a different angle. When you press the accelerator or turn the wheel, you are not touching the engine directly, your input passes through **pedals and steering linkages that translate it into a command**. The **engine and its sensors** hold the real state, current speed, fuel level, temperature. The **dashboard gauges** then display that state back to you in a readable form. You never read the engine internals directly, you read the speedometer. That is the same three way split: pedals and steering as the **Controller**, the engine and its sensors as the **Model**, and the dashboard as the **View**.

---

## 3. Problem It Solves & Definition

Without a clear pattern, most codebases fall into one of two traps: cramming everything into the Controller (a giant method that queries the database, validates input, and formats HTML all at once), or letting the View reach straight into the database. Both make the code brittle, touching the database schema breaks the HTML, and touching the HTML risks breaking the business rules. MVC solves this by drawing a firm boundary around each responsibility, so a change in one layer does not ripple through the others.

> **Definition**
> 
> MVC (Model View Controller) is an architectural pattern that separates an application into three interconnected parts: the Model, which holds the data and the business rules, the View, which presents that data to the user, and the Controller, which receives user input, updates the Model, and selects the View to render the result.

---

## 4. Key Terminology

- **Model:** the part of the app that owns the actual data and the business rules around it, with zero knowledge of how, or whether, that data gets displayed.
- **View:** the part responsible only for presenting data to the user, it receives data and renders it, it never changes that data.
- **Controller:** the messenger that receives user input, decides what the Model should do, and which View should show the result.
- **Separation of Concerns:** the broader principle MVC is one concrete application of, keeping unrelated responsibilities in separate, independently changeable pieces.
- **Front Controller:** a single entry point Controller, like Spring MVC DispatcherServlet, that every incoming request passes through before being routed further.
- **Passive Model:** a Model that only exposes data and waits to be asked, common in web MVC where each request is short lived.
- **Active Model:** a Model that actively notifies its Views when its data changes, common in long lived desktop and GUI applications.

---

## 5. Visual Diagram

![MVC structure diagram showing how User, View, Controller and Model connect](../images/mvc-pattern/1784889652047-513762243.png)

Follow the arrows and you get the full loop: the user acts on the View, the View forwards that action to the Controller, the Controller updates the Model, the Model reports its new state back, and the Controller hands that state to the View to render for the user again. Nowhere in this loop does the View touch the Model directly, or the Model touch the View.

---

## 6. Syntax & Code Example

There is no special keyword for MVC the way there is for interfaces or enums, it is a way of organizing plain classes. In practice you will see three kinds of classes: a Model class that only holds fields and the rules around them, a View class whose methods take data and print or format it and nothing else, and a Controller class whose methods take input, call methods on the Model, then call methods on the View. The Controller is the only class allowed to know about both the Model and the View at once.

- **Model:** plain fields plus getters and simple rule methods, no formatting logic and no direct printing.
- **View:** one or more render style methods that accept data and produce output, they never modify that data.
- **Controller:** one method per user action, each method updates the Model then calls the View to show the result.

**java**

```java
import java.util.ArrayList;
import java.util.List;

// controlled entry point that wires Model, View and Controller together
public class Main {
    public static void main(String[] args) {
        TaskModel model = new TaskModel();
        TaskView view = new TaskView();
        TaskController controller = new TaskController(model, view);

        controller.createTask("Write the MVC topic doc");
        controller.createTask("Review the pull request");
    }
}

// Model: plain data, no formatting logic and no printing here at all
class Task {
    private String title;
    private boolean done;

    public Task(String title) {
        this.title = title;
        this.done = false;
    }

    public String getTitle() {
        return title;
    }

    public boolean isDone() {
        return done;
    }

    public void markDone() {
        this.done = true;
    }
}

// Model: owns the collection and the one rule that matters here, adding a task
class TaskModel {
    private final List<Task> tasks = new ArrayList<>();

    public Task addTask(String title) {
        Task task = new Task(title);
        tasks.add(task);
        return task;
    }

    public List<Task> getTasks() {
        return tasks;
    }
}

// View: only knows how to format and print, never touches storage directly
class TaskView {
    public void renderTaskList(List<Task> tasks) {
        System.out.println("Task Board");
        for (Task task : tasks) {
            String status = task.isDone() ? "done" : "pending";
            System.out.println("- " + task.getTitle() + " [" + status + "]");
        }
    }

    public void renderConfirmation(String title) {
        System.out.println("Created task: " + title);
    }
}

// Controller: the only class allowed to know about both the Model and the View
class TaskController {
    private final TaskModel model;
    private final TaskView view;

    public TaskController(TaskModel model, TaskView view) {
        this.model = model;
        this.view = view;
    }

    // handles a create task request end to end
    public void createTask(String title) {
        model.addTask(title);           // step 1: update the Model
        view.renderConfirmation(title); // step 2: ask the View to render
        view.renderTaskList(model.getTasks());
    }
}

```

**python**

```python
# Model: plain data, no formatting logic and no printing here at all
class Task:
    def __init__(self, title):
        self.title = title
        self.done = False

    def mark_done(self):
        self.done = True


# Model: owns the collection and the one rule that matters here, adding a task
class TaskModel:
    def __init__(self):
        self.tasks = []

    def add_task(self, title):
        task = Task(title)
        self.tasks.append(task)
        return task

    def get_tasks(self):
        return self.tasks


# View: only knows how to format and print, never touches storage directly
class TaskView:
    def render_task_list(self, tasks):
        print("Task Board")
        for task in tasks:
            status = "done" if task.done else "pending"
            print(f"- {task.title} [{status}]")

    def render_confirmation(self, title):
        print(f"Created task: {title}")


# Controller: the only class allowed to know about both the Model and the View
class TaskController:
    def __init__(self, model, view):
        self.model = model
        self.view = view

    # handles a create task request end to end
    def create_task(self, title):
        self.model.add_task(title)            # step 1: update the Model
        self.view.render_confirmation(title)   # step 2: ask the View to render
        self.view.render_task_list(self.model.get_tasks())


# controlled entry point that wires Model, View and Controller together
if __name__ == "__main__":
    model = TaskModel()
    view = TaskView()
    controller = TaskController(model, view)

    controller.create_task("Write the MVC topic doc")
    controller.create_task("Review the pull request")

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// Model: plain data, no formatting logic and no printing here at all
class Task {
public:
    string title;
    bool done;

    Task(string t) : title(t), done(false) {}

    void markDone() {
        done = true;
    }
};

// Model: owns the collection and the one rule that matters here, adding a task
class TaskModel {
public:
    vector<Task> tasks;

    Task& addTask(string title) {
        tasks.push_back(Task(title));
        return tasks.back();
    }

    vector<Task>& getTasks() {
        return tasks;
    }
};

// View: only knows how to format and print, never touches storage directly
class TaskView {
public:
    void renderTaskList(vector<Task>& tasks) {
        cout << "Task Board" << endl;
        for (Task& task : tasks) {
            string status = task.done ? "done" : "pending";
            cout << "- " << task.title << " [" << status << "]" << endl;
        }
    }

    void renderConfirmation(string title) {
        cout << "Created task: " << title << endl;
    }
};

// Controller: the only class allowed to know about both the Model and the View
class TaskController {
public:
    TaskModel& model;
    TaskView& view;

    TaskController(TaskModel& m, TaskView& v) : model(m), view(v) {}

    // handles a create task request end to end
    void createTask(string title) {
        model.addTask(title);           // step 1: update the Model
        view.renderConfirmation(title); // step 2: ask the View to render
        view.renderTaskList(model.getTasks());
    }
};

// controlled entry point that wires Model, View and Controller together
int main() {
    TaskModel model;
    TaskView view;
    TaskController controller(model, view);

    controller.createTask("Write the MVC topic doc");
    controller.createTask("Review the pull request");

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Task
{
    private string title;
    private bool done;

    public Task(string title)
    {
        this.title = title;
        this.done = false;
    }

    public string GetTitle()
    {
        return title;
    }

    public bool IsDone()
    {
        return done;
    }

    public void MarkDone()
    {
        this.done = true;
    }
}

class TaskModel
{
    private readonly List<Task> tasks = new List<Task>();

    public Task AddTask(string title)
    {
        Task task = new Task(title);
        tasks.Add(task);
        return task;
    }

    public List<Task> GetTasks()
    {
        return tasks;
    }
}

class TaskView
{
    public void RenderTaskList(List<Task> tasks)
    {
        Console.WriteLine("Task Board");
        foreach (Task task in tasks)
        {
            string status = task.IsDone() ? "done" : "pending";
            Console.WriteLine("- " + task.GetTitle() + " [" + status + "]");
        }
    }

    public void RenderConfirmation(string title)
    {
        Console.WriteLine("Created task: " + title);
    }
}

class TaskController
{
    private readonly TaskModel model;
    private readonly TaskView view;

    public TaskController(TaskModel model, TaskView view)
    {
        this.model = model;
        this.view = view;
    }

    public void CreateTask(string title)
    {
        model.AddTask(title);
        view.RenderConfirmation(title);
        view.RenderTaskList(model.GetTasks());
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        TaskModel model = new TaskModel();
        TaskView view = new TaskView();
        TaskController controller = new TaskController(model, view);

        controller.CreateTask("Write the MVC topic doc");
        controller.CreateTask("Review the pull request");
    }
}

```

**go**

```go
package main

import "fmt"

type Task struct {
	title string
	done  bool
}

func NewTask(title string) *Task {
	return &Task{title: title, done: false}
}

func (t *Task) GetTitle() string {
	return t.title
}

func (t *Task) IsDone() bool {
	return t.done
}

func (t *Task) MarkDone() {
	t.done = true
}

type TaskModel struct {
	tasks []*Task
}

func NewTaskModel() *TaskModel {
	return &TaskModel{tasks: []*Task{}}
}

func (m *TaskModel) AddTask(title string) *Task {
	task := NewTask(title)
	m.tasks = append(m.tasks, task)
	return task
}

func (m *TaskModel) GetTasks() []*Task {
	return m.tasks
}

type TaskView struct{}

func (v *TaskView) RenderTaskList(tasks []*Task) {
	fmt.Println("Task Board")
	for _, task := range tasks {
		status := "pending"
		if task.IsDone() {
			status = "done"
		}
		fmt.Println("- " + task.GetTitle() + " [" + status + "]")
	}
}

func (v *TaskView) RenderConfirmation(title string) {
	fmt.Println("Created task: " + title)
}

type TaskController struct {
	model *TaskModel
	view  *TaskView
}

func NewTaskController(model *TaskModel, view *TaskView) *TaskController {
	return &TaskController{model: model, view: view}
}

func (c *TaskController) CreateTask(title string) {
	c.model.AddTask(title)
	c.view.RenderConfirmation(title)
	c.view.RenderTaskList(c.model.GetTasks())
}

func main() {
	model := NewTaskModel()
	view := &TaskView{}
	controller := NewTaskController(model, view)

	controller.CreateTask("Write the MVC topic doc")
	controller.CreateTask("Review the pull request")
}

```

---

## 7. Code Breakdown

- **Task** holds only a title and a done flag, no printing and no persistence logic. That is the Model at its smallest.
- **TaskModel** owns the collection and the one rule that matters here, how a task gets added. Nothing about console output lives here.
- **TaskView** never touches the tasks list on its own, it only receives data it is handed and turns it into readable text.
- **TaskController** is the only class that knows about both TaskModel and TaskView, everything else stays completely decoupled.
- **createTask** shows the whole request flow in three lines: update the Model, then ask the View to render, nothing more.
- Because **Main** only talks to the Controller, swapping TaskView for a JSON API response would not touch Task or TaskModel at all.

---

## 8. Dry Run & Request Flow

![Request flow diagram for creating a task through Controller, Model and View](../images/mvc-pattern/1784889653590-610293951.png)

This is exactly what happens inside createTask: user input arrives at the Controller, the Controller updates the Model, then the Controller hands the result to the View to display. Nothing skips a step, and nothing goes directly from input to the View.

![Diagram showing the Controller as the only mediator between Model and View](../images/mvc-pattern/1784889655032-332649146.png)

Notice something the diagram makes obvious: there is no arrow directly between Model and View anywhere. The Controller is the only class that ever touches both, which is the whole point of the pattern. Walk through the actual method calls step by step, using controller.createTask for the second task in the example above:

| Step | Call | What Happens |
|---|---|---|
| 1 | controller.createTask(title) | Controller receives the create task request, this is the single entry point the outside world touches. |
| 2 | model.addTask(title) | Controller asks the Model to build a new Task and store it, the Model now owns the updated state. |
| 3 | view.renderConfirmation(title) | Controller asks the View to print a short confirmation, the View never touched the tasks list itself. |
| 4 | model.getTasks() | Controller pulls the current list back out of the Model so it can hand it to the View. |
| 5 | view.renderTaskList(tasks) | View formats and prints every task, still without knowing how tasks are stored or created. |
| 6 | control returns to caller | Model and View never spoke to each other directly at any point in the whole flow. |

---

## 9. Behind the Scenes (Passive vs Active Model)

![Web request lifecycle diagram showing router, controller, model and view for one HTTP request](../images/mvc-pattern/1784889656479-743431266.png)

Most web frameworks, Spring MVC, Ruby on Rails, ASP.NET MVC, run this exact cycle on every single request: a fresh Controller instance is created, it talks to the Model, hands data to the View, and then the whole request is thrown away. This stateless cycle is sometimes called the passive model version of MVC.

---

### 9.1 Passive Model in Web MVC

In a passive model, the Model never knows the Controller or the View exist, it just exposes data and methods. Nobody is watching it for changes, the Controller has to explicitly pull data out and hand it to the View after every action. This fits the web perfectly because each HTTP request is already a fresh, short lived cycle with nothing left to watch between requests.

---

### 9.2 Active Model in Desktop and GUI MVC

The original MVC, built for desktop interfaces in the 1970s, used an active model instead. The Model keeps a list of Views watching it, the Observer pattern, and whenever its data changes, it pushes a notification out to every registered View, which then redraws itself without the Controller lifting a finger. That works well when a screen stays open a long time and needs to reflect state changes that were not triggered by that screen at all.

---

## 10. Real-World Use Cases & Industry Examples

![Diagram showing MVC applied across e-commerce, banking, social media and gaming domains](../images/mvc-pattern/1784889657921-894707090.png)

- **E-commerce:** product Models hold price and inventory, Views render the storefront grid or the checkout page, Controllers handle add to cart and checkout actions.
- **Banking:** account Models enforce balance and overdraft rules, Views render statements and dashboards, Controllers process transfers and withdrawals.
- **Social Media:** post and comment Models hold the actual data, Views render the feed or a single thread, Controllers handle likes, replies and new posts.
- **Gaming:** game state Models track score and player position, Views render the heads up display and the scene, Controllers translate key presses and clicks into game actions.

Beyond individual apps, entire frameworks are built around this exact split, one of the most well known being Spring MVC on the Java backend.

![Spring MVC DispatcherServlet request flow diagram](../images/mvc-pattern/1784889659402-493590253.png)

A request lands on Spring DispatcherServlet, a single front controller that every request passes through first. It consults a handler mapping to find the right Controller method, that method updates or reads the Model, and a view resolver picks the right template to render the response. Ruby on Rails and ASP.NET MVC follow the same shape under different names, which is why learning MVC once transfers almost directly across languages and frameworks.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| You can change how the app looks (View) without touching the business rules (Model). | For genuinely tiny apps, splitting into three layers can feel like pure overhead. |
| Multiple Views, a web page, a mobile screen, an API response, can reuse the same Model and Controller logic. | Controllers can quietly grow into god objects if every new feature just adds another method there. |
| The Model can be tested in isolation, since it does not depend on any UI at all. | Keeping the boundaries clean takes discipline, nothing stops a rushed developer from putting a query inside a View. |
| Clear ownership makes it easier for separate people or teams to work on the same feature at once. | Coordinating three files instead of one adds a small amount of navigation overhead for very simple features. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Putting formatting or presentation logic inside the Model, breaking its independence from the UI.
- Letting the View query the database or call business logic directly, skipping the Controller entirely.
- Turning the Controller into a dumping ground for validation, formatting and business rules that really belong in the Model.
- Assuming MVC requires a specific framework, it is a plain organizing idea that works even in a single small project if you keep the roles separate mentally.

### 12.2 Best Practices

- Keep the Model completely unaware that a View or Controller even exists.
- Give the Controller thin methods, one per user action, that mostly just call into the Model and the View.
- Push validation and business rules into the Model, or a service the Model uses, not the Controller.
- Let one Model support multiple Views, a web page, an API response, a mobile screen, instead of duplicating logic per View.

---

## 13. Key Takeaways & Cheat Sheet

- MVC splits an app into three roles: Model (data and rules), View (presentation), Controller (the traffic control between the two).
- The Controller is the only class allowed to know about both the Model and the View at once.
- Model and View never talk to each other directly, everything routes through the Controller.
- Web frameworks like Spring MVC, Ruby on Rails and ASP.NET MVC all implement some version of this same three way split.
- The goal is not the three specific class names, it is keeping data, presentation and control flow independently changeable.

| Role | Responsibility |
|---|---|
| Model | Owns data and business rules, no UI knowledge at all. |
| View | Formats and displays data, no business logic of its own. |
| Controller | Receives input, updates the Model, tells the View to render. |

> **Interview tip**
> 
> If asked to explain MVC in one sentence, say: the Model owns the data, the View only presents it, and the Controller is the sole path between user input and both of them, and Model and View should never talk to each other directly.
