# Planner-Executor Pattern

*AI Engineer › Orchestration Frameworks › Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/planner-executor-pattern

The previous lesson covered the manager-worker pattern where a manager pushes many independent units of similar work through a fixed pool of workers. The planner-executor pattern handles a different shape of problem: a goal that needs a sequence of dependent steps decided up front then carried out one after another.

![A planner agent producing an ordered set of steps that an executor agent carries out in sequence](../images/planner-executor-pattern/1785915308148-402143943.png)

*A planner agent produces an ordered plan and an executor agent carries out each step in sequence.*

---

## 1. Introduction

### 1.1 What is it?

The planner-executor pattern splits a task into two clearly separated roles. The planner looks at the goal and produces an ordered list of steps needed to reach it. The executor then carries out those steps one at a time using tools as needed and reports back to the planner if a step fails so the plan can be revised.

### 1.2 Why does it exist?

Deciding what to do and actually doing it are different kinds of work. Planning benefits from a model thinking carefully about the whole goal before acting. Execution benefits from staying focused on one step at a time without re-deriving the whole plan on every action. Mixing both jobs into one agent often produces plans that drift or actions that lose sight of the overall goal so this pattern keeps them separate.

### 1.3 Why should you learn it?

Any goal that requires more than a couple of dependent steps book a flight then a hotel then confirm the total cost benefits from planning ahead rather than deciding the next action reactively. This pattern is the backbone of most agent frameworks that support multi-step task completion and understanding it makes patterns like the router and evaluator-optimizer patterns covered later much easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A general contractor and a construction crew**
> 
> A general contractor plans a home renovation: demolition first then framing then electrical then drywall then paint in that specific order because each step depends on the last. The construction crew executes each step when its turn comes. If the crew hits an unexpected problem like rotten framing work stops and goes back to the contractor to revise the plan. That is the planner-executor pattern with people.

### 2.2 Business problem

> 💡 **Multi-step travel booking**
> 
> A travel booking assistant needs to search flights pick one within budget then search hotels near the arrival airport then check that the total cost fits the traveler's limit then confirm the booking. Each step depends on the outcome of the one before it. An agent trying to decide the next action reactively without an upfront plan often loses track of the budget constraint by the time it reaches the hotel step.

### 2.3 Why this concept is needed

> 💡 **Keeping the whole goal in view**
> 
> Without an explicit plan an agent acting step by step can satisfy each immediate step while drifting away from the original goal. Writing the plan first and checking execution against it keeps the full goal visible throughout even as individual steps run one at a time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Planner | The agent that turns a goal into an ordered list of steps |
| Executor | The agent that carries out each step of the plan one at a time |
| Plan | The ordered sequence of steps produced by the planner |
| Step dependency | A relationship where one step needs the result of an earlier step |
| Replanning | Producing a revised plan after a step fails or new information appears |
| Execution trace | The record of what actually happened as each step ran |

### 3.2 Fundamental principles

The manager-worker pattern from the previous lesson assumes units of work are independent and can run in any order. The planner-executor pattern is built for the opposite case: steps that depend on each other and must run in a specific order. The planner reasons about that ordering once up front so the executor does not have to re-derive dependencies before every single action. You met a single-agent version in the Plan-and-Execute lesson of the Single-Agent Patterns module. The difference here is that planner and executor are separate agents. Each has its own prompt and its own model and often its own tools. A strong reasoning model can plan while a cheaper fast model executes.

![Manager-worker running independent queued units compared with planner-executor running an ordered dependent sequence](../images/planner-executor-pattern/1785915309982-165725204.png)

*Manager-worker processes independent queued units while planner-executor runs an ordered sequence of dependent steps.*

### 3.3 Important components

- The planning step that reasons over the goal and produces an ordered list of steps
- The plan representation structured enough for the executor to follow reliably
- The execution loop that runs steps in order and checks each result
- The failure handling path that sends control back to the planner when a step cannot complete
- The final result assembly once every step in the plan has succeeded

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From goal to final result**
> 
> - The planner receives the goal and produces an ordered list of steps needed to reach it.
> - The plan is handed to the executor.
> - The executor runs the first step using tools if needed.
> - If the step succeeds the executor moves to the next step in order.
> - If a step fails the executor reports the failure back to the planner instead of guessing.
> - The planner revises the remaining steps based on the failure and hands back an updated plan.
> - Once every step succeeds the executor returns the final result.

