# Plan-and-Execute

*AI Engineer › AI Agents & Tool Calling › Single-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/plan-and-execute

The previous lesson covered ReAct where the model interleaves one thought one action and one observation at a time replanning after every single step. This lesson covers Plan-and-Execute a pattern that flips the order: an agent writes out a full plan before touching a single tool then works through that plan step by step only going back to the planner when something breaks.

![A diagram showing a planner breaking a task into three ordered steps then an executor running each one to reach a final result](../images/plan-and-execute/1785915003749-353852596.png)

*Plan-and-Execute separates the thinking that produces a plan from the work that carries it out.*

---

## 1. Introduction

### 1.1 What is it?

Plan-and-Execute is an agent pattern with two distinct phases. First a planner reads the user's goal and writes an ordered list of steps needed to reach it. The planner is usually a strong LLM called with a structured output schema and no tools. Second an executor works through that list calling tools or making smaller LLM calls for each step in turn. The plan is fixed before execution starts. Most implementations also let the planner revise the remaining steps if a step fails or returns something unexpected.

### 1.2 Why does it exist?

ReAct works well for short tasks but it recomputes the next action after every observation that gets expensive and sometimes loses the thread on long multi-step jobs. Plan-and-Execute exists because separating planning from doing lets the agent reason about the whole task once hold that plan steady and spend its per-step effort on execution rather than re-deriving strategy at every turn.

### 1.3 Why should you learn it?

Plan-and-Execute is the pattern behind most agents that handle research multi-step data pulls or workflows with a dozen or more actions. Understanding it means understanding how to keep an agent on track over a long task how to control cost by using a cheaper model for execution and a stronger one for planning and how to recover gracefully when reality does not match the plan.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A Travel Agent's Itinerary**
> 
> A human travel agent does not book a flight then stop to think about what to do next then book a hotel then stop again. They sit down sketch the whole itinerary first: flights hotel car dinner reservations in order and only then start making calls. If a flight is unavailable they adjust the plan and keep going rather than starting over from scratch.

### 2.2 Business problem

> 💡 **Coordinating Ten Tool Calls Without Losing the Thread**
> 
> A support ticket that needs data pulled from five systems cross-checked and summarized cannot be handled well by an agent that decides its next move one step at a time. Companies running long research or operations agents needed a way to commit to a strategy up front so the agent does not wander forget earlier steps or repeat work.

### 2.3 Why this concept is needed

> 💡 **Planning Once Instead of Replanning Every Step**
> 
> Without an explicit plan a long-running agent re-derives its whole strategy at each turn using only the latest observation that is slow costly and prone to drifting off the original goal. Plan-and-Execute fixes this by writing the strategy down once checking progress against it and only touching the plan again when execution reveals it needs to change.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Planner | The LLM call that reads the goal and produces an ordered list of steps |
| Plan | The ordered list of steps the planner outputs often as structured JSON |
| Executor | The component that runs each step calling tools or sub-agents as needed |
| Replan | Regenerating or revising the plan after a step fails or returns a surprise |
| Step result | The output of one executed step fed back for the next step or the final answer |
| Synthesis | Combining all step results into the final answer returned to the user |

### 3.2 Fundamental principles

The core principle is separation of concerns. Planning is a strategic whole-task decision that benefits from a strong model and a wide view of the goal. Execution is a tactical per-step decision that can often run on a cheaper model or even without a model at all if the step is a plain tool call. Keeping these separate means each phase can be tuned cached and debugged on its own terms instead of one model juggling both jobs at once.

![A diagram comparing ReAct that plans one step at a time against Plan-and-Execute that writes the full plan before executing any of it](../images/plan-and-execute/1785915006138-629953753.png)

*ReAct replans every step; Plan-and-Execute plans once and executes several steps against that plan.*

### 3.3 Important components

- Planner prompt: instructs the model to output a numbered ordered list of steps usually as JSON
- Plan data structure: a list of step objects each with a description and optionally the tool to use
- Executor loop: iterates the plan running one step at a time and collecting results
- Step memory: the running record of what each prior step returned passed into later steps
- Replan trigger: logic that decides when a failed or surprising step result should send control back to the planner
- Synthesizer: the final call that turns all collected step results into a coherent answer

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From Goal to Final Answer**
> 
> - The user gives the agent a goal for example plan a three-day trip to Tokyo.
> - The planner LLM reads the goal and returns an ordered list of steps such as find flights find a hotel build a day-by-day itinerary.
> - The executor takes the first step and runs it calling whatever tool that step needs.
> - The result of that step is stored and if useful added to the context for later steps.
> - The executor moves to the next step and repeats until the plan is exhausted or a step fails.
> - If a step fails or returns something the plan did not anticipate the agent sends the situation back to the planner to revise the remaining steps.
> - Once all steps are done a synthesis call combines every step result into the final answer.

