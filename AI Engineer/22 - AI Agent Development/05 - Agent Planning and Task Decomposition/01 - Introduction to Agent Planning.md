# Introduction to Agent Planning

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agent-planning

Ask a person to arrange a family function and they will not start with whatever was mentioned first. They think about what has to happen before what and then begin. An agent that skips this thinking calls tools in a poor order. It wastes calls and sometimes does real damage such as sending a message before the details are fixed. Planning is the habit of working out the steps and their order before acting.

![A goal goes to the planner which writes the steps. The executor runs each step and then checks whether the goal is met. If yes the agent is done. If not or if something surprising happened it goes back to the planner](../images/aad-introduction-to-agent-planning/overview.png)

*The planner decides what to do and the executor does it. Surprises send the agent back to planning.*

This lesson explains what planning means for an agent and when it is worth doing. You will compare an agent that acts in the order it was told with one that plans first. The later lessons in **Agent Planning and Task Decomposition** build each part of a planner in detail.

---

## 1. Understanding Agent Planning

A few words come up again and again in planning. Here is what each one means.

- **Goal:** The state the user wants at the end. Such as a mock test that is fully arranged.
- **Plan:** A written list of steps that should reach the goal along with the order they must follow.
- **Step:** One piece of work the agent can finish. Often a single tool call.
- **Dependency:** A rule that one step must finish before another can start.
- **Done check:** A way to tell that a step or the whole goal really finished.
- **Executor:** The part that runs the steps of the plan and records what happened.

> 💡 **Think of It Like This**
> 
> Think of a family in Gwalior cooking for a puja with forty guests. Nobody cooks in the order the dishes are listed on the menu. The chana is soaked the night before. Dal goes on first because it takes longest. Puris are fried last so they stay hot.
> 
> Someone in the kitchen has this order in their head before the first stove is lit. When the gas runs out halfway they change the order and carry on.
> 
> **The menu is the goal. That order in one person's head is the plan. Cooking is execution. Changing the order when the gas runs out is replanning.**

---

## 2. A Real Story: The Mock Test Day

Coaching institutes run mock tests almost every week. Each one needs many small jobs done in the right order.

### 2.1 The Setup

Ritu manages operations at a coaching institute in Gwalior that prepares students for engineering entrance exams. Every month about 300 students sit a full length mock test on a Sunday. Ritu gives the agent one message. Message the students and publish the seating and print the papers and assign invigilators and book the hall and fix the date.

### 2.2 What Went Wrong

The first agent took the jobs in the order they appeared in Ritu's message. It tried to message the students before any hall or date existed. Seating was attempted for a hall nobody had booked. Four of its tool calls failed and had to be run again. In an earlier version that sent messages anyway the students got three messages for one test with a different hall in each.

### 2.3 Plan First

The team changed the agent so it writes a plan before it touches a tool. The plan lists six steps. Each step says which earlier steps it waits for and how to tell it is done. The hall and the date come first because almost everything else depends on them.

![Comparison of an agent that acted in the order the jobs were mentioned and messaged students before booking a hall against an agent that planned six steps first and ran them in order with no failures](../images/aad-introduction-to-agent-planning/mock-test-compare.png)

*Same tools on both sides. Writing the plan first was the only change.*

> 💡 **Step by Step**
> 
> - The agent reads the goal and the list of jobs.
> - It notes what each job needs. Messaging students needs a hall and a date. Seating needs the hall and the students to be told.
> - It writes the plan with the hall and the date at the top.
> - The hall is booked and the date is fixed.
> - It assigns invigilators and prints the papers and messages the students.
> - It publishes the seating last and checks that every part of the goal now exists.

---

## 3. Reacting Versus Planning

There are two broad ways for an agent to work through a task. Both are useful and most real agents mix them.

The reacting style is often called ReAct. The name comes from a 2022 research paper where the model writes a short thought then picks one action then reads the result and repeats. You built this kind of loop in **Implementing the Agent Loop** and ReAct gets its own lesson in the next module. Planning first is the idea behind patterns such as Plan-and-Solve and the **Plan-and-Execute Architecture** lesson later in this module.

| Point | Reacting Step by Step | Planning First |
|---|---|---|
| How it decides | Picks the next action from what it sees right now | Works out the whole path before acting |
| Best for | Short tasks and situations that keep changing | Longer tasks where the order matters |
| Main risk | Wrong order and wasted or harmful calls | The plan goes stale when the world changes |
| Model calls | One per action | One to plan and then fewer while running |
| Easy to review? | Hard because nothing is written ahead | Easy because the plan can be read and approved |

The usual mix is to plan first and then react inside each step. When a step surprises the agent it goes back and repairs the plan. Later lessons cover this repair work in **Dynamic Planning** and **Replanning After Failures**.

