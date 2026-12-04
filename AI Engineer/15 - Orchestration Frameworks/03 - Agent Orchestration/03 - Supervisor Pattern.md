# Supervisor Pattern

*AI Engineer › Orchestration Frameworks › Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/supervisor-pattern

The previous module covered workflow patterns: sequential parallel conditional human-in-the-loop event-driven and state machine workflows. This module covers multi-agent patterns ways to coordinate several agents working together. We start with the supervisor pattern the most common way to organize a team of agents under one coordinating agent.

![A supervisor agent assigning tasks to three worker agents and collecting their results](../images/supervisor-pattern/1785915037534-634885092.png)

*A supervisor agent delegates subtasks to specialized workers and combines their results into one answer.*

---

## 1. Introduction

### 1.1 What is it?

The supervisor pattern is a multi-agent design where one agent the supervisor receives the overall task breaks it into pieces and hands those pieces to other agents. The supervisor does not do the specialized work itself. It decides who does what watches the results come back and puts them together into one final answer.

### 1.2 Why does it exist?

A single agent trying to do everything research write code check facts format output ends up with a long and messy prompt that tries to cover too many jobs at once. The supervisor pattern exists because splitting that work across focused agents each with a narrow job and a short prompt produces more reliable results. The supervisor's only job is coordination that keeps its own logic simple too.

### 1.3 Why should you learn it?

Almost every production multi-agent system you will build or read about uses some form of supervisor. It is the default starting point when a single agent is not enough. Learning this pattern first gives you the vocabulary and mental model for every other multi-agent pattern in this module since most of them are variations on how the supervisor delegates and how workers report back.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A newsroom editor**
> 
> Think of a newsroom. A story breaks and the editor does not go write it take the photos and fact check it alone. The editor assigns a reporter to write the draft a photographer to get images and a fact checker to verify claims. The editor reviews everything that comes back asks for a rewrite if a section is weak and then publishes the final piece. The editor is a supervisor coordinating specialists exactly the role a supervisor agent plays over its worker agents.

### 2.2 Business problem

> 💡 **One agent trying to do too much**
> 
> A company builds an agent to handle customer support tickets. At first it just answers questions. Then it needs to look up order status issue refunds and escalate abuse cases. One giant prompt covering all of this becomes hard to test hard to debug and prone to mixing up instructions between tasks. Splitting refund handling order lookup and escalation into separate agents under a supervisor solves this cleanly each agent stays small and testable.

### 2.3 Why this concept is needed

> 💡 **Coordination has to live somewhere**
> 
> Once you have more than one agent something has to decide which agent handles which part of a request and in what order. Without a clear coordinator agents either step on each other's work or nobody picks up a piece of the task. The supervisor pattern gives that coordination role an explicit owner instead of leaving it implicit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Supervisor | The coordinating agent that receives the task and delegates work |
| Worker agent | A specialist agent that performs one kind of subtask |
| Delegation | The act of the supervisor assigning a subtask to a worker |
| Routing decision | The supervisor's choice of which worker should handle a given piece of work |
| Synthesis | Combining worker outputs into one coherent final answer |
| Escalation | A worker returning control to the supervisor when it cannot complete its subtask |

### 3.2 Fundamental principles

A single agent handles a request start to finish with one prompt covering every case. A supervisor-coordinated system splits the same request across specialists each with a narrower prompt built for one kind of work. The supervisor's prompt is also narrow it only needs to know how to route and how to combine not how to do the specialized work itself. This separation is what keeps each individual prompt manageable as the system grows.

![Single agent doing everything compared with a supervisor routing work to specialists](../images/supervisor-pattern/1785915039763-803350673.png)

*A single agent handling every step differs from a supervisor that routes each step to a focused specialist.*

### 3.3 Important components

- The supervisor's decision logic that reads the task and current state to pick the next worker
- The set of worker agents each scoped to a narrow responsibility
- A shared state or message history that workers and the supervisor both read and write
- A termination condition that tells the supervisor when the overall task is done
- A synthesis step that turns worker outputs into the final response

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From request to final answer**
> 
> - The supervisor receives the incoming task and reads its full context.
> - It decides whether the task needs one worker or several and in what order.
> - It sends a clear scoped instruction to the chosen worker agent.
> - The worker executes its subtask using its own tools if needed and returns a result.
> - The supervisor checks the result against the original goal.
> - If more work is needed it repeats delegation with the next worker.
> - Once all needed subtasks are complete it synthesizes the results into one final answer.