### 4.2 Internal processing

Internally the planner call typically uses a structured output format so the plan can be parsed reliably a list of objects with a step description and sometimes a suggested tool. The executor then walks this list with a simple loop not a full LLM reasoning cycle per step because the strategy question is already answered. Only when a step's result does not match what the plan expected does the system re-enter a reasoning cycle calling the planner again with the updated state.

![A flowchart showing a planner producing a plan an executor looping through steps and calling tools and a final return of the answer once the plan is exhausted](../images/plan-and-execute/1785915008320-504949746.png)

*The executor loop stays lightweight because the hard reasoning happened once in the planner.*

### 4.3 Data flow

Data flows through the pattern in three stages: the goal is turned into a plan the plan is turned into a sequence of tool calls and results and those results are turned into a final answer. Each stage has a clear input and output that makes the whole pipeline easier to log test and debug than a single tangled reasoning loop.

![A diagram showing three stages: plan execute synthesize flowing from a user goal to a final answer](../images/plan-and-execute/1785915011615-141044499.png)

*Plan execute synthesize: three clean stages instead of one long tangled loop.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production Plan-and-Execute system has a planner LLM at the top producing a list of steps an executor that dispatches each step to the right tool an aggregator that collects results and a replan check that decides whether to loop back to the planner or move to synthesis. The tools each step calls are usually exposed through a standard interface that is exactly what the MCP category covers: a consistent way for the executor to discover and call tools regardless of which system they live in.

![An end-to-end architecture diagram showing a planner producing steps an executor calling three different tools an aggregator collecting results a replan check and a final response](../images/plan-and-execute/1785915013404-364081498.png)

*Replanning is a loop back to the planner not a restart of the whole task.*

### 5.2 Component interaction

- Next lesson Reflection Pattern adds a step where the agent critiques its own output before returning it that pairs naturally with the synthesis stage here
- The RAG & Vector Search category covers how a single plan step that needs to search documents actually retrieves and ranks them
- The Orchestration Frameworks category covers libraries like LangGraph that implement the planner executor and replan loop shown above as a graph

### 5.3 Scalability considerations

Because steps are known ahead of time independent steps can run in parallel instead of strictly in sequence that is one of the biggest scaling wins over ReAct's forced one-at-a-time execution. Long plans should also cap the number of steps and set a timeout per step so a single stuck tool call cannot stall the entire task.

### 5.4 Where it fits in production

Plan-and-Execute fits anywhere a task naturally decomposes into a known sequence of sub-tasks: research assistants report generators data pipelines triggered by a chat request and multi-step customer support resolutions. It is less suited to tasks where the right next step genuinely depends on what the last step revealed at every turn that is where ReAct or a tighter reflection loop tends to work better.

---

## 6. Examples

### 6.1 Beginner example

A student asks an agent to summarise a PDF and email the summary. The planner outputs three steps: read the PDF then summarise it then send the email. Before any step runs the plan is parsed and validated so a plan that names a tool the agent does not have is rejected at once.

```python
from pydantic import BaseModel, ValidationError, field_validator

ALLOWED_TOOLS = {"read_pdf", "summarize", "send_email"}


class Step(BaseModel):
    id: int
    description: str
    tool: str

    @field_validator("tool")
    @classmethod
    def tool_must_exist(cls, value):
        if value not in ALLOWED_TOOLS:
            raise ValueError(f"unknown tool {value}")
        return value


class Plan(BaseModel):
    steps: list[Step]


planner_output = """
{"steps": [
  {"id": 1, "description": "Read the uploaded PDF", "tool": "read_pdf"},
  {"id": 2, "description": "Summarise it in five bullet points", "tool": "summarize"},
  {"id": 3, "description": "Email the summary to the student", "tool": "send_email"}
]}
"""
plan = Plan.model_validate_json(planner_output)
for step in plan.steps:
    print(step.id, step.tool, "-", step.description)

bad_output = '{"steps": [{"id": 1, "description": "Post it on Twitter", "tool": "tweet"}]}'
try:
    Plan.model_validate_json(bad_output)
except ValidationError as err:
    print("Rejected plan:", err.errors()[0]["msg"])
```

