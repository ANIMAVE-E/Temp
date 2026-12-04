# Shared Memory

*AI Engineer › Orchestration Frameworks › Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/shared-memory

The previous lesson covered semantic memory which stores general facts as reusable knowledge. This lesson covers shared memory. It extends memory access across several agents so they all work from the same consistent information.

![Information one agent learns during a multi-agent task made accessible to every other agent by shared memory resulting in all agents working from the same consistent information](../images/shared-memory/1785917593146-830923290.png)

*This is exactly what shared memory does: making information one agent learns accessible to every other agent working on the same task.*

---

## 1. Introduction

### 1.1 What is it?

Shared memory is a memory store that several agents can read and write. Information one agent learns becomes available to every other agent on the same task. In practice it takes two common forms. The first is shared state that a framework passes between agents in one run such as the state object of a LangGraph graph. The second is an external store such as a database or a vector store that agents in different runs or even different processes read and write under agreed keys or namespaces.

### 1.2 Why does it exist?

Shared memory exists because a multi-agent system works poorly if each agent only remembers its own private experience missing information other agents have already learned.

### 1.3 Why should you learn it?

This builds directly on collaborative agents and agent handoff covered in the Multi-Agent Patterns module giving those patterns a concrete way to actually share information.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shared project document that every team member can read and update rather than each person keeping private notes no one else sees keeps a whole team aligned. Shared memory does the same for a team of agents.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's multi-agent system had one agent repeat work another agent had already completed since neither could see what the other had learned. Adding shared memory let every agent build on what the others had already discovered.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Semantic memory covered in the previous lesson is typically scoped to one agent. Shared memory extends that same idea of reusable knowledge across every agent working together on a task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shared memory store | A memory location that several agents can access |
| Write access | An agent's permission to add or update information in shared memory |
| Read access | An agent's permission to retrieve information from shared memory |
| Blackboard | A classic AI design where specialist agents post partial results on one shared board that all can see |
| Version check | Rejecting a write if the value changed since the agent last read it (optimistic concurrency) |
| Reducer | A rule that says how two updates to the same field combine such as appending to a list instead of overwriting |

### 3.2 Fundamental principles

With private memory each agent only remembers its own experience. With shared memory every agent reads and writes one common store. This brings a new problem that private memory never has. Two agents can write the same key at nearly the same time and one update can silently erase the other. So shared memory always needs rules for who may write what and for what happens when writes collide.

![Private memory having each agent only remember its own experience compared with shared memory having every agent read and write to the same memory store](../images/shared-memory/1785917595173-999018591.png)

*This comparison shows exactly what makes shared memory valuable: every agent working from the same consistent information not isolated private experience.*

### 3.3 Important components

- A shared memory store accessible to every participating agent.
- Write operations letting an agent add or update shared information.
- Read operations letting other agents retrieve that information when needed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - One agent learns something relevant during the task.
> - Agent writes that information into shared memory.
> - Other agents read from the same shared memory as needed.
> - Every agent works from the same up-to-date information.

### 4.2 Internal processing

One agent learns something relevant writes it into shared memory other agents read from that same shared memory as needed and every agent then works from the same up-to-date information.

![One agent learning something relevant during the task agent writing that information into shared memory other agents reading from the same shared memory as needed every agent working from the same up-to-date information](../images/shared-memory/1785917596843-280280522.png)

*This flow is exactly the practical process behind keeping multiple agents aligned through shared memory.*

### 4.3 Data flow

Every shared memory design has to answer three questions. Consistency asks whether every agent sees the latest value. Access control asks which agent may read or write which part of the store. Conflict handling asks what happens when two agents write at once. Common answers are a lock around each write and a version number on each key so a stale write is rejected. Another answer is a reducer that merges updates such as appending findings to a list instead of replacing it.

![Shared memory considerations including consistency ensuring every agent sees the same information access control deciding which agents can read or write what and conflict handling managing what happens if two agents write at once](../images/shared-memory/1785917598660-391369207.png)

*Recognizing these considerations together is exactly what a developer needs to implement shared memory reliably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A multi-agent system needing every agent informed by the same progress uses a shared memory store accessible to every participating agent. Agents read and write information as the task progresses and every agent stays aligned on the same consistent information.

![A multi-agent system needing every agent informed by the same progress shared memory store accessible to every participating agent agents reading and writing information as the task progresses every agent staying aligned on the same consistent information](../images/shared-memory/1785917600514-898761126.png)

*This end-to-end view is exactly how shared memory fits into a real multi-agent system needing consistent aligned progress.*

### 5.2 Component interaction

- The next lesson covers retrieval memory pulling relevant memory into context when it is needed.
- This builds directly on collaborative agents and agent handoff both covered in the Multi-Agent Patterns module.
- It also connects to semantic memory covered in the previous lesson extending general knowledge storage across multiple agents.

### 5.3 Scalability considerations

As more agents share the same memory store clear conflict handling becomes essential preventing two agents from overwriting each other's updates unexpectedly.

### 5.4 Where it fits in production

