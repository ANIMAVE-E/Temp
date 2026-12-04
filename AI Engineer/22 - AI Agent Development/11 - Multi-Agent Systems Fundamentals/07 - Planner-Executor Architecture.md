# Planner-Executor Architecture

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-planner-executor-architecture

Some jobs go wrong because the first step was chosen before anyone looked at the whole job. A planner-executor architecture separates thinking from doing. A planner agent reads the request and writes every step before anything happens. An executor then carries out the steps one at a time with its tools. When a step fails or the facts change the planner is called again to fix the rest of the plan. The plan is visible before any action so it can be checked. The executor can also run on a smaller and cheaper model because its job is narrow.

![A truck order reaches a planner that writes every step first. The plan of five steps goes to an executor that runs one step at a time and the schedule is sent. A failed step sends the executor back to the planner](../images/aad-planner-executor-architecture/overview.png)

*Plan once and then execute. Return to the planner only after a failure.*

This lesson explains how the planner and executor share work and how the design differs from a supervisor. You will also learn how to write plans that code can check. A Python example then plans a coal truck order and replans when a weighbridge is closed.

---

## 1. Understanding Planner-Executor

These words describe the parts of the design.

- **Planner:** The agent that turns a request into an ordered list of steps.
- **Executor:** The agent or code that carries out one step at a time.
- **Plan:** The list of steps with the tool and inputs for each.
- **Dependency:** A step that needs the result of an earlier step.
- **Plan check:** Code that confirms every tool exists and every step comes after the steps it needs.
- **Replanning:** Asking the planner to fix the remaining steps after a failure.

> 💡 **Think of It Like This**
> 
> Think of a contractor in Korba building a house. Before any work starts the architect draws the plan. Foundation first and then the walls and then the roof. The masons and carpenters follow the drawing step by step.
> 
> If the soil turns out soft the masons stop and call the architect. He changes the foundation part of the drawing and work starts again. No mason redesigns the house on his own.
> 
> **The architect is the planner and the masons are the executor. The drawing is the plan. Calling the architect about soft soil is replanning.**

---

## 2. A Real Story: The Trucks at the Mine Gate

Korba is the power capital of Chhattisgarh. Coal from mines like Gevra moves by truck and train to power plants around the district.

### 2.1 The Setup

A coal transport company in Korba used an agent to plan truck trips from the mine to a power plant. Owner Dinesh Jaiswal wanted an order of any size planned in minutes. Developer Priyanka Rathore built one agent that chose and ran one step at a time with no written plan.

### 2.2 What Went Wrong

An order came in for 40 trucks starting on 12 March. The agent booked all 40 trucks and drivers for that one day. Only then did it check the transit passes. The mine issued passes for 25 trucks a day on that route.

Fifteen trucks stood at the mine gate overnight and the company paid waiting charges to their owners. The agent had also used the large model for every small step so the bill for each order was high.

![With no plan the agent books 40 trucks for one day. It then finds the passes cover 25 a day and 15 trucks wait at the mine gate](../images/aad-planner-executor-architecture/no-plan.png)

*The pass limit was known. It was just checked too late.*

### 2.3 Planning First

Priyanka split the agent into a planner and an executor.

> 💡 **Step by Step**
> 
> - The planner writes every step for the order before anything is booked.
> - Code reviews the plan. Passes must be checked before trucks are booked.
> - A small executor model runs each step with its tool.
> - After a failed step the executor stops and the planner rewrites the remaining steps.
> - Orders above 50 trucks show the plan to Dinesh before the executor starts.

---

## 3. How Planner-Executor Works

The work moves in three phases. Most of the time only the first two run.

- **Plan:** The planner reads the request and writes numbered steps with a tool and inputs for each.
- **Check:** Code confirms the tools exist and the order respects every dependency. A person can review costly plans.
- **Execute:** The executor works through the steps in order and records each result.
- **Replan when needed:** A failed step or a surprising result sends the remaining steps back to the planner.

Replanning should change only the steps that have not run. Steps already done stay done. A truck booking should not be repeated because the weighbridge changed.

---

## 4. Planner-Executor and Supervisor Compared

Both designs have one agent in charge of the job. They differ in when the thinking happens. You met plan and execute inside a single agent in the module **Agent Planning and Task Decomposition**. Here the planner and the executor become separate agents. Each has its own prompt and its own model and its own tools. That is what lets the executor run on a cheaper model and lets code check the plan at the hand over point between them.