Output:

```text
1 read_pdf - Read the uploaded PDF
2 summarize - Summarise it in five bullet points
3 send_email - Email the summary to the student
Rejected plan: Value error, unknown tool tweet
```

In a real agent planner_output comes from the model through structured outputs and the same Pydantic model can be passed as the response schema.

### 6.2 Intermediate example

A shopper asks an agent to compare the price of one product across three shopping sites. The planner outputs three independent fetch steps so they run in parallel. One site times out and the agent replans that single step to use a cached snapshot instead of restarting everything.

```python
from concurrent.futures import ThreadPoolExecutor

CACHED_SNAPSHOTS = {"shopkart": "Rs 1,249 (cached yesterday)"}


def fetch_price(site):
    live_prices = {"bazaarbuy": "Rs 1,199", "megamart": "Rs 1,299"}
    if site not in live_prices:
        raise TimeoutError(f"{site} did not respond")
    return live_prices[site]


def fetch_cached(site):
    return CACHED_SNAPSHOTS.get(site, "no snapshot")


def replan(failed_site):
    return {"site": failed_site, "tool": fetch_cached}


plan = [{"site": s, "tool": fetch_price} for s in ["bazaarbuy", "shopkart", "megamart"]]

with ThreadPoolExecutor() as pool:
    futures = {step["site"]: pool.submit(step["tool"], step["site"]) for step in plan}

results = {}
for site, future in futures.items():
    try:
        results[site] = future.result()
    except TimeoutError as err:
        print("Step failed:", err, "-> replanning")
        new_step = replan(site)
        results[site] = new_step["tool"](new_step["site"])

for site, price in results.items():
    print(f"{site}: {price}")
```

Output:

```text
Step failed: shopkart did not respond -> replanning
bazaarbuy: Rs 1,199
shopkart: Rs 1,249 (cached yesterday)
megamart: Rs 1,299
```

The site names are made up. The point is the shape: independent steps run together and only the failed step goes back to the planner.

### 6.3 Real-world production example

> 💡 **Multi-Step Financial Report Generation**
> 
> A finance team's agent is asked to build a quarterly summary. The planner lays out steps to pull revenue data pull expense data compute margins and draft commentary. Each step calls a different internal API and the executor runs them some in parallel before a synthesis step drafts the final report saving analysts hours of manual assembly work every quarter.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation uses a mock planner and mock tools so it runs without an API key. The first train search fails and the agent replans that step only. The hotel and itinerary steps from the original plan still run afterwards.

```python
from dataclasses import dataclass, field


@dataclass
class Step:
    description: str
    tool: str


@dataclass
class PlanExecuteAgent:
    max_replans: int = 2
    steps_run: list = field(default_factory=list)

    def plan(self, goal: str) -> list:
        # In production this is an LLM call with a structured output schema.
        if "trip" in goal.lower():
            return [
                Step("Find trains to the destination", "train_search"),
                Step("Find a hotel near the city centre", "hotel_search"),
                Step("Build a day by day itinerary", "itinerary_builder"),
            ]
        return [Step("Answer the question directly", "direct_answer")]

    def replan(self, failed: Step, error: str) -> list:
        # In production the planner sees the goal, the results so far and the error.
        if failed.tool == "train_search":
            return [Step("Find flights instead of trains", "flight_search")]
        return []

    def run_tool(self, tool: str) -> str:
        fake_results = {
            "train_search": "ERROR: no seats left on any train",
            "flight_search": "Found a flight for Rs 4,850 departing 9 am.",
            "hotel_search": "Found a hotel at Rs 3,200 a night, rated 4.3.",
            "itinerary_builder": "Day 1: arrive and check in. Day 2: city tour. Day 3: depart.",
            "direct_answer": "Here is a direct answer to your question.",
        }
        return fake_results.get(tool, "ERROR: unknown tool")

    def execute(self, plan: list) -> list:
        results = []
        queue = list(plan)
        replans = 0
        while queue:
            step = queue.pop(0)
            result = self.run_tool(step.tool)
            self.steps_run.append(step.description)
            if result.startswith("ERROR") and replans < self.max_replans:
                replans += 1
                print(f"Step failed: {step.description} ({result}). Replanning.")
                queue = self.replan(step, result) + queue
                continue
            results.append((step.description, result))
        return results

    def synthesize(self, results: list) -> str:
        lines = [f"- {desc}: {res}" for desc, res in results]
        return "Final summary:\n" + "\n".join(lines)

    def run(self, goal: str) -> str:
        plan = self.plan(goal)
        print("Plan:", [s.description for s in plan])
        results = self.execute(plan)
        return self.synthesize(results)


if __name__ == "__main__":
    agent = PlanExecuteAgent()
    goal = "Plan a three day trip to Jaipur"
    print(f"Goal: {goal}\n")
    print(agent.run(goal))
    print(f"\nSteps executed: {len(agent.steps_run)}")
```