Production multi-agent systems use shared memory for tasks like collaborative research coordinated multi-step workflows and any scenario where agents need to build on each other's progress.

---

## 6. Examples

### 6.1 Beginner example

Two agents sharing one store. A research agent writes a finding and a writer agent reads it to draft a report.

### 6.2 Intermediate example

Several agents running in parallel and adding findings to the same shared list. In LangGraph the shared memory is the graph state. A reducer (operator.add) tells the graph to append each agent's findings instead of letting the last writer win. The example below runs offline with no LLM so you can see the mechanism alone.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph


class TeamState(TypedDict):
    question: str
    findings: Annotated[list[str], operator.add]
    report: str


def market_agent(state: TeamState):
    return {"findings": ["market: tier 2 cities drive most new UPI users"]}


def risk_agent(state: TeamState):
    return {"findings": ["risk: fraud complaints rose with volume"]}


def writer_agent(state: TeamState):
    lines = "; ".join(sorted(state["findings"]))
    return {"report": f"{state['question']} -> {lines}"}


graph = StateGraph(TeamState)
graph.add_node("market", market_agent)
graph.add_node("risk", risk_agent)
graph.add_node("writer", writer_agent)
graph.add_edge(START, "market")
graph.add_edge(START, "risk")
graph.add_edge(["market", "risk"], "writer")
graph.add_edge("writer", END)
app = graph.compile()

result = app.invoke({"question": "UPI outlook", "findings": [], "report": ""})
print(len(result["findings"]), "findings in shared state")
print(result["report"])
```

Running it prints:

```text
2 findings in shared state
UPI outlook -> market: tier 2 cities drive most new UPI users; risk: fraud complaints rose with volume
```

Remove the reducer from findings and run it again. LangGraph will refuse because two nodes wrote the same field in one step. That error is shared memory conflict handling doing its job.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant system has several specialist agents write their findings into shared memory as they work letting a final summarizing agent pull together a complete picture without repeating any agent's work.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a shared memory store with the three protections a real one needs. A lock serialises writes. A version number on each key rejects stale writes. Per agent write rules limit which namespaces an agent may change.

```python
import threading


class ConflictError(Exception):
    pass


class SharedMemory:
    def __init__(self, write_rules):
        self.store = {}
        self.history = []
        self.write_rules = write_rules
        self.lock = threading.Lock()

    def read(self, key):
        with self.lock:
            entry = self.store.get(key)
            return dict(entry) if entry else None

    def write(self, agent, key, value, expected_version):
        namespace = key.split("/")[0]
        if namespace not in self.write_rules.get(agent, set()):
            raise PermissionError(f"{agent} cannot write to {namespace}")
        with self.lock:
            current = self.store.get(key, {"version": 0})["version"]
            if current != expected_version:
                raise ConflictError(f"{key} is at version {current}, {agent} expected {expected_version}")
            self.store[key] = {"value": value, "version": current + 1, "written_by": agent}
            self.history.append((agent, key, current + 1))
            return current + 1


if __name__ == "__main__":
    memory = SharedMemory({
        "research_agent": {"findings"},
        "pricing_agent": {"findings", "pricing"},
        "writer_agent": {"draft"},
    })

    memory.write("research_agent", "findings/market", "UPI apps: 3 big players hold most of the volume", expected_version=0)
    seen = memory.read("findings/market")
    memory.write("pricing_agent", "findings/market", "UPI apps: plus 2 new bank apps launched", expected_version=seen["version"])

    try:
        memory.write("research_agent", "findings/market", "stale rewrite", expected_version=seen["version"])
    except ConflictError as err:
        print("Conflict:", err)

    try:
        memory.write("writer_agent", "pricing/plan", "Rs 99", expected_version=0)
    except PermissionError as err:
        print("Blocked:", err)

    print("Writer reads:", memory.read("findings/market"))
    print("History:", memory.history)