> **Golden Rule**
> 
> Plan when the order of steps matters. React when the next step depends on something you cannot know yet.

---

## 4. What a Plan Contains

A plan is not just a list of tasks. It carries enough detail for the executor to run it without guessing.

| Part | What It Says | Mock Test Example |
|---|---|---|
| Goal | What must be true at the end | Hall and date and papers and invigilators and seating all ready |
| Steps | The pieces of work | Book hall and fix date and four more |
| Order | Which steps wait for which | Seating waits for the hall and the student message |
| Done check | How to confirm each step finished | A hall booking ID exists |
| Tool | What runs the step | `book_hall` for step 1 |

Drawn as a picture the order becomes a small graph. Steps with no arrows coming in can start at once.

![The mock test plan as a graph. The hall booking and date steps have no arrows coming in. Assign invigilators and message students wait for both. Print papers waits for the date. Publish seating waits for the hall and the student message](../images/aad-introduction-to-agent-planning/mock-test-plan.png)

*Book hall and fix date start the plan. Seating comes last because it waits for two other steps.*

**Task Dependency Management** shows how an agent reads a graph like this and runs independent steps together.

---

## 5. When an Agent Should Plan

Planning costs time and model calls. For a one step question it only slows the agent down.

![Decision for a new task. With two steps or fewer just act step by step. With more steps where the order does not matter also act step by step. When the order matters plan first and then act](../images/aad-introduction-to-agent-planning/when-to-plan.png)

*Plan when a task has several steps and the sequence matters.*

Checking a PNR status needs no plan. Arranging a mock test needs one. So does moving a customer to a new broadband plan or closing a shop's accounts for the month. A simple test is to ask whether doing the steps in the wrong order would waste work or cause harm. If yes then plan.

---

## 6. Build a Simple Planner in Python

This example runs the mock test jobs twice. The first agent works in the order the jobs were mentioned. The second writes a plan from what each tool needs and then runs it.

In a real agent the model writes the plan. You give it the goal and the tool list and ask for the steps as JSON with fields such as tool and after and done_when. Here a small function builds the plan from what each tool needs and gives. That keeps the idea visible without an API key. The executor and the checks stay the same either way.

### 6.1 The Full Code

```python
from dataclasses import dataclass, field

TOOLS = {
    "book_hall": {"needs": [], "gives": "hall"},
    "fix_date": {"needs": [], "gives": "date"},
    "assign_invigilators": {"needs": ["hall", "date"], "gives": "invigilators"},
    "print_papers": {"needs": ["date"], "gives": "papers"},
    "message_students": {"needs": ["hall", "date"], "gives": "students_told"},
    "publish_seating": {"needs": ["hall", "students_told"], "gives": "seating"},
}
GOAL = ["hall", "date", "invigilators", "papers", "students_told", "seating"]


def run_tool(name, have):
    missing = [n for n in TOOLS[name]["needs"] if n not in have]
    if missing:
        return False, "needs " + " and ".join(missing)
    have.add(TOOLS[name]["gives"])
    return True, "gave " + TOOLS[name]["gives"]


def reactive_agent(request_order):
    have, calls, log = set(), 0, []
    pending = list(request_order)
    while pending and calls < 20:
        name = pending.pop(0)
        calls += 1
        ok, info = run_tool(name, have)
        log.append(f"  call {calls}: {name} -> {'ok' if ok else 'FAILED'} ({info})")
        if not ok:
            pending.append(name)
    return calls, log, all(g in have for g in GOAL)


@dataclass
class Step:
    number: int
    tool: str
    after: list = field(default_factory=list)
    done_when: str = ""


def make_plan():
    givers = {spec["gives"]: name for name, spec in TOOLS.items()}
    order, placed = [], set()
    while len(order) < len(TOOLS):
        placed_this_round = False
        for name, spec in TOOLS.items():
            if name not in placed and all(givers[n] in placed for n in spec["needs"]):
                order.append(name)
                placed.add(name)
                placed_this_round = True
        if not placed_this_round:
            raise ValueError("no valid order: some tools wait on each other")
    number_of = {name: i + 1 for i, name in enumerate(order)}
    return [Step(number_of[name], name, [number_of[givers[n]] for n in TOOLS[name]["needs"]], TOOLS[name]["gives"] + " exists")
            for name in order]


def planning_agent():
    plan = make_plan()
    have, calls, log = set(), 0, []
    for step in plan:
        calls += 1
        ok, info = run_tool(step.tool, have)
        log.append(f"  call {calls}: {step.tool} -> {'ok' if ok else 'FAILED'} ({info})")
    return plan, calls, log, all(g in have for g in GOAL)


order_from_message = ["message_students", "publish_seating", "print_papers", "assign_invigilators", "book_hall", "fix_date"]

calls, log, done = reactive_agent(order_from_message)
print("Reactive agent works in the order the tasks were mentioned")
print("\n".join(log))
print(f"  goal met: {done} after {calls} tool calls\n")

plan, calls, log, done = planning_agent()
print("Planning agent writes the plan first")
for step in plan:
    after = ", ".join(str(n) for n in step.after) or "nothing"
    print(f"  step {step.number}: {step.tool:<20} after {after:<8} done when {step.done_when}")
print("Then runs it")
print("\n".join(log))
print(f"  goal met: {done} after {calls} tool calls")
```