### 4.2 Internal processing

Internally the supervisor treats each incoming task as a small planning problem. It does not need a full planner most implementations use a straightforward decision step: given the task and what has been done so far pick the next worker or decide the task is finished. This loop repeats until the supervisor judges the goal met then it moves to combining results instead of delegating again.

![Flow from incoming task through decomposition worker execution result collection and synthesis](../images/supervisor-pattern/1785915041674-216113847.png)

*The supervisor reads the task decomposes it delegates to workers collects their output and synthesizes the final answer.*

### 4.3 Data flow

Data moves through the supervisor pattern in three clear stages. The task input arrives at the supervisor first. It gets split and routed to the relevant workers whose outputs flow back to the supervisor rather than directly to the caller. The supervisor then merges those outputs into the final response that actually reaches the user.

![Task input flowing into decomposition delegation and synthesis stages](../images/supervisor-pattern/1785915043415-979960918.png)

*Task input moves through decomposition delegation to workers and synthesis into the final output.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full system the supervisor sits between the client request and a set of worker agents each of which may call its own tools. The supervisor typically reads and writes to a shared memory or trace store so that context carries across delegation steps connecting to the concepts covered in the Memory Patterns module and the Tool Usage Patterns module elsewhere in this course.

![End-to-end architecture showing client supervisor shared memory worker agents tool calls and final response](../images/supervisor-pattern/1785915045321-205036280.png)

*The supervisor coordinates workers that call tools and read shared memory then returns one final response to the client.*

### 5.2 Component interaction

- Next lesson Manager-Worker Pattern refines this same idea with a stricter management hierarchy between the manager and its workers
- The Workflow Patterns module's Conditional Routing lesson covers single-agent branching logic that is the simpler ancestor of supervisor-level routing decisions
- The Memory Patterns module explains how shared state persists across the supervisor's delegation steps so workers do not lose context

### 5.3 Scalability considerations

As the number of worker agents grows the supervisor's routing decision gets harder to keep accurate since it has to know enough about every worker to pick correctly. Teams handle this by grouping workers into categories first and routing to a category before picking a specific worker or by giving the supervisor a compact directory of worker capabilities instead of full descriptions. Running independent workers in parallel rather than one at a time is the other major scaling lever.

### 5.4 Where it fits in production

The supervisor pattern is usually the entry point of a production multi-agent system. Incoming requests hit the supervisor first and everything else workers tools memory sits behind it. This makes the supervisor a natural place to add logging rate limiting and safety checks since every request passes through it exactly once before fanning out.

---

## 6. Examples

### 6.1 Beginner example

A supervisor for a homework helper has two workers: a math worker and a writing worker. The supervisor reads the student's question checks whether it is a math problem or a writing question sends it to the matching worker and returns that worker's answer directly no merging needed since only one worker runs.

### 6.2 Intermediate example

A supervisor for a trip-planning assistant has a flights worker a hotels worker and a budget worker. For a single request like plan a weekend trip under a fixed budget the supervisor calls the flights and hotels workers in parallel then sends both results to the budget worker to check they fit the limit then synthesizes a final itinerary from all three outputs.

### 6.3 Real-world production example

> 💡 **Engineering assistant with a supervisor**
> 
> A code-review assistant used inside an engineering team runs a supervisor that routes incoming pull requests to a style-checking worker a security-scanning worker and a test-coverage worker. Each worker returns findings independently. The supervisor merges them into one review comment ranks issues by severity and only escalates to a human reviewer if the security worker flags something critical. This mirrors how real code review assistants are structured in production.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal supervisor pattern implementation.
# The supervisor routes a task to one of several worker functions,
# then synthesizes a final answer from whatever workers ran.

from dataclasses import dataclass, field
from typing import Callable


@dataclass
class WorkerResult:
    worker_name: str
    output: str


class Worker:
    """A single-purpose worker agent."""

    def __init__(self, name: str, handles: Callable[[str], bool], run: Callable[[str], str]):
        self.name = name
        self.handles = handles  # decides if this worker can handle the task
        self.run = run          # does the actual work

    def can_handle(self, task: str) -> bool:
        return self.handles(task)

    def execute(self, task: str) -> WorkerResult:
        output = self.run(task)
        return WorkerResult(worker_name=self.name, output=output)