```

Running the file prints:

```text
Conflict: findings/market is at version 2, research_agent expected 1
Blocked: writer_agent cannot write to pricing
Writer reads: {'value': 'UPI apps: plus 2 new bank apps launched', 'version': 2, 'written_by': 'pricing_agent'}
History: [('research_agent', 'findings/market', 1), ('pricing_agent', 'findings/market', 2)]
```

### 7.2 Code explanation

- write_rules maps each agent to the namespaces it may write. The writer agent is blocked from changing pricing.
- Every write must say which version it expects. The pricing agent read version 1 and wrote version 2.
- The research agent then tried to write using the old version 1. The store rejects it with a ConflictError instead of silently overwriting the newer finding. The agent should re-read and merge before trying again.
- history records who wrote what and when which is what you need when debugging a wrong shared value.

### 7.3 Best coding practices

- Record which agent wrote each value so mistakes can be traced.
- Use version checks or reducers so two agents never silently overwrite each other.
- Give each agent write access only to the parts of memory it owns and read access to what it needs.
- Store small summaries or references in shared memory and keep large documents in a file or object store.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph shares state between all nodes of a graph and its store can share long term memory across threads under namespaces.
- CrewAI gives the agents in a crew a common memory so later tasks can use what earlier agents learned.
- AutoGen group chats share one message history among the participating agents. Microsoft now positions Microsoft Agent Framework as the successor to AutoGen.
- Redis or PostgreSQL are common choices when agents run in separate processes or machines and need one shared store.

### 8.2 Frameworks

LangGraph models shared state explicitly. You declare the state type and give fields reducers that decide how parallel updates combine. It is introduced in the Frameworks & Tools module of the Prompting & APIs course and covered in depth in the LangGraph course.

### 8.3 Tools

Tracing tools such as LangSmith or Langfuse show the state after every step which makes it easy to see which agent changed a shared value.

### 8.4 When to use each

Use shared memory whenever multiple agents need to stay aligned on the same information while working on a common task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shared memory keeps every agent aligned on the same consistent information.
- It prevents redundant work by letting agents build directly on what others have already learned.

### 9.2 Drawbacks

- Two agents writing to the same shared memory at once can create a conflict if not handled carefully.
- Overly broad write access can let one agent's mistake corrupt information other agents rely on.

### 9.3 Trade-offs

Shared memory trades some added complexity around access control and conflicts for genuinely coordinated non-redundant multi-agent work.

### 9.4 Common mistakes

- Not defining clear conflict handling risking two agents silently overwriting each other's updates.
- Giving every agent unrestricted write access when more limited access control would be safer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks which agent wrote each piece of shared information and defines clear access control and conflict handling.

### 10.2 Optimization techniques

Scope write access to only the agents genuinely responsible for a piece of shared information reducing the risk of accidental corruption.

### 10.3 Performance recommendations

Test shared memory access under realistic concurrent conditions confirming conflict handling behaves correctly when agents write at nearly the same time.

---

## 11. Real Company Usage

### 11.1 Microsoft AutoGen

AutoGen's group chat lets several agents take turns on one shared message history so each agent sees what the others said. Microsoft has since released Microsoft Agent Framework as its successor.

### 11.2 Anthropic

Anthropic's engineering write up on its multi-agent Research feature describes a lead agent that saves its plan to memory so it survives long contexts. Subagents store their work in external storage and pass lightweight references back to the lead agent instead of copying everything.

### 11.3 LangChain LangGraph

LangGraph's supervisor and swarm style multi-agent setups keep one shared graph state. Every agent node reads it and returns updates to it.

### 11.4 CrewAI

CrewAI enables memory at the crew level so agents in the same crew can recall results and entities that other agents produced earlier in the run.

### 11.5 OpenAI Agents SDK

In the OpenAI Agents SDK a handoff passes the conversation so far to the next agent. Sessions can persist that history across runs so the receiving agent continues with full context.

### 11.6 Blackboard systems

The idea is much older than LLMs. The Hearsay-II speech understanding system of the 1970s used a blackboard where independent knowledge sources posted and refined hypotheses. Modern shared agent memory is the same pattern.

### 11.7 Production architecture

A typical production architecture provides a shared memory store with clear access control and conflict handling letting every participating agent read and contribute reliably.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool where two simulated agents share information through a common memory store.

### 12.2 Step-by-step implementation

1. Write a class for a shared store with read and write operations.
2. Add a version number per key and reject writes that use an old version.
3. Add per agent write rules by namespace and record who wrote each value.
4. Simulate two agents writing the same key and show the second stale write being rejected.

### 12.3 Production-ready approach

A production-ready approach defines clear access control handles write conflicts explicitly and tracks contribution history for debugging and accountability.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is one agent's update silently overwriting another's because writes had no version check or reducer. In LangGraph the same bug shows up when two parallel nodes update a field that has no reducer. The graph then raises an error about multiple updates to one key in a single step.

### 13.2 Debugging techniques

When shared information seems incorrect check the write history to see which agent last updated it and whether a conflict occurred.

### 13.3 Monitoring

Monitor write frequency and conflict occurrences in shared memory especially as the number of participating agents grows.

### 13.4 Logging

Log every read and write to shared memory including which agent performed it supporting debugging of unexpected behavior.

### 13.5 Security

Scope access control carefully ensuring only appropriate agents can write to sensitive parts of shared memory.

### 13.6 Cost optimization

Shared memory avoids the wasted cost of multiple agents redundantly re-deriving the same information independently.

---

## 14. Summary

### 14.1 Key takeaways

- Shared memory lets multiple agents read and write to the same memory store.
- It keeps every agent aligned on the same consistent information avoiding redundant work.
- Access control and conflict handling are essential for reliable shared memory.

### 14.2 Important points to remember

- Track which agent wrote each piece of shared information.
- Define clear access control and conflict handling.
- The next lesson covers retrieval memory pulling relevant memory into context when it is needed.

### 14.3 Quick revision

Shared memory lets multiple agents read and write to the same memory store keeping every agent aligned and avoiding redundant work. The next lesson covers retrieval memory pulling relevant memory into context when it is needed.