### 4.2 Internal processing

Internally the planner does one relatively heavy reasoning pass at the start thinking through the whole goal and producing a structured plan. The executor then runs a much lighter loop: take the next step execute it check the result move on. This division keeps the expensive full-goal reasoning to a single point rather than repeating it before every action.

![Flow from goal through planning handoff to executor step by step execution and replanning on failure](../images/planner-executor-pattern/1785915311583-881200871.png)

*The planner produces an ordered plan the executor runs it step by step and a failed step sends control back to the planner for a revised plan.*

### 4.3 Data flow

Data flows through this pattern in three stages. The goal first becomes an ordered plan. That plan then drives execution one step running at a time with its result checked before moving on. If something breaks that failure flows back upstream to trigger replanning rather than the executor trying to improvise a fix on its own.

![Goal broken into planning execution and replanning on failure](../images/planner-executor-pattern/1785915313181-468669383.png)

*A goal moves through planning to produce an ordered plan execution to run each step and replanning if a step fails.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the planner writes its plan to a shared plan store that the executor reads from so the two can run as genuinely separate components possibly even separate services. The executor calls tools as needed for each step and any failure routes back to the planner rather than being silently absorbed building on the queue-based coordination from the manager-worker pattern covered in the previous lesson.

![End-to-end architecture with a planner plan store executor tool calls and a failure path back to the planner referencing manager-worker pattern and tool usage patterns](../images/planner-executor-pattern/1785915314711-787660286.png)

*The planner writes an ordered plan to a plan store the executor runs each step and calls tools and failures route back to the planner for revision.*

### 5.2 Component interaction

- Next lesson Specialist Agents looks at how individual steps in a plan can be handed off to agents with deep narrow expertise rather than a generic executor
- The Workflow Patterns module's State Machine Workflow lesson covers an alternative way to represent ordered dependent steps using explicit states and transitions
- The Memory Patterns module explains how the plan itself can be persisted so long-running multi-step executions survive interruptions

### 5.3 Scalability considerations

Because steps in a plan are often dependent this pattern does not parallelize as naturally as the manager-worker pattern. Scaling usually means running many independent goals through separate planner-executor pairs at once rather than parallelizing within a single plan though independent branches of a plan can sometimes run concurrently if the planner marks them as such.

### 5.4 Where it fits in production

This pattern fits any goal-directed task with clear dependencies between steps: booking flows multi-stage data pipelines or agents that need to research draft and then revise. It typically sits behind an interactive user-facing flow where the user cares about the end result of the whole sequence not each intermediate step.

---

## 6. Examples

### 6.1 Beginner example

A planner for a simple recipe assistant produces a three-step plan: find a recipe matching the requested ingredients check the pantry for missing items and generate a shopping list for anything missing. The executor runs these three steps in order and returns the shopping list.

### 6.2 Intermediate example

A planner for a research assistant produces a plan to search for sources read and summarize the top three then draft a short report citing them. If the search step returns no usable sources the executor reports that back and the planner revises the plan to broaden the search terms before continuing.

### 6.3 Real-world production example

> 💡 **Deployment automation assistant**
> 
> An internal developer tools team runs a planner-executor system for handling deployment requests. The planner turns a request like deploy the payments service to production into an ordered plan: run tests build the image push to the registry deploy to a canary environment check canary health then roll out fully. The executor runs each step and if the canary health check fails reports back so the planner can insert a rollback step instead of continuing blindly.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal planner-executor pattern implementation.
# The planner turns a goal into an ordered list of steps, and the
# executor runs them one at a time, replanning on failure.

from dataclasses import dataclass, field
from typing import Callable


@dataclass
class Step:
    name: str
    action: Callable[[dict], bool]  # returns True on success


@dataclass
class Plan:
    goal: str
    steps: list[Step]