![Two rows. The supervisor decides then acts one step at a time and uses the big model on every step. The planner and executor plan every step first and then act step by step so the big model is used only to plan](../images/aad-planner-executor-architecture/two-styles.png)

*A supervisor thinks before every step. A planner thinks once and again only on failure.*

| Aspect | Supervisor | Planner-Executor |
|---|---|---|
| When it thinks | Before every step | Once at the start and again on failure |
| Plan visible up front | No | Yes so it can be checked or approved |
| Model for each step | The supervisor's model | Often a smaller executor model |
| Handles surprises | Naturally at every step | Only through replanning |
| Best for | Jobs where each result changes the next step | Jobs whose steps are known in advance |

---

## 5. Writing Plans That Can Be Executed

A plan is only useful if code can read it and check it.

- **Use a fixed format:** Each step has a number and a tool and inputs and the steps it needs.
- **Keep steps small:** One tool call per step makes failures easy to locate.
- **Check before running:** Unknown tools and wrong order should stop the plan before any action.
- **Define replan triggers:** A failed tool call or a result outside the expected range.
- **Approve costly plans:** Show the plan to a person when it books or pays above a limit.

> **Golden Rule**
> 
> Check every plan in code before the first step runs. A wrong order caught in the plan costs nothing.

---

## 6. Plan and Execute in Python

This example plans an order of 40 coal trucks. Code checks the plan and an executor runs each step. When the first weighbridge turns out to be closed the planner replans the remaining steps. The planner is a scripted stand in for an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. The call costs are rough figures for the example.

```python
ORDER = {"trucks": 40, "day": 12, "route": "Gevra mine to the power plant"}
PASSES_PER_DAY = 25
WEIGHBRIDGES = {"W1": "closed for repair", "W2": "open"}
BIG_CALL, SMALL_CALL = 2.0, 0.2
MAX_REPLANS = 1


def llm_plan(order, note=None):
    bridge = "W2" if note == "W1 is closed" else "W1"
    return [
        {"n": 1, "tool": "check_passes", "needs": []},
        {"n": 2, "tool": "split_days", "needs": [1]},
        {"n": 3, "tool": "book_trucks", "needs": [2]},
        {"n": 4, "tool": "book_weighbridge", "arg": bridge, "needs": [3]},
        {"n": 5, "tool": "send_schedule", "needs": [3, 4]},
    ]


def check_passes(state, arg):
    state["passes"] = PASSES_PER_DAY
    return True, f"transit passes allow {PASSES_PER_DAY} trucks a day"


def split_days(state, arg):
    left, day, split = ORDER["trucks"], ORDER["day"], []
    while left:
        n = min(left, state["passes"])
        split.append((day, n))
        left, day = left - n, day + 1
    state["split"] = split
    return True, " and ".join(f"{n} trucks on {d} March" for d, n in split)


def book_trucks(state, arg):
    return True, f"booked {ORDER['trucks']} trucks over {len(state['split'])} days"


def book_weighbridge(state, arg):
    if WEIGHBRIDGES[arg] != "open":
        return False, f"{arg} is {WEIGHBRIDGES[arg]}"
    state["bridge"] = arg
    return True, f"slots booked at weighbridge {arg}"


def send_schedule(state, arg):
    return True, f"schedule sent to drivers with weighbridge {state['bridge']}"


TOOLS = {f.__name__: f for f in [check_passes, split_days, book_trucks, book_weighbridge, send_schedule]}


def check_plan(plan):
    done = set()
    for step in plan:
        if step["tool"] not in TOOLS:
            return f"step {step['n']} uses unknown tool {step['tool']}"
        if not set(step["needs"]) <= done:
            return f"step {step['n']} runs before a step it needs"
        done.add(step["n"])
    return None


state, big, small = {}, 1, 0
plan = llm_plan(ORDER)
print(f"Order: {ORDER['trucks']} trucks from {ORDER['route']} starting {ORDER['day']} March")
print("plan from the planner")
for step in plan:
    print(f"  {step['n']}. {step['tool']}{' ' + step['arg'] if 'arg' in step else ''}")
problem = check_plan(plan)
print(f"plan check: {problem or 'every tool exists and every step runs after the steps it needs'}")
if problem:
    raise SystemExit("plan rejected so nothing was booked")
print()
i, replans = 0, 0
while i < len(plan):
    step = plan[i]
    ok, note = TOOLS[step["tool"]](state, step.get("arg"))
    small += 1
    print(f"  executor step {step['n']}  {'done  ' if ok else 'FAILED'} {note}")
    if not ok:
        if replans == MAX_REPLANS:
            print("  executor   replan limit reached so the order goes to a person")
            break
        plan = plan[:i] + llm_plan(ORDER, note="W1 is closed")[i:]
        big += 1
        replans += 1
        print(f"  planner    replans the rest so step {step['n']} uses {plan[i]['arg']}")
        continue
    i += 1
print()
print(f"planner and executor     {big} big calls and {small} small calls  Rs {big * BIG_CALL + small * SMALL_CALL:.2f}")
print(f"big model on every step  {small + 1} big calls                  Rs {(small + 1) * BIG_CALL:.2f}")
```