class Supervisor:
    """Routes tasks to workers and synthesizes their results."""

    def __init__(self, workers: list[Worker]):
        self.workers = workers

    def choose_workers(self, task: str) -> list[Worker]:
        # In a real system this would be an LLM call reasoning over
        # the task and the list of worker capabilities. Here we use
        # simple predicates to keep the example runnable offline.
        return [w for w in self.workers if w.can_handle(task)]

    def synthesize(self, results: list[WorkerResult]) -> str:
        if not results:
            return "No worker could handle this task."
        lines = [f"[{r.worker_name}] {r.output}" for r in results]
        return "Final answer combining worker outputs:\n" + "\n".join(lines)

    def handle(self, task: str) -> str:
        chosen = self.choose_workers(task)
        results = [w.execute(task) for w in chosen]
        return self.synthesize(results)


def build_demo_supervisor() -> Supervisor:
    math_worker = Worker(
        name="math_worker",
        handles=lambda t: any(c.isdigit() for c in t),
        run=lambda t: "Computed result: 42",
    )
    writing_worker = Worker(
        name="writing_worker",
        handles=lambda t: "write" in t.lower() or "essay" in t.lower(),
        run=lambda t: "Drafted a short paragraph on the requested topic.",
    )
    return Supervisor(workers=[math_worker, writing_worker])


if __name__ == "__main__":
    supervisor = build_demo_supervisor()

    task_a = "What is 6 times 7?"
    task_b = "Write a short essay about the ocean"

    print(supervisor.handle(task_a))
    print(supervisor.handle(task_b))

```

Expected output:

```text
Final answer combining worker outputs:
[math_worker] Computed result: 42
Final answer combining worker outputs:
[writing_worker] Drafted a short paragraph on the requested topic.
```

The math worker returns a fixed string because it is only a stand-in. In a real system each run function would call a model or a tool.

### 7.2 Code explanation

- Worker wraps a capability check and a run function keeping each worker's job narrow and testable on its own
- Supervisor.choose_workers plays the role of the routing decision in production this would be an LLM call instead of simple predicates
- Supervisor.handle runs the full loop: choose workers execute them synthesize their output into one answer
- The demo builds two workers with clearly separate responsibilities mirroring how real supervisor systems keep worker scopes narrow

### 7.3 Best coding practices

- Keep each worker's responsibility narrow enough to describe in one sentence
- Give the supervisor a compact structured list of worker capabilities rather than free-form descriptions
- Log every routing decision so you can debug why a task went to the wrong worker
- Make synthesis a separate testable step instead of folding it into the routing logic

### 7.4 The same pattern in LangGraph

The version above routes once. Real supervisors usually loop: after every worker finishes control returns to the supervisor which decides the next worker or decides to stop. The LangGraph graph below shows that loop. A stub function stands in for the supervisor LLM so the code runs without an API key. Notice the rounds counter which stops a confused supervisor from looping forever.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END


class TeamState(TypedDict):
    task: str
    notes: Annotated[list[str], operator.add]
    next_worker: str
    rounds: int


def fake_supervisor_llm(task: str, notes: list[str]) -> str:
    if not any(n.startswith("research:") for n in notes):
        return "researcher"
    if not any(n.startswith("draft:") for n in notes):
        return "writer"
    return "FINISH"


def supervisor(state: TeamState) -> dict:
    if state["rounds"] >= 5:
        return {"next_worker": "FINISH"}
    choice = fake_supervisor_llm(state["task"], state["notes"])
    return {"next_worker": choice, "rounds": state["rounds"] + 1}


def researcher(state: TeamState) -> dict:
    return {"notes": ["research: UPI handled over 18 billion transactions in a single month in 2025"]}


def writer(state: TeamState) -> dict:
    fact = state["notes"][-1].removeprefix("research: ")
    return {"notes": [f"draft: Quick summary for the team. {fact}."]}


builder = StateGraph(TeamState)
builder.add_node("supervisor", supervisor)
builder.add_node("researcher", researcher)
builder.add_node("writer", writer)
builder.add_edge(START, "supervisor")
builder.add_conditional_edges(
    "supervisor",
    lambda state: state["next_worker"],
    {"researcher": "researcher", "writer": "writer", "FINISH": END},
)
builder.add_edge("researcher", "supervisor")
builder.add_edge("writer", "supervisor")
graph = builder.compile()

result = graph.invoke({"task": "Write a one line note on UPI growth", "notes": [], "next_worker": "", "rounds": 0})
for note in result["notes"]:
    print(note)
print("supervisor rounds:", result["rounds"])

```