class Planner:
    """Turns a goal into an ordered plan. Can revise a plan on failure."""

    def make_plan(self, goal: str) -> Plan:
        if goal == "book_trip":
            return Plan(
                goal=goal,
                steps=[
                    Step("search_flights", self._search_flights),
                    Step("search_hotels", self._search_hotels),
                    Step("confirm_budget", self._confirm_budget),
                ],
            )
        raise ValueError(f"Unknown goal: {goal}")

    def replan_after_failure(self, plan: Plan, failed_step: str) -> Plan:
        # Insert a recovery step right before the one that failed.
        recovery = Step(f"retry_{failed_step}", self._generic_retry)
        idx = next(i for i, s in enumerate(plan.steps) if s.name == failed_step)
        new_steps = plan.steps[:idx] + [recovery] + plan.steps[idx:]
        return Plan(goal=plan.goal, steps=new_steps)

    def _search_flights(self, state: dict) -> bool:
        state["flight"] = "flight-123"
        return True

    def _search_hotels(self, state: dict) -> bool:
        state["hotel"] = "hotel-456"
        return True

    def _confirm_budget(self, state: dict) -> bool:
        # Simulate a budget check that fails once, to show replanning.
        if not state.get("budget_retried"):
            state["budget_retried"] = True
            return False
        state["budget_ok"] = True
        return True

    def _generic_retry(self, state: dict) -> bool:
        return True


class Executor:
    """Runs a plan step by step, asking the planner to revise on failure."""

    def __init__(self, planner: Planner, max_replans: int = 2):
        self.planner = planner
        self.max_replans = max_replans

    def run(self, plan: Plan) -> dict:
        state: dict = {}
        replans = 0
        i = 0
        while i < len(plan.steps):
            step = plan.steps[i]
            success = step.action(state)
            if success:
                i += 1
                continue

            if replans >= self.max_replans:
                raise RuntimeError(f"Step {step.name} failed and max replans hit")

            plan = self.planner.replan_after_failure(plan, step.name)
            replans += 1
            # restart from the recovery step that was just inserted
            i = next(j for j, s in enumerate(plan.steps) if s.name == f"retry_{step.name}")

        return state


if __name__ == "__main__":
    planner = Planner()
    executor = Executor(planner)

    plan = planner.make_plan("book_trip")
    result_state = executor.run(plan)

    print("Final state:", result_state)

```

Expected output:

```text
Final state: {'flight': 'flight-123', 'hotel': 'hotel-456', 'budget_retried': True, 'budget_ok': True}
```

### 7.2 Code explanation

- Planner.make_plan builds the ordered list of steps for a known goal. In a real system this is an LLM call
- Planner.replan_after_failure inserts a recovery step ahead of the one that failed which is a simple form of replanning
- Executor.run walks the plan step by step checking success and triggering replanning when a step fails
- The confirm_budget step fails on its first attempt to demonstrate the replan path actually running
- The final state shows budget_retried True which proves the failure and recovery happened before budget_ok was set

### 7.3 Best coding practices

- Keep the plan as an explicit inspectable data structure rather than implicit state inside the executor
- Cap the number of replans so a persistently failing step cannot loop forever
- Log both the original plan and every revised plan for debugging
- Keep step actions small and focused so failures are easy to attribute to a specific step

### 7.4 A plan as structured LLM output

With a real LLM the planner returns text so the first job is to turn that text into a checked data structure. The example below asks a stub planner for JSON and validates it with a Pydantic model. The executor refuses any tool name that is not in its registry. When a step fails the error message goes back to the planner which produces a new plan. Replace fake_planner_llm with a model call that uses structured output and the rest stays the same.

```python
import json
from pydantic import BaseModel


class PlanStep(BaseModel):
    tool: str
    args: dict


class Plan(BaseModel):
    steps: list[PlanStep]


def fake_planner_llm(goal: str, failure: str | None = None) -> str:
    city = "Goa" if failure is None else "Gokarna"
    return json.dumps({"steps": [
        {"tool": "search_hotels", "args": {"city": city}},
        {"tool": "check_budget", "args": {"limit": 9000}},
    ]})


def search_hotels(city: str, memory: dict) -> str:
    prices = {"Goa": 12000, "Gokarna": 7000}
    memory["price"] = prices[city]
    return f"{city} hotel for {prices[city]} rupees"


def check_budget(limit: int, memory: dict) -> str:
    if memory["price"] > limit:
        raise ValueError(f"price {memory['price']} is above limit {limit}")
    return "within budget"


TOOLS = {"search_hotels": search_hotels, "check_budget": check_budget}


