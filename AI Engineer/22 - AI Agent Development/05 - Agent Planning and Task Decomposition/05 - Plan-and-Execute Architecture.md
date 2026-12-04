# Plan-and-Execute Architecture

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-plan-and-execute-architecture

An agent that works one step at a time asks its model what to do before every single action. That works for short tasks. For long tasks it gets expensive because the big model is called again and again with an ever longer history. It also loses track because the original goal gets buried under pages of tool results. Plan and execute splits the work. One part writes the plan. Another part carries out the steps. A third part steps in only when a result changes things.

![Plan and execute architecture. The planner on a big model reads the goal and writes the steps. The executor runs one step at a time. After each step the replanner checks the result. It can continue to the next step or send the agent back to the planner to change the plan or finish and hand over to the writer who gives the answer](../images/aad-plan-and-execute-architecture/overview.png)

*The big model plans and judges. The executor does the routine work.*

In this lesson you will see how the three roles fit together and why this design is cheaper and steadier on long tasks. You will run a version that adds steps when a result surprises it and compare its cost with the older design.

---

## 1. Understanding Plan-and-Execute

The design has a few clear parts. Each one has a single job.

- **Planner:** A strong model that reads the goal and writes the full list of steps once.
- **Executor:** Runs one step at a time. It can be a small model or plain code because each step is narrow.
- **Replanner:** Looks at results and decides whether to continue or change the remaining steps or stop early.
- **Plan state:** The steps still to run and the steps already done with their results.
- **Writer:** Turns all the results into the final answer for the user.

> 💡 **Think of It Like This**
> 
> Think of a chartered accountant firm in Jabalpur doing a yearly audit. The partner reads the client file and writes the audit plan. Juniors then work through it. They check the bank statements and the stock register and the GST returns one by one.
> 
> The partner does not watch every voucher. When a junior finds something odd such as cash withdrawals that do not match the books the partner looks at it and adds new checks to the plan.
> 
> **The partner writing the plan is the planner. Those juniors are the executor. The partner reacting to the odd finding is the replanner. The final audit report is the writer's job.**

---

## 2. A Real Story: The Plot Report

Buying a plot in a growing city means checking many records. Missing one can cost a family its savings.

### 2.1 The Setup

Aditya is a property consultant in Jabalpur. Before a client buys a plot he prepares a due diligence report. It covers the land record and the official circle rate and any plans to widen the road and flood risk and nearby schools and whether the asking price is fair.

### 2.2 What Went Wrong

His first agent called the big model before every tool call. Each call carried the whole history so far. A report cost close to nine rupees in model charges. On long reports the agent sometimes forgot a check. Once it skipped the road widening check because the goal was buried under pages of land record text.

### 2.3 Three Roles Instead of One

Aditya split the agent. The big model writes the plan once. A small model runs each check. The big model comes back only when a result surprises the executor and once more at the end to write the report.

![The plot report agent run. The planner writes six checks. The executor runs the first three checks. Next the flood map shows the plot is in the 2019 waterlogging zone which is sent to the replanner. Two checks on the new drain and recent news get added. Finally the report says title is clear and price is high and the flood risk was fixed](../images/aad-plan-and-execute-architecture/plot-run.png)

*Only three calls went to the big model. The surprise from the flood map added two checks.*

> 💡 **Step by Step**
> 
> - The planner reads the goal and writes six checks.
> - The executor runs the land record and circle rate and road widening checks. Nothing unusual turns up.
> - The flood map shows the plot sits inside the 2019 waterlogging zone. The executor marks this as a surprise.
> - The replanner adds two checks. Has the drain been fixed and has there been any waterlogging news since.
> - The executor finishes the remaining checks. A new drain opened in March 2026 and there are no reports since.
> - The writer produces the report. Title clear and price high and old flood risk fixed. Negotiate before buying.

---

## 3. Compared With Step by Step Agents

Plan and execute is not always better. It trades some flexibility for lower cost and steadier focus.

| Point | Step by Step | Plan and Execute |
|---|---|---|
| Big model calls | One before every action | One to plan plus a few for surprises and the answer |
| Context size | Grows with every step | Each executor call sees only its own step |
| Staying on goal | Can drift on long tasks | The plan keeps every check in view |
| Reacting to surprises | Natural at every step | Needs a replanner to notice and act |
| Speed to first action | Starts at once | Waits for the plan to be written |
| Reviewing before running | Hard | The plan can be read and approved first |

Use step by step for short tasks where each result decides the next move. Use plan and execute when the task has many steps that can be listed up front such as reports and audits and onboarding.

The idea has a short history worth knowing for interviews. The Plan-and-Solve prompting paper in 2023 showed that asking a model to write a plan before solving improves multi step reasoning. LangChain and LangGraph later published plan and execute agents built on the same split. Two variants push it further. ReWOO writes the whole plan with placeholders for tool results so no model call is needed between tools. LLMCompiler turns the plan into a dependency graph and runs independent steps in parallel just like the waves in the previous lesson.

