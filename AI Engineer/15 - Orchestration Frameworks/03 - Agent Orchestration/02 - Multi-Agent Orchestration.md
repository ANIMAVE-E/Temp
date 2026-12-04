# Multi-Agent Orchestration

*AI Engineer › Orchestration Frameworks › Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/multi-agent-orchestration

The previous lesson covered single-agent orchestration: one model in a tool calling loop. This lesson covers multi-agent orchestration: several agents each with its own instructions and tools working on one goal under a clear coordination plan. You will see the main ways to connect agents and when the extra cost is worth it.

![A goal genuinely too broad for any one specialized agent alone multi-agent orchestration coordinating several distinct specialized agents together each agent contributing its own real expertise toward one shared combined goal](../images/multi-agent-orchestration/1785998493623-716041878.png)

*This is exactly what multi-agent orchestration provides: coordinating several distinct specialized agents together toward one shared combined goal.*

---

## 1. Introduction

### 1.1 What is it?

Multi-agent orchestration is the design of a system where two or more agents cooperate on one task. Each agent is a full agent loop with its own system prompt and its own tool set and often its own model. The orchestration decides three things: who works on which part and in what order or in parallel and how their results are combined into one answer.

### 1.2 Why does it exist?

A single agent works well until its prompt and tool list get too big. When one agent must search the web and query a database and write legal text and check security rules its instructions start to conflict and it picks the wrong tools more often. Splitting the work gives each agent a short focused prompt and only the tools it needs. Independent parts can also run in parallel. Each agent then works with a smaller and cleaner context.

### 1.3 Why should you learn it?

Multi-agent systems are popular in demos and also easy to get wrong. They cost more and fail in new ways: agents lose context when they pass work to each other and they can loop or contradict each other. Knowing the main topologies and their trade offs helps you choose one only when it beats a single agent on your own evaluation. The rest of this module goes deeper into specific designs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a CA firm handling a company audit. The partner splits the job. One team checks GST returns and another checks payroll and a third checks fixed assets. They work at the same time with their own tools and files. The partner then reviews their findings and signs one audit report. The partner is the orchestrator and the teams are specialist agents.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A consulting startup built one agent to write market research reports. It had fifteen tools and a very long prompt. It often skipped the fact check step and mixed data from different years. The team split it into a researcher with search tools and an analyst with a SQL tool and a writer with no tools that could only use checked notes. Reports improved on their review checklist. Token use also went up by several times so they kept the single agent for short questions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The single agent from the previous lesson is the right default. Multi-agent orchestration is needed when one agent's job covers several separate skills with different tools or when parts of the task can run in parallel or when you want one agent to review another's work.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Specialist agent | An agent with a narrow role and its own prompt and tools such as researcher or SQL analyst |
| Orchestrator | The code or agent that decides which agent works next and combines results |
| Topology | The shape of the connections between agents: pipeline or parallel or orchestrator with workers or handoff chain |
| Task decomposition | Splitting the goal into parts that match the specialists |
| Shared state | The data all agents can read and write such as notes or a message log |
| Result synthesis | Combining the specialists' outputs into one consistent answer |

### 3.2 Fundamental principles

There are four common topologies. A pipeline passes work through agents in a fixed order such as research then check then write. Parallel specialists work on the same input at the same time and their results are merged as in fan-in and fan-out. An orchestrator with workers has a central agent that decides at run time which worker to call next. A handoff chain lets the active agent pass full control to another agent. Supervisor and Planner-Executor and Agent Handoffs later in this module each go deep on one of these. This lesson is about choosing between them.

![Single-Agent Orchestration covered in the previous lesson having one agent handling every aspect alone compared with Multi-Agent Orchestration having several distinct specialized agents coordinating together](../images/multi-agent-orchestration/1785998495928-163693834.png)

*This comparison shows exactly how multi-agent orchestration extends single-agent orchestration to genuinely broader more specialized goals.*

### 3.3 Important components