Output:

```text
Goal: Plan a three day trip to Jaipur

Plan: ['Find trains to the destination', 'Find a hotel near the city centre', 'Build a day by day itinerary']
Step failed: Find trains to the destination (ERROR: no seats left on any train). Replanning.
Final summary:
- Find flights instead of trains: Found a flight for Rs 4,850 departing 9 am.
- Find a hotel near the city centre: Found a hotel at Rs 3,200 a night, rated 4.3.
- Build a day by day itinerary: Day 1: arrive and check in. Day 2: city tour. Day 3: depart.

Steps executed: 4
```

### 7.2 Code explanation

- The Step dataclass holds one plan item: what to do and which tool handles it
- plan() stands in for the planner LLM call returning a full ordered list before any execution starts
- run_tool() stands in for real tool dispatch mapping a tool name to a mock result
- execute() walks a queue of steps and when a step fails it asks replan() for replacement steps and puts them at the front of the queue
- max_replans caps how many times the agent may replan so a goal that keeps failing cannot loop forever
- synthesize() combines all successful step results into one final readable answer

### 7.3 Best coding practices

- Validate the planner's output against a schema before executing it since a malformed plan should fail fast not halfway through execution
- Cap the number of steps a plan can contain to avoid runaway plans on ambiguous goals
- Log every step's input and output separately so a failed run can be replayed from the exact step that broke
- Keep the executor stateless between steps where possible passing only what the next step actually needs

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph with its official plan-and-execute tutorial that builds planner executor and replanner nodes as a graph
- Pydantic or provider structured outputs for getting a plan back as validated JSON
- LlamaIndex workflows for event driven planner and worker steps

### 8.2 Frameworks

- LangGraph for stateful multi-step orchestration with checkpoints so a long plan can resume
- CrewAI which can add a planning step before a crew starts its tasks
- Microsoft Agent Framework and AutoGen whose Magentic-One team uses an orchestrator that keeps a plan and replans when progress stalls

### 8.3 Tools

- Structured output parsers to keep the plan machine-readable
- Tracing tools like LangSmith to inspect each executed step
- Task queues for running independent plan steps in parallel

### 8.4 When to use each

- Use LangGraph when you want explicit control over the planner-executor-replan loop
- Use a lighter custom loop like the code above when the plan shape is simple and fixed
- Use a task queue when plan steps are independent and can run concurrently

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fewer LLM calls than replanning at every step
- Easier to parallelize independent steps
- The plan itself is a readable artifact for debugging and review

### 9.2 Drawbacks

- A bad initial plan can send the whole task in the wrong direction
- Less adaptive than ReAct when each step genuinely depends on the last
- Requires extra logic to detect when replanning is needed

### 9.3 Trade-offs

- Planning upfront trades per-step flexibility for lower cost and more predictable execution
- A stronger pricier model for planning paired with a cheaper model for execution often beats using one model for both

### 9.4 Common mistakes

- Never checking whether a step actually succeeded before moving to the next one
- Letting the plan run unbounded with no step limit or timeout
- Feeding the entire history of every step into every later step bloating the context unnecessarily

---

## 10. Best Practices

### 10.1 Industry standards

- Represent plans as structured versioned objects not free text
- Keep planner and executor as separate independently testable functions

### 10.2 Optimization techniques

- Run independent steps concurrently instead of strictly sequentially
- Cache planner output for repeated or templated goals

### 10.3 Performance recommendations

- Use a smaller faster model for straightforward execution steps
- Set a per-step timeout so one slow tool call cannot stall the whole plan