### 6.2 What You Will See

Save the file as `mock_test_planner.py` and run `python mock_test_planner.py`.

```text
Reactive agent works in the order the tasks were mentioned
  call 1: message_students -> FAILED (needs hall and date)
  call 2: publish_seating -> FAILED (needs hall and students_told)
  call 3: print_papers -> FAILED (needs date)
  call 4: assign_invigilators -> FAILED (needs hall and date)
  call 5: book_hall -> ok (gave hall)
  call 6: fix_date -> ok (gave date)
  call 7: message_students -> ok (gave students_told)
  call 8: publish_seating -> ok (gave seating)
  call 9: print_papers -> ok (gave papers)
  call 10: assign_invigilators -> ok (gave invigilators)
  goal met: True after 10 tool calls

Planning agent writes the plan first
  step 1: book_hall            after nothing  done when hall exists
  step 2: fix_date             after nothing  done when date exists
  step 3: assign_invigilators  after 1, 2     done when invigilators exists
  step 4: print_papers         after 2        done when papers exists
  step 5: message_students     after 1, 2     done when students_told exists
  step 6: publish_seating      after 1, 5     done when seating exists
Then runs it
  call 1: book_hall -> ok (gave hall)
  call 2: fix_date -> ok (gave date)
  call 3: assign_invigilators -> ok (gave invigilators)
  call 4: print_papers -> ok (gave papers)
  call 5: message_students -> ok (gave students_told)
  call 6: publish_seating -> ok (gave seating)
  goal met: True after 6 tool calls
```

### 6.3 How the Code Works

1. **TOOLS.** Each tool lists what it needs and what it gives. Messaging students needs a hall and a date and gives students_told.
2. **run_tool.** Fails with a clear reason when something the tool needs is missing.
3. **reactive_agent.** Takes the jobs in the order given and pushes any failed job to the back of the queue.
4. **make_plan.** Places a tool only after every tool that gives its needs is already placed. Each step also records the steps it must wait on. If a full pass places nothing the tools wait on each other and it raises an error instead of looping forever.
5. **planning_agent.** Prints the plan and then runs the steps in order with no failures.

### 6.4 Try These Changes Yourself

1. Add a `book_buses` tool that needs the date and see where the planner places it.
2. Shuffle `order_from_message` and count the reactive agent's calls each time.
3. Make `print_papers` also need invigilators and check the new plan order.

---

## 7. Common Mistakes

Most planning problems come from skipping the plan or from trusting it too much.

### 7.1 Mistakes Teams Make

- Running jobs in the order the user happened to mention them.
- Writing a plan with no order so the executor still guesses.
- Giving steps no done check so nobody knows whether they finished.
- Planning even one step questions and making simple replies slow.
- Sticking to the plan after something has clearly changed.
- Running a model written plan without checking it first. A plan can name a tool that does not exist or wait on a step that is not in the plan.

> **Golden Rule**
> 
> Every step in a plan needs a clear done check. A step you cannot check is a step you cannot trust.

---

## 8. Interview Questions

Planning questions test whether you know when an agent should think ahead and what it should write down.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is planning in an AI agent? | Deciding what to do and in what sequence before taking any action. |
| How is planning different from reacting? | Reacting picks one action at a time. Planning decides the path first. |
| What does a good plan contain? | A goal and the steps with their sequence and a done check for each one. |
| When should an agent skip planning? | When the task is one or two steps or the order does not matter. |
| Why do most agents mix both? | Plans give order and reacting handles surprises inside each step. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Planning means deciding the steps and their sequence before any tool is called.
- Acting in the order a task was described wastes calls and can cause harm.
- A plan has a goal and steps and an order and done checks.
- Plan when a task has many steps that must happen in a fixed sequence.
- React inside steps and repair the plan when something surprises the agent.

### 9.2 What Comes Next

A plan starts from a goal. In the next lesson **Goal-Oriented Planning** you will see how an agent works backwards from the goal to find the steps it needs.