def run(goal: str, max_replans: int = 2) -> None:
    failure = None
    for attempt in range(max_replans + 1):
        plan = Plan.model_validate_json(fake_planner_llm(goal, failure))
        unknown = [s.tool for s in plan.steps if s.tool not in TOOLS]
        if unknown:
            raise ValueError(f"planner used unknown tools: {unknown}")
        memory: dict = {}
        try:
            for step in plan.steps:
                print(f"  {step.tool}: {TOOLS[step.tool](**step.args, memory=memory)}")
            print("goal reached")
            return
        except ValueError as error:
            failure = str(error)
            print(f"plan {attempt + 1} failed: {failure}. Replanning")
    print("gave up after max replans")


run("Weekend beach stay under 9000 rupees")

```

Output:

```text
  search_hotels: Goa hotel for 12000 rupees
plan 1 failed: price 12000 is above limit 9000. Replanning
  search_hotels: Gokarna hotel for 7000 rupees
  check_budget: within budget
goal reached
```

Notice two safety checks. The Pydantic model rejects a malformed plan before anything runs. The tool registry check stops a planner from inventing a tool that does not exist. Both matter because an LLM planner can and does make these mistakes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for representing the plan as a graph with explicit replanning edges. Its official tutorials include a plan-and-execute agent
- LlamaIndex agent workflows that support explicit planning and execution steps
- Microsoft AutoGen whose MagenticOneGroupChat team uses an orchestrator that keeps a plan and replans when progress stalls
- OpenAI's Agents SDK where a planner agent can produce structured output that an executor agent then follows

### 8.2 Frameworks

- LangGraph for full control over the plan-execute-replan loop as an explicit state graph
- LlamaIndex when the plan is heavily tied to retrieval and document-grounded steps
- A hand-rolled planner-executor like the code above for smaller well-understood domains

### 8.3 Tools

- A plan visualizer to inspect the ordered steps before execution begins
- Tracing tools to see exactly which step failed and what the revised plan looked like
- A step-level test harness so each action can be tested independent of the full plan

### 8.4 When to use each

- Use LangGraph when replanning logic needs to be explicit and inspectable
- Use LlamaIndex when most steps involve retrieving and reasoning over documents
- Use a hand-rolled version when the domain is narrow and the plan shape rarely changes

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps the full goal in view through an explicit plan reducing drift during execution
- Separates the expensive reasoning of planning from the lighter work of executing each step
- Makes failures easier to localize since each step's success or failure is checked individually

### 9.2 Drawbacks

- An upfront plan can go stale if the situation changes significantly mid-execution
- Dependent steps limit how much of the plan can run in parallel
- Replanning adds complexity and extra reasoning calls compared to a simple linear script

### 9.3 Trade-offs

- A more detailed upfront plan reduces surprises but takes longer to produce and is more likely to need revision
- Frequent replanning improves resilience but increases cost and latency
- A rigid plan is easier to reason about but less adaptable than one that revises freely

### 9.4 Common mistakes

- Treating the plan as fixed and never checking whether execution actually matches it
- Not capping replans letting a broken step loop indefinitely
- Making steps too coarse hiding failures that happen partway through a single step
- Letting the executor silently skip a failed step instead of reporting it back to the planner

---

## 10. Best Practices

### 10.1 Industry standards

- Represent plans as structured inspectable data rather than free-form text the executor has to parse loosely
- Always check each step's result explicitly rather than assuming success
- Keep a full history of plan revisions for auditing and debugging

### 10.2 Optimization techniques

- Mark independent branches within a plan so the executor can run them concurrently where possible
- Cache planning results for goals that repeat with the same shape
- Use a lighter model for straightforward steps and reserve stronger reasoning for the planning step itself

### 10.3 Performance recommendations

- Set a timeout per step so one hanging action cannot stall the entire plan
- Track how often replanning is triggered a high rate often signals a systematic planning gap
- Measure end-to-end latency including replanning not just the happy-path execution time

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain's LangGraph documentation includes plan-and-execute agent tutorials. They credit the Plan-and-Solve paper and the BabyAGI project as inspiration for separating a planning call from the step by step execution loop.

### 11.2 Microsoft

Microsoft Research's Magentic-One is a published multi-agent system where an Orchestrator agent keeps a task ledger holding the plan and a progress ledger. It directs web browsing file handling and coding agents and replans when progress stalls.

### 11.3 Research papers

The ReWOO paper splits a Planner that writes all tool calls up front from Workers that run them and a Solver that writes the answer. It reports large token savings compared with ReAct. The LLMCompiler paper goes further and plans a graph of tasks so independent steps run in parallel.

### 11.4 Anthropic

Anthropic's Claude Code has a plan mode where the agent reads the code base and proposes a step by step plan for the user to approve before it edits any file. Execution then follows that plan and the user can ask for a revised plan at any time.

### 11.5 Airbnb

Apache Airflow started at Airbnb in 2014. It is not an AI agent but it shows the same idea in data engineering: a pipeline is declared up front as a graph of dependent tasks and a scheduler then executes them in dependency order with retries.

### 11.6 Google Cloud

Google Cloud Composer is a managed Airflow service. Teams use it to run planned dependency ordered pipelines and the same plan first then execute discipline carries over to agent systems.

### 11.7 Production architecture

Across these systems planning is treated as a distinct and often more expensive reasoning step performed once per goal. Execution is a tighter cheaper loop that checks results and sends failures back to planning rather than improvising.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a planner-executor system for a simple onboarding assistant that needs to create a user account send a welcome email and set up default preferences in that specific order.

### 12.2 Step-by-step implementation

1. Define the three steps as functions: create_account send_welcome_email set_default_preferences
2. Write a planner that returns these three steps in the correct dependency order
3. Write an executor that runs each step and checks its return value before moving to the next
4. Simulate a failure in send_welcome_email and write a replan function that inserts a retry step
5. Cap the number of replans and raise a clear error if the cap is exceeded
6. Print the final state after a successful run to confirm all three steps completed

### 12.3 Production-ready approach

For production persist the plan and execution state to a database so a crash mid-execution can resume rather than restart from scratch add structured logging of every step attempt and every replan and separate the planner and executor into independently deployable services if steps involve slow or unreliable external calls.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The executor moves to the next step without actually checking the previous step's result
- A replan inserts a recovery step in the wrong position breaking the dependency order
- Plan state is lost on restart because it was only kept in memory

### 13.2 Debugging techniques

- Print or log the full plan before execution starts to catch ordering mistakes early
- Step through execution one action at a time in a debugger or trace viewer when a plan fails unexpectedly
- Compare the original plan against the final revised plan to see exactly what replanning changed

### 13.3 Monitoring

- Track how often each step fails across all executions not just replanning frequency overall
- Monitor average plan length and execution time to catch plans that are growing unexpectedly large
- Alert when the max replan cap is hit since that usually means a step needs a real fix not another retry

### 13.4 Logging

- Log the full plan step by step at the start of every execution
- Log each step's input output and success or failure clearly
- Log every replan event with the reason that triggered it

### 13.5 Security

- Validate that each step only touches the data and tools it actually needs for that step
- Treat planner output as something to validate before execution especially if the plan format is generated freely by an LLM
- Ensure replanning cannot be used to bypass a safety check that an earlier step enforced

### 13.6 Cost optimization

- Use a cheaper model for straightforward steps and reserve stronger reasoning for planning and replanning
- Cache plans for goals that repeat with an identical shape
- Avoid unnecessary replanning by making steps robust enough to handle small variations without failing

---

## 14. Summary

### 14.1 Key takeaways

- The planner-executor pattern separates deciding what to do from actually doing it
- Plans capture ordered dependent steps that a lighter execution loop then carries out
- Failures route back to the planner for replanning instead of being handled improvisationally by the executor

### 14.2 Important points to remember

- Represent plans as explicit inspectable structures not implicit reasoning inside the executor
- Always cap replanning attempts to avoid infinite loops on a persistently broken step
- Log the plan every step outcome and every replan for debugging and auditing
- The next lesson Specialist Agents looks at giving individual steps to agents with deep narrow expertise

### 14.3 Quick revision

The planner-executor pattern splits work into a planning phase producing an ordered list of dependent steps and an execution phase running those steps one at a time and reporting failures back for replanning. It fits goals with clear step dependencies better than the independent-unit style of the manager-worker pattern from the previous lesson. The next lesson looks at specialist agents where individual steps or subtasks get handed to agents with deep expertise in one narrow area.

![This lesson Planner-Executor Pattern leads to the next lesson Specialist Agents](../images/planner-executor-pattern/1785915316189-775131520.png)

*Next lesson: Specialist Agents.*