> **Golden Rule**
> 
> Spend the big model on planning and judging. Let a small model or plain code do the routine steps.

---

## 4. The Replanner's Three Choices

Without a replanner the agent follows its first plan even when the world says otherwise. With one it has three options after each important result.

![Replanner decision after a step result. If the result does not change what is needed and steps remain continue with the next step. When it does change things revise the remaining steps. If the goal is already met finish early](../images/aad-plan-and-execute-architecture/replanner.png)

*Continue or revise or finish. Most results simply move the agent on.*

Calling it after every single step brings back the high cost of a step by step agent. A common middle path is to have the executor flag surprises such as an error or a result outside what the plan expected. The replanner is called only for those and once at the end.

---

## 5. Build Plan and Execute in Python

Here is Aditya's agent with scripted models and a meter that counts calls and tokens. Example prices are 25 paise per thousand tokens for the big model and 2 paise for the small one.

### 5.1 The Full Code

```python
PRICE_PER_1K = {"big": 0.25, "small": 0.02}

TOOL_RESULTS = {
    "land_record": ("Owner Ramesh Patel. Clear title. No loan on the plot.", False),
    "circle_rate": ("Circle rate is 2400 rupees per sq ft.", False),
    "road_widening": ("No road widening planned on this stretch.", False),
    "flood_map": ("Plot sits inside the 2019 waterlogging zone.", True),
    "schools_nearby": ("4 schools within 2 km.", False),
    "price_check": ("Asking 2900 rupees per sq ft which is 21 percent above circle rate.", False),
    "drain_status": ("New storm drain finished in March 2026.", False),
    "news_search": ("No waterlogging reports since the drain opened.", False),
}


class Meter:
    def __init__(self):
        self.calls = {"big": 0, "small": 0}
        self.tokens = {"big": 0, "small": 0}

    def charge(self, model, tokens):
        self.calls[model] += 1
        self.tokens[model] += tokens

    def rupees(self):
        return sum(self.tokens[m] / 1000 * PRICE_PER_1K[m] for m in self.tokens)


def planner(goal, meter):
    meter.charge("big", 1500)
    return ["land_record", "circle_rate", "road_widening", "flood_map", "schools_nearby", "price_check"]


def executor(step, meter):
    meter.charge("small", 800)
    return TOOL_RESULTS[step]


def replanner(plan, done, finding, meter):
    meter.charge("big", 1200 + 150 * len(done))
    extra = ["drain_status", "news_search"]
    print(f"  replanner: '{finding}' changes the picture so add {', '.join(extra)}")
    return plan + extra


def writer(results, meter):
    meter.charge("big", 900 + 120 * len(results))
    return ("Title is clear and the asking price is 21 percent above the circle rate. "
            "The plot flooded in 2019 but a new drain opened in March 2026 with no reports since. "
            "Buy only after negotiating the price down.")


def plan_and_execute(goal):
    meter = Meter()
    plan = planner(goal, meter)
    print("  planner wrote", len(plan), "steps")
    done, results, i = [], {}, 0
    while i < len(plan):
        step = plan[i]
        result, surprise = executor(step, meter)
        print(f"  executor {step}: {result}")
        done.append(step)
        results[step] = result
        if surprise:
            plan = replanner(plan, done, result, meter)
        i += 1
    report = writer(results, meter)
    return report, meter


def step_by_step(steps):
    meter = Meter()
    for i in range(len(steps) + 1):
        meter.charge("big", 1500 + 600 * i)
    return meter


print("Plan and execute")
report, pe = plan_and_execute("Due diligence report for plot 27 in Vijay Nagar")
print("\nReport:", report)

sbs = step_by_step(list(TOOL_RESULTS))
print("\nCost for the same 8 tool steps")
print(f"  step by step with the big model: {sbs.calls['big']} big calls and {sbs.tokens['big']} tokens = Rs {sbs.rupees():.2f}")
print(f"  plan and execute: {pe.calls['big']} big calls and {pe.calls['small']} small calls and "
      f"{pe.tokens['big'] + pe.tokens['small']} tokens = Rs {pe.rupees():.2f}")
```

### 5.2 What You Will See

Save the file as `plot_report.py` and run `python plot_report.py`.

```text
Plan and execute
  planner wrote 6 steps
  executor land_record: Owner Ramesh Patel. Clear title. No loan on the plot.
  executor circle_rate: Circle rate is 2400 rupees per sq ft.
  executor road_widening: No road widening planned on this stretch.
  executor flood_map: Plot sits inside the 2019 waterlogging zone.
  replanner: 'Plot sits inside the 2019 waterlogging zone.' changes the picture so add drain_status, news_search
  executor schools_nearby: 4 schools within 2 km.
  executor price_check: Asking 2900 rupees per sq ft which is 21 percent above circle rate.
  executor drain_status: New storm drain finished in March 2026.
  executor news_search: No waterlogging reports since the drain opened.

Report: Title is clear and the asking price is 21 percent above the circle rate. The plot flooded in 2019 but a new drain opened in March 2026 with no reports since. Buy only after negotiating the price down.

Cost for the same 8 tool steps
  step by step with the big model: 9 big calls and 35100 tokens = Rs 8.78
  plan and execute: 3 big calls and 8 small calls and 11560 tokens = Rs 1.42
```