- Specialist agents each with a short prompt and a small tool set.
- An orchestrator that is either fixed code or a model that routes work.
- Shared state or structured messages for passing results between agents.
- A synthesis step that combines outputs and resolves conflicts.
- Global limits on total turns and tokens across all agents.
- Tracing that shows which agent did what.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The orchestrator receives the goal and splits it into parts.
> - It assigns each part to a specialist. Independent parts can run in parallel.
> - Each specialist runs its own agent loop with its own tools and returns a structured result.
> - The orchestrator checks the results. It may send a part back for more work or call another specialist.
> - When all parts are done the orchestrator or a writer agent combines the results into one answer.
> - Global limits stop the run if agents loop or the budget is used up.

### 4.2 Internal processing

Each specialist sees only its own prompt and the input the orchestrator gives it. That is the main benefit and also the main risk. A focused context helps the specialist do its part well. But anything the orchestrator forgets to pass is invisible to it. So the messages between agents must carry the goal and the constraints and the relevant results and not just a one line summary. Every agent call is also a full model call so a team of four agents with five turns each can make twenty or more model calls for one request.

![A complex goal genuinely needs multiple distinct areas of expertise several specialized agents getting coordinated each handling its own specific part of the goal checking if the individual agents' contributions combine into one coherent complete result the multi-agent system delivering a complete result better than any single agent alone if yes poorly coordinated agents producing conflicting or incomplete results if no](../images/multi-agent-orchestration/1785998497600-716321726.png)

*This flow is exactly the practical process behind coordinating several specialized agents toward one shared complex goal.*

### 4.3 Data flow

Data moves through the shared state or through structured messages. A good pattern is for each specialist to write a named field such as context or numbers or draft. The orchestrator reads these fields to decide what is missing. Raw tool outputs stay inside the specialist that fetched them and only condensed results go back. This keeps the orchestrator's context small.

![Why multi-agent orchestration matters for genuinely broad specialized goals including some goals genuinely needing distinct expertise that no single agent handles equally well letting each agent specialize deeply rather than being a generalist handling everything and extending Single-Agent Orchestration covered in the previous lesson to genuinely broader goals](../images/multi-agent-orchestration/1785998499522-167316878.png)

*Recognizing these benefits together is exactly why multi-agent orchestration matters for goals genuinely spanning distinct expertise areas.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production a multi-agent system is usually one service with one run ID. The orchestrator and the specialists share a trace so you can follow the work across agents. The shared state is checkpointed. Each specialist has its own tool permissions so the writer cannot run SQL and the analyst cannot send emails. A global budget caps total tokens and turns per run.

![A broad goal entering a multi-agent coordination layer the goal getting divided among several specialized agents based on their distinct expertise each specialized agent contributing its own part toward the shared overall goal contributions combining into one coherent complete result reflecting every agent's real expertise](../images/multi-agent-orchestration/1785998501136-251278265.png)

*This end-to-end view is exactly how multi-agent orchestration divides a broad goal and combines specialized contributions into one coherent result.*

### 5.2 Component interaction

- The previous lesson covered single-agent orchestration. Each specialist here is one of those loops.
- The next lesson covers the Supervisor Pattern: one central agent that routes work to workers.
- Planner-Executor Pattern and Agent Handoffs follow later in this module and cover planning first and passing control between agents.
- Shared Memory at the end of this module covers how agents share knowledge without passing everything in messages.
- Fan-In / Fan-Out in Module 2 is the pattern behind parallel specialists.

### 5.3 Scalability considerations

Adding agents adds model calls. Anthropic reported that its multi-agent research system used about fifteen times more tokens than a normal chat. Coordination also gets harder as the team grows because every extra agent is another place for context to be lost. Most production systems use a small number of agents with clear roles rather than large teams.

### 5.4 Where it fits in production

Multi-agent orchestration fits broad tasks with clearly separate parts: research reports that need search and data analysis and writing or contract review by legal and finance and security reviewers or coding tasks split into planning and coding and testing.

---

## 6. Examples

### 6.1 Beginner example

A pipeline of three specialists. Each agent has its own instructions and tools and adds one named field to the shared task. The writer only uses checked facts.

```python
from dataclasses import dataclass
from typing import Callable


@dataclass
class Agent:
    name: str
    instructions: str
    tools: list[str]
    work: Callable[[dict], dict]


def research(task):
    return {"facts": ["UPI handled over 18 billion transactions in a single month in 2025", "NPCI runs UPI"]}


def fact_check(task):
    checked = [f + " (source: NPCI monthly data)" for f in task["facts"]]
    return {"checked_facts": checked}


def write(task):
    return {"draft": "UPI is run by NPCI. " + " ".join(task["checked_facts"][:1])}


pipeline = [
    Agent("researcher", "Find facts. Do not write prose.", ["web_search"], research),
    Agent("fact_checker", "Attach a source to every fact. Drop facts without one.", ["fetch_url"], fact_check),
    Agent("writer", "Write only from checked facts.", [], write),
]

task = {"topic": "UPI growth"}
for agent in pipeline:
    output = agent.work(task)
    task.update(output)
    print(f"{agent.name:<13} tools={agent.tools} added {list(output)}")
print(task["draft"])
```

Running the file prints this output.

```text
researcher    tools=['web_search'] added ['facts']
fact_checker  tools=['fetch_url'] added ['checked_facts']
writer        tools=[] added ['draft']
UPI is run by NPCI. UPI handled over 18 billion transactions in a single month in 2025 (source: NPCI monthly data)
```

### 6.2 Intermediate example

Parallel specialists review a vendor contract at the same time. The synthesis rule picks the highest risk and says which agent drove it.

```python
import asyncio


async def legal_agent(contract):
    await asyncio.sleep(0.1)
    return {"agent": "legal", "risk": "high" if "unlimited liability" in contract else "low"}


async def finance_agent(contract):
    await asyncio.sleep(0.2)
    return {"agent": "finance", "risk": "medium" if "advance payment" in contract else "low"}


async def security_agent(contract):
    await asyncio.sleep(0.1)
    return {"agent": "security", "risk": "low" if "ISO 27001" in contract else "high"}


async def review(contract):
    reviews = await asyncio.gather(legal_agent(contract), finance_agent(contract), security_agent(contract))
    order = {"low": 0, "medium": 1, "high": 2}
    worst = max(reviews, key=lambda r: order[r["risk"]])
    for r in reviews:
        print(f"{r['agent']:<9} {r['risk']}")
    print(f"overall: {worst['risk']} (driven by {worst['agent']})")


asyncio.run(review("Vendor asks 30 percent advance payment. Vendor is ISO 27001 certified."))
```

Running the file prints this output.

```text
legal     low
finance   medium
security  low
overall: medium (driven by finance)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic described its multi-agent research system in a public engineering post. A lead agent built on Claude Opus 4 plans the research and starts subagents built on Claude Sonnet 4 that search in parallel. On Anthropic's internal research evaluation this setup did 90.2 percent better than a single Claude Opus 4 agent. The post also notes the high token cost and says the approach suits valuable tasks with lots of parallel work.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below builds an orchestrator with three specialist agents in LangGraph. The orchestrator node routes to a specialist based on what is still missing in the shared notes. Every specialist returns to the orchestrator after its turn. A turn limit stops the run if routing goes wrong. Each specialist function stands in for a full agent loop so the example runs offline.

```python
from typing import Literal, TypedDict

from langgraph.graph import END, START, StateGraph


class TeamState(TypedDict):
    question: str
    notes: dict
    log: list[str]
    turns: int


AGENT_TOOLS = {
    "researcher": ["search_docs"],
    "analyst": ["run_sql"],
    "writer": [],
}


def researcher(state):
    notes = {**state["notes"], "context": "Q3 churn rose after the price change in July"}
    return {"notes": notes, "log": state["log"] + ["researcher: found context"]}


def analyst(state):
    notes = {**state["notes"], "numbers": "churn 4.1 percent in Q2 and 6.3 percent in Q3"}
    return {"notes": notes, "log": state["log"] + ["analyst: ran churn query"]}


def writer(state):
    n = state["notes"]
    notes = {**n, "answer": f"{n['numbers']}. Likely cause: {n['context']}."}
    return {"notes": notes, "log": state["log"] + ["writer: drafted answer"]}


def orchestrator(state):
    return {"turns": state["turns"] + 1}


def route(state) -> Literal["researcher", "analyst", "writer", "__end__"]:
    notes = state["notes"]
    if state["turns"] > 6 or "answer" in notes:
        return END
    if "context" not in notes:
        return "researcher"
    if "numbers" not in notes and "churn" in state["question"]:
        return "analyst"
    return "writer"


team = StateGraph(TeamState)
team.add_node("orchestrator", orchestrator)
for name, fn in [("researcher", researcher), ("analyst", analyst), ("writer", writer)]:
    team.add_node(name, fn)
    team.add_edge(name, "orchestrator")
team.add_edge(START, "orchestrator")
team.add_conditional_edges("orchestrator", route)
app = team.compile()

result = app.invoke({"question": "Why did churn go up last quarter?", "notes": {}, "log": [], "turns": 0})
for line in result["log"]:
    print(line)
print("orchestrator turns:", result["turns"])
print("answer:", result["notes"]["answer"])
print("tools per agent:", AGENT_TOOLS)
```

Running the file prints this output.

```text
researcher: found context
analyst: ran churn query
writer: drafted answer
orchestrator turns: 4
answer: churn 4.1 percent in Q2 and 6.3 percent in Q3. Likely cause: Q3 churn rose after the price change in July.
tools per agent: {'researcher': ['search_docs'], 'analyst': ['run_sql'], 'writer': []}
```

### 7.2 Code explanation

- TeamState holds the question and the shared notes and a work log and a turn counter.
- Each specialist writes one named field: context or numbers or answer. In a real system each one would be its own agent loop with its own model calls.
- AGENT_TOOLS shows the separation of tools. Only the analyst may run SQL and the writer has no tools.
- route reads the notes and picks the next specialist. It skips the analyst when the question does not need numbers.
- Every specialist has an edge back to the orchestrator so control always returns to one place.
- The turns check is a global limit across all agents and protects against routing loops.

### 7.3 Best coding practices

- Give each agent one clear role and only the tools that role needs.
- Pass structured results with the goal and constraints and not just short summaries.
- Keep one place that decides who works next.
- Set global limits on turns and tokens for the whole team.
- Compare against a single agent on the same evaluation set before you ship.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph: build any topology as a graph with shared state and conditional routing.
- CrewAI: define agents with roles and goals and group them into crews that run tasks in sequence or under a manager.
- AutoGen: Microsoft's framework for agents that talk to each other in conversations and group chats. Microsoft has since released Microsoft Agent Framework as its successor.
- OpenAI Agents SDK: supports handoffs between agents and using agents as tools for another agent.

### 8.2 Frameworks

LangGraph and CrewAI and AutoGen are covered in Module 8. LangGraph gives the most control over routing and state. CrewAI is quick for role based teams. AutoGen focuses on agents that converse. Choose the topology first and then the framework that expresses it simply.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show nested runs so each specialist's turns appear under the parent run. Without this view multi-agent bugs are very hard to find.

### 8.4 When to use each

Use a single agent when one prompt and one tool set can do the job. Use a pipeline when the stages are fixed. Use parallel specialists when parts are independent. Use an orchestrator with workers when the order of work depends on results.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each agent gets a short focused prompt and a small tool set which usually means fewer wrong tool calls.
- Independent parts run in parallel which cuts time on broad tasks.
- Tool permissions can be separated by role which improves safety.
- One agent can review another's work.

### 9.2 Drawbacks

- Many more model calls and tokens than a single agent.
- Context can be lost when work passes between agents.
- Agents can loop or contradict each other without a clear orchestrator.
- Harder to debug and to evaluate because there are more moving parts.

### 9.3 Trade-offs

Multi-agent orchestration trades cost and complexity for focus and parallelism. It pays off on broad valuable tasks with separate parts. For narrow tasks a single agent is cheaper and often just as good.

### 9.4 Common mistakes

- Building a team of agents for a task one agent can handle.
- Overlapping roles so two agents do the same work or overwrite each other.
- Passing one line summaries between agents and losing key details.
- No global turn or token limit across the team.
- Letting agents talk freely in a group chat with no rule for who speaks next.

---

## 10. Best Practices

### 10.1 Industry standards

Anthropic and OpenAI and Cognition have all published guidance that starts from a single agent and adds more agents only for clear reasons such as parallel research. Measure the gain on your own tasks before keeping the extra cost.

### 10.2 Optimization techniques

Use smaller and cheaper models for narrow specialists and a stronger model for the orchestrator or the final writer. Keep raw tool outputs inside the specialist and pass only condensed results.

### 10.3 Performance recommendations

Run independent specialists in parallel. Cap the number of agents that can run at once to stay within rate limits. Set a turn limit for each specialist and a global limit for the team.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's multi-agent research system uses an orchestrator and worker design. A lead agent plans and starts parallel subagents and then combines their findings. The public post reports large quality gains on research tasks along with about fifteen times the token use of a chat.

### 11.2 Cognition

Cognition published Don't Build Multi-Agents. It argues that splitting work across agents often loses context and that a single agent with careful context management is more reliable for many tasks. It is a useful counterpoint when deciding.

### 11.3 OpenAI Agents SDK

The OpenAI Agents SDK supports two multi-agent styles. Handoffs pass control to another agent. Agents as tools let one agent call another and get its result back while keeping control.

### 11.4 CrewAI

CrewAI is an open source Python framework where you define agents with a role and a goal and group them into a crew. Tasks run in sequence or under a manager agent.

### 11.5 Microsoft AutoGen

AutoGen from Microsoft Research made conversational multi-agent systems popular with group chats between agents. Microsoft has since introduced Microsoft Agent Framework which brings AutoGen ideas and Semantic Kernel together.

### 11.6 MetaGPT and ChatDev

MetaGPT and ChatDev are research projects that model a software company as a team of agents such as product manager and architect and engineer and tester. They show both the promise of role based teams and their high token cost.

### 11.7 Production architecture

A typical production setup has one orchestrator and a small number of specialists with separate tool permissions. All agents share one run ID and one trace. Shared state is checkpointed. Global limits cap turns and tokens per run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a three agent assistant that answers business questions about a sales CSV: a researcher that reads notes and an analyst that runs pandas queries and a writer that drafts the answer.

### 12.2 Step-by-step implementation

1. Write each specialist as a function with its own instructions and allowed tools.
2. Build the orchestrator in LangGraph with shared state and a routing function.
3. Add a global turn limit and log which agent ran on each turn.
4. Run the same ten questions through a single agent with all the tools.
5. Compare answer quality and token use and decide which design you would ship.

### 12.3 Production-ready approach

For production give every specialist its own tool permissions and turn limit. Trace the whole team under one run ID. Pass structured results between agents. Keep an evaluation set and compare with a single agent baseline after every change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is lost context: the orchestrator sends a short task to a specialist and leaves out a constraint such as only use 2025 data. Another is a routing loop where the orchestrator keeps sending the same work to the same agent because the result field it checks is never set.

### 13.2 Debugging techniques

Follow the trace across agents. For each handoff check what the specialist actually received. If the final answer is wrong find the first agent whose output was wrong and fix its input or prompt there.

### 13.3 Monitoring

Track turns and tokens per agent and per run and the time each specialist takes. Track how often runs hit the global limit. Watch quality per specialist so a weak agent does not drag down the whole team.

### 13.4 Logging

Log the run ID and the agent name on every model call and tool call. Log what each agent received and returned in structured form so you can replay one agent alone.

### 13.5 Security

Give each agent only the tools and data its role needs. An agent that reads web pages should not also be able to send payments because injected instructions in a page could reach that tool. Check permissions in the tool code and not only in prompts.

### 13.6 Cost optimization

Multi-agent runs can use many times the tokens of a single agent. Use cheaper models for narrow roles and pass condensed results and stop early when the answer is complete. Keep a single agent path for simple requests.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-agent orchestration coordinates several specialist agents on one goal.
- Main topologies: pipeline and parallel specialists and orchestrator with workers and handoff chains.
- Benefits are focus and parallelism. Costs are tokens and lost context and complexity.
- Start with a single agent and add agents only when evaluation shows a gain.

### 14.2 Important points to remember

- Give each agent one role and only the tools it needs.
- Pass structured results that carry the goal and constraints.
- Set global turn and token limits for the team.
- The next lesson covers the Supervisor Pattern: one central agent routing work to workers.

### 14.3 Quick revision

Multi-agent orchestration splits a broad goal across specialist agents and combines their results under a clear plan. It buys focus and parallelism at the cost of tokens and coordination. The next lesson covers the Supervisor Pattern where one central agent decides which worker acts next.