Output:

```text
research: UPI handled over 18 billion transactions in a single month in 2025
draft: Quick summary for the team. UPI handled over 18 billion transactions in a single month in 2025.
supervisor rounds: 3
```

To use a real model replace fake_supervisor_llm with a call that asks the model to return one of researcher writer or FINISH as structured output. The conditional edge map still limits it to those three choices.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for building supervisor style graphs with an explicit supervisor node and conditional edges. LangChain also publishes a small langgraph-supervisor package with a ready made helper.
- CrewAI whose hierarchical process adds a manager agent that delegates tasks to the crew members.
- AutoGen whose group chat teams such as SelectorGroupChat use a model to pick which agent speaks next. Microsoft now steers new projects towards Microsoft Agent Framework which brings AutoGen and Semantic Kernel together.
- The OpenAI Agents SDK where a manager agent can call other agents as tools with agent.as_tool() or pass the conversation to them with handoffs.

### 8.2 Frameworks

- LangGraph for graph-based orchestration with full control over state and routing
- CrewAI for a higher-level role-based framework where the hierarchy is configured declaratively
- Semantic Kernel or Microsoft Agent Framework for teams already invested in the Microsoft and Azure ecosystem
- The OpenAI Agents SDK for a light Python setup where the manager keeps control and calls specialists as tools

### 8.3 Tools

- Tracing tools like LangSmith or Langfuse to see every routing decision the supervisor made
- A prompt versioning tool to track changes to the supervisor's routing prompt over time
- A simple worker registry even a config file listing each worker's name and capability description

### 8.4 When to use each

- Use LangGraph when you need fine control over state and conditional routing logic
- Use CrewAI when you want a faster setup with sensible defaults for hierarchical teams
- Use a hand-rolled supervisor like the code above when you have very few workers and want to avoid a framework dependency

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each worker prompt stays small and focused that makes it easier to test and debug
- New capabilities can be added by introducing a new worker without rewriting existing ones
- The supervisor gives you one place to add logging safety checks and rate limits

### 9.2 Drawbacks

- The supervisor becomes a single point of failure if its routing logic breaks the whole system stalls
- Extra round trips between supervisor and workers add latency compared to a single agent
- Routing mistakes are a new failure mode that does not exist in single-agent systems

### 9.3 Trade-offs

- More workers mean better specialization but a harder routing decision for the supervisor
- A smarter more capable supervisor model costs more per request than a simple rule-based router
- Tight worker scopes improve reliability per worker but increase the total number of components to maintain

### 9.4 Common mistakes

- Letting the supervisor also do specialized work itself blurring the separation of concerns
- Giving workers overlapping responsibilities that confuses the routing decision
- Skipping the synthesis step and just concatenating raw worker output for the user
- Not logging routing decisions making failures hard to diagnose after the fact

---

## 10. Best Practices

### 10.1 Industry standards

- Describe each worker's capability in a short structured format the supervisor can reason over reliably
- Keep the supervisor's own prompt limited to routing and synthesis instructions nothing else
- Version and test the supervisor's routing prompt the same way you would test application code

### 10.2 Optimization techniques

- Run independent workers in parallel instead of sequentially whenever their subtasks do not depend on each other
- Cache routing decisions for repeated or near-identical incoming tasks
- Use a smaller cheaper model for routing and reserve the larger model for the workers that need it

### 10.3 Performance recommendations

- Set a maximum number of delegation rounds so a confused supervisor cannot loop forever
- Track end-to-end latency per request not just per worker since round trips add up
- Add a timeout per worker call so one slow worker cannot stall the entire response

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's engineering blog describes its multi-agent Research feature: a lead agent plans the research and starts several subagents in parallel to search different angles. The lead agent then combines what they found into one answer. This is a direct public example of the supervisor pattern.

### 11.2 Microsoft

Microsoft's open source AutoGen framework includes group chat teams where a selector or manager decides which agent speaks next. The same idea carries into Microsoft Agent Framework which offers orchestration patterns for teams of agents.

### 11.3 Klarna

LangChain has published a customer story on Klarna's AI assistant for customer support which is built on LangGraph. Klarna has also said publicly that the assistant handled about two thirds of its customer service chats in its first month. The public material does not detail every internal agent so treat it as an example of LangGraph orchestration at scale rather than a blueprint.