### 6.2 What You Will See

Save the file as coal_planner.py and run `python coal_planner.py`.

```text
Order: 40 trucks from Gevra mine to the power plant starting 12 March
plan from the planner
  1. check_passes
  2. split_days
  3. book_trucks
  4. book_weighbridge W1
  5. send_schedule
plan check: every tool exists and every step runs after the steps it needs

  executor step 1  done   transit passes allow 25 trucks a day
  executor step 2  done   25 trucks on 12 March and 15 trucks on 13 March
  executor step 3  done   booked 40 trucks over 2 days
  executor step 4  FAILED W1 is closed for repair
  planner    replans the rest so step 4 uses W2
  executor step 4  done   slots booked at weighbridge W2
  executor step 5  done   schedule sent to drivers with weighbridge W2

planner and executor     2 big calls and 6 small calls  Rs 5.20
big model on every step  7 big calls                  Rs 14.00
```

### 6.3 How the Code Works

1. **llm_plan.** The stand in planner. It returns five steps and picks the second weighbridge when told the first is closed.
2. **TOOLS.** One function for each step. Each returns whether it worked and a note.
3. **check_plan.** Finds an unknown tool or a step that comes before one it needs. If it finds a problem the run stops before any booking.
4. **The executor loop.** Runs each step. On a failure it keeps the steps already done and takes the rest from a new plan. MAX_REPLANS stops it from replanning forever when every option fails.
5. **The cost lines.** Compare two big calls and six small calls against a big call on every step.

Look at the second executor step. The passes were checked first so the trucks were split over two days before any booking. When step four failed only that step and the one after it came from the new plan.

### 6.4 Try These Changes Yourself

1. Swap steps 1 and 3 in llm_plan and see the plan check stop the run.
2. Set PASSES_PER_DAY to 10 and see how many days the order needs.
3. Close both weighbridges and see the replan limit hand the order to a person.

---

## 7. Common Mistakes

These mistakes undo the main benefit of planning first.

### 7.1 Mistakes Teams Make

- Writing plans in free text that code cannot check.
- Running a plan without checking tools and order first.
- Replanning from scratch and repeating steps already done.
- Using the planner's large model for every executor step.
- Never replanning and pushing on after a failed step.
- Using this design for jobs where every result changes the next step.

> **Golden Rule**
> 
> Keep finished steps when you replan. Only the steps that have not run should change.

---

## 8. Interview Questions

These questions check whether you can apply this design.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the planner do? | Writes every step with tools and inputs before any action. |
| What does the executor do? | Carries out the steps in order and reports each result. |
| Why can the executor use a smaller model? | Its job is narrow because the thinking is already in the plan. |
| When does replanning happen? | When a step fails or a result is outside what was expected. |
| How is it different from a supervisor? | It thinks once up front instead of before every step. |
| When is it a poor fit? | When each step's result changes what should happen next. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The planner writes every step before any action.
- Code confirms the plan's tools and order.
- A smaller executor runs the steps one at a time.
- A failure sends only the remaining steps back to the planner.
- Use it when the steps are mostly known in advance.

### 9.2 What Comes Next

Large systems may need planners and supervisors under other supervisors. The next lesson **Hierarchical Multi-Agent Systems** shows how to build teams in layers.