---

## 11. Real Company Usage

### 11.1 Plan-and-Solve and ReWOO

Two 2023 research papers shaped this pattern. Plan-and-Solve prompting asked the model to first devise a plan and then carry it out step by step. ReWOO had a planner write the full list of tool calls up front with placeholders for their results which used far fewer tokens than ReAct on the same tasks.

### 11.2 LLMCompiler

LLMCompiler from UC Berkeley researchers has the planner output a graph of tool calls with dependencies. Independent calls run in parallel which the authors showed is faster than calling tools one at a time.

### 11.3 Google Gemini Deep Research

Gemini Deep Research first shows the user a multi step research plan that can be edited. Only after approval does it browse many sources and write a report from the results.

### 11.4 Anthropic Claude Code

Claude Code has a plan mode where it reads the codebase and proposes a step by step plan without changing any files. The developer reviews the plan before Claude Code executes it.

### 11.5 Microsoft Magentic-One

Microsoft's open source Magentic-One system has an orchestrator agent that keeps a task ledger with the plan and a progress ledger. It assigns steps to specialist agents and revises the plan when progress stalls.

### 11.6 LangGraph

LangGraph's documentation includes a plan-and-execute agent that many teams use as a starting point. A planner node writes the steps an executor node runs them and a replanner node decides whether to finish or update the plan.

### 11.7 Production architecture

These systems share a common shape: a planning call that commits to a sequence an execution layer that runs each step against real tools and a check after each step that decides whether the result is good enough or the plan needs revising. Several of them also show the plan to a human before execution which is easy because the plan is a concrete artifact.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a research agent that plans out which sources to check for a given question such as a search engine an internal wiki and a database then executes each lookup and synthesizes a final answer with citations.

### 12.2 Step-by-step implementation

1. Write a planner prompt that outputs a JSON list of steps each naming a source to check
2. Implement mock or real connectors for each source the plan can reference
3. Build an executor that runs each step and stores the result alongside its source
4. Add a check that flags a step as failed if its result is empty or clearly off-topic
5. Add a replan call that regenerates remaining steps when a failure is flagged
6. Write a synthesis step that produces a final answer citing which source backed each claim

### 12.3 Production-ready approach

In production persist the plan and each step's result to a database as they are produced so a crashed run can resume from the last completed step instead of restarting the whole plan from scratch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A planner that outputs steps referencing tools that do not exist
- An executor that silently swallows a failed step instead of surfacing it

### 13.2 Debugging techniques

- Log the raw plan before execution starts so a bad plan is visible immediately
- Replay a single failed step in isolation with the same inputs to reproduce the bug

### 13.3 Monitoring

- Track how often replanning is triggered since a high rate usually means the planner prompt needs work
- Track per-step latency to spot a consistently slow tool

### 13.4 Logging

- Log the full plan every step's result and every replan event with timestamps
- Correlate logs by a single run ID so a full task can be reconstructed end to end

### 13.5 Security

- Validate that planned steps only call tools the agent is actually authorized to use
- Sanitize any user-provided values before they are inserted into a tool call generated from the plan

### 13.6 Cost optimization

- Use a cheaper model for the executor's routine steps and reserve the strongest model for planning and replanning
- Cache plans for goals that repeat often such as recurring report requests

---

## 14. Summary

### 14.1 Key takeaways

- Plan-and-Execute splits an agent's work into a planning phase and an execution phase
- The plan is a concrete inspectable artifact not hidden reasoning
- Replanning handles the cases where reality does not match the original plan

### 14.2 Important points to remember

- Independent steps in a plan can run in parallel that ReAct cannot easily do
- A bad plan is a single point of failure so validate it before executing
- The next lesson Reflection Pattern looks at how an agent critiques and improves its own output after execution finishes.

### 14.3 Quick revision

Plan-and-Execute means writing the full plan before doing any of the work then executing that plan step by step replanning only when needed. It trades some of ReAct's per-step adaptability for lower cost parallel execution and a plan that is easy to inspect and debug. The next lesson Reflection Pattern looks at how an agent reviews and improves its own output after the work is done.

---

![A diagram pointing from this lesson Plan-and-Execute to the next lesson Reflection Pattern](../images/plan-and-execute/1785915015085-438105945.png)

*Next up: teaching the agent to critique its own work.*