### 11.4 Replit

LangChain's case study on Replit Agent describes a multi-agent design with a manager agent that oversees editor agents and a verifier agent that checks the work. The user stays in the loop to approve key steps.

### 11.5 Salesforce

Salesforce Agentforce uses a reasoning engine that classifies each customer request into a topic and then runs the instructions and actions configured for that topic. The topic choice plays the supervisor's routing role.

### 11.6 LangChain

LangChain maintains the open source langgraph-supervisor library on GitHub. It wraps exactly this pattern: you pass a list of worker agents and a model and it builds a supervisor that hands work to them and collects their results.

### 11.7 Production architecture

Across these examples the common shape is the same: one coordinating layer receives the request a small set of specialists handle narrow pieces of it and the coordinator is responsible for combining results and deciding when the task is complete.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a supervisor for a simple research assistant. The supervisor should route a user's question to either a summarizer worker for questions about a given piece of text or a fact-lookup worker for questions asking for a specific fact then return a clean final answer.

### 12.2 Step-by-step implementation

1. Define the summarizer worker and the fact-lookup worker as separate functions or classes with narrow responsibilities
2. Write a routing function on the supervisor that inspects the incoming question and picks the matching worker
3. Call the chosen worker and capture its raw output
4. Write a synthesis function that turns the raw worker output into a clean user-facing answer
5. Add a fallback path for questions that match no worker returning a clear message instead of failing silently
6. Add logging that records which worker handled each question for later debugging

### 12.3 Production-ready approach

For a production version replace the rule-based routing function with an LLM call that reasons over a structured list of worker capabilities. Add retries around each worker call a timeout per worker and structured tracing so you can replay exactly how a given request was routed and synthesized.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The supervisor routes a task to the wrong worker because capability descriptions overlap
- A worker never returns because there is no timeout stalling the whole request
- Synthesis silently drops a worker's output when its result is empty or malformed

### 13.2 Debugging techniques

- Log the supervisor's routing decision and its reasoning for every request
- Replay a failed request against just the routing step to see if delegation or execution went wrong
- Test each worker in isolation before testing the full supervisor loop

### 13.3 Monitoring

- Track how often each worker gets selected a sudden shift can signal a routing regression
- Monitor per-worker latency and error rate separately not just the overall request time
- Alert when the supervisor hits its maximum delegation round limit unusually often

### 13.4 Logging

- Log the original task the chosen worker the worker's raw output and the final synthesized answer together
- Include a request ID that ties the supervisor's decision to each worker's execution trace
- Avoid logging sensitive user data in plain text redact before storing

### 13.5 Security

- Validate that a worker only receives the specific slice of data it needs not the entire conversation history
- Treat worker output as untrusted input before it reaches the synthesis step especially if a worker calls external tools
- Rate limit at the supervisor level so a single client cannot fan out excessive worker calls

### 13.6 Cost optimization

- Use a cheaper model for the supervisor's routing decision and reserve stronger models for workers doing hard reasoning
- Skip calling a worker entirely when the supervisor can confidently answer a trivial request itself
- Cache worker outputs for identical repeated subtasks within a session

---

## 14. Summary

### 14.1 Key takeaways

- The supervisor pattern puts one coordinating agent in charge of delegation and synthesis
- Workers stay narrow and focused that makes the whole system easier to build and debug
- The supervisor is also a single point of failure and a natural place for logging and safety checks

### 14.2 Important points to remember

- Keep worker capability descriptions distinct so routing decisions stay accurate
- Always include a synthesis step rather than returning raw worker output
- Set limits on delegation rounds and per-worker timeouts to keep the system bounded
- The next lesson Manager-Worker Pattern builds directly on this idea with a stricter hierarchy

### 14.3 Quick revision

The supervisor pattern is the default way to coordinate multiple agents: one supervisor receives the task delegates pieces of it to narrow worker agents and synthesizes their results into a final answer. It trades some latency and a new failure mode routing mistakes for better specialization and easier debugging per component. The next lesson looks at the manager-worker pattern a closer more hierarchical relationship between a manager and its workers.

![This lesson Supervisor Pattern leads to the next lesson Manager-Worker Pattern](../images/supervisor-pattern/1785915047279-704740820.png)

*Next lesson: Manager-Worker Pattern.*