### 5.3 How the Code Works

1. **Meter.** Counts calls and tokens for each model and converts tokens to rupees.
2. **planner.** One big model call that returns six steps.
3. **executor.** One small model call per step. It returns the result and whether it is a surprise.
4. **replanner.** Called only on a surprise. It adds the drain and news checks to the end of the plan.
5. **step_by_step.** The old design. Every call goes to the big model with 600 more tokens of history each time.

### 5.4 The Same Loop in LangGraph

In production this loop is usually a graph. Each role becomes a node and a small routing function decides where to go after each step. The sketch below uses LangGraph with plain functions in place of model calls so it runs without an API key. Swap each function body for a real model call when you build it.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph


class PlanState(TypedDict):
    goal: str
    plan: list[str]
    past_steps: Annotated[list[tuple[str, str]], operator.add]
    surprise: bool
    report: str


def plan_node(state):
    return {"plan": ["land_record", "flood_map", "price_check"]}


def execute_node(state):
    step, rest = state["plan"][0], state["plan"][1:]
    result = "inside the 2019 waterlogging zone" if step == "flood_map" else "ok"
    return {"plan": rest, "past_steps": [(step, result)], "surprise": step == "flood_map"}


def replan_node(state):
    return {"plan": state["plan"] + ["drain_status"], "surprise": False}


def write_node(state):
    done = ", ".join(step for step, _ in state["past_steps"])
    return {"report": f"Checked {done}"}


def after_execute(state):
    if state["surprise"]:
        return "replan"
    return "execute" if state["plan"] else "write"


graph = StateGraph(PlanState)
graph.add_node("planner", plan_node)
graph.add_node("execute", execute_node)
graph.add_node("replan", replan_node)
graph.add_node("write", write_node)
graph.add_edge(START, "planner")
graph.add_edge("planner", "execute")
graph.add_conditional_edges("execute", after_execute, ["execute", "replan", "write"])
graph.add_edge("replan", "execute")
graph.add_edge("write", END)
app = graph.compile()

final = app.invoke({"goal": "Plot 27 report", "plan": [], "past_steps": [], "surprise": False, "report": ""})
print(final["report"])
```

Running it prints `Checked land_record, flood_map, price_check, drain_status`. The flood surprise sends the run through the replan node which adds the drain check. The past_steps field uses `operator.add` so every node appends to the list instead of replacing it.

### 5.5 Try These Changes Yourself

1. Call the replanner for each step and compare the new cost.
2. Mark the price check as a surprise too and add a step that suggests a fair offer.
3. Make the writer finish early when the land record shows a dispute.

---

## 6. Common Mistakes

Teams adopt plan and execute and then lose its benefits through small choices.

### 6.1 Mistakes Teams Make

- Leaving out the replanner so a surprising result changes nothing.
- Calling the replanner after every step so costs climb back up.
- Giving the executor the whole history so its context grows anyway.
- Letting a small executor make big judgement calls it is not good at.
- Using plan and execute for two step tasks where planning only adds delay.

Only what its own step needs does not mean nothing at all. The price check must know the circle rate found earlier. Pass each step the results of the steps it depends on and nothing else. The dependency list from the previous lesson tells you exactly which results those are.

> **Golden Rule**
> 
> Give the executor only what its own step needs. A small focused context keeps it cheap and accurate.

---

## 7. Interview Questions

Plan and execute is a well known agent design and comes up often in interviews.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is plan and execute? | A planner writes all the steps and an executor runs them with a replanner for surprises. |
| Why is it cheaper than step by step? | The big model is called a few times and routine steps go to a small model. |
| What does the replanner do? | Decides after a result whether to continue or revise the plan or finish. |
| When is step by step better? | Short tasks where each result decides the next action. |
| How do you stop the replanner from raising costs? | Call it only when the executor flags a surprise and at the end. |
| How do ReWOO and LLMCompiler differ from basic plan and execute? | ReWOO plans with placeholders so no model call is needed between tools. LLMCompiler runs independent plan steps in parallel. |
| What context should the executor get? | Its own step plus the results of only the steps it depends on. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A planner writes the steps once and an executor runs them.
- The executor sees only its own step so it stays cheap.
- A replanner handles surprises by continuing or revising or finishing.
- Call the replanner on surprises rather than after every step.
- Use this design for long tasks that can be listed up front.

### 8.2 What Comes Next

The plot report added steps when new facts appeared. In the next lesson **Dynamic Planning** you will build agents that expect to change their plans as they learn.

