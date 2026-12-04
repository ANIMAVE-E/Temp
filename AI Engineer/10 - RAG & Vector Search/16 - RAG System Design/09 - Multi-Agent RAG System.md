# Multi-Agent RAG System

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/multi-agent-rag-system

The previous lesson covered real-time news assistants designing a system for current events. This lesson covers multi-agent RAG systems designing an application where several specialized coordinating agents work together on complex tasks.

![A retrieval agent and a generation agent coordinated together in one multi-agent RAG system](../images/multi-agent-rag-system/1785845561583-992542645.png)

*This is exactly what a multi-agent RAG system is: several specialized agents coordinated together within one RAG pipeline.*

---

## 1. Introduction

### 1.1 What is it?

A multi-agent RAG system is a complete application where several specialized agents each with a distinct role coordinate to handle complex multi-faceted tasks. Each specialist usually has its own retriever and its own knowledge source. For example a manager asks how did Q1 revenue look and how many leave days do we get. A coordinator sends the revenue part to a finance agent that searches finance reports and the leave part to an HR agent that searches policy documents. A writer agent then merges both cited findings into one answer.

### 1.2 Why does it exist?

A multi-agent RAG system exists because some real-world tasks are genuinely too complex or varied for a single agent to handle well benefiting from specialized division of labor.

### 1.3 Why should you learn it?

A multi-agent RAG system brings together multi-agent systems dynamic routing and tool calling all covered in the agentic RAG module into one complete practical application design.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A consulting firm assigns a project to a coordinated team a researcher an analyst and a writer each contributing their specialty toward one final deliverable. A multi-agent RAG system organizes AI agents in this exact same coordinated specialized way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A complex request needs research analysis and polished writing together more than a single generalist agent can handle well at once. A multi-agent RAG system solves this by assigning each part to a specialized agent coordinated toward one final result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a multi-agent design genuinely complex multi-faceted tasks would be forced through a single generalist agent often producing weaker results than specialized coordinated agents would.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-agent RAG system | A complete application using several specialized coordinating agents |
| Coordinator agent | An agent responsible for planning and delegating work to specialists. It is also called an orchestrator or supervisor |
| Specialist agent | An agent focused on one specific sub-task within the larger system often with its own retriever |
| Handoff | The structured message one agent passes to the next such as a list of findings with source IDs |
| Step budget | A hard limit on agent steps or tokens per request so a confused system cannot loop forever |
| Trace | The ordered log of every agent decision and handoff in one run |

### 3.2 Fundamental principles

A coordinator agent directs a retrieval specialist an analysis specialist and a writing specialist. Each one contributes its part to the overall task.

![A coordinator agent directing retrieval specialist agent analysis specialist agent and writing specialist agent](../images/multi-agent-rag-system/1785799218992-65438678.png)

*This role structure directly applies the multi-agent systems concept covered in the agentic RAG module now shown as a complete practical application design.*

### 3.3 Important components

- A coordinator agent planning and delegating work across the system.
- Specialist agents each focused on a distinct sub-task like retrieval analysis or writing.
- A combination mechanism merging specialist contributions into one final result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a complex request needing multiple distinct kinds of work.
> - Have the coordinator agent plan and delegate sub-tasks to specialist agents.
> - Let each specialist agent execute its assigned sub-task using its particular tools and capabilities.
> - Combine the specialists' contributions into one coherent final result.

### 4.2 Internal processing

For a complex request the coordinator first plans and delegates. The specialist agents then execute their sub-tasks and their results are combined.

![A complex request having coordinator plan and delegate specialist agents execute sub-tasks producing combined result](../images/multi-agent-rag-system/1785799220422-794824658.png)

*This plan-delegate-execute-combine flow is exactly the practical implementation of the multi-agent coordination concepts covered in the agentic RAG module.*

### 4.3 Data flow

Multi-agent systems dynamic routing and tool calling from the agentic RAG module all come together here in one complete application.

![Multi-agent systems dynamic routing and tool calling covered in earlier module all combined into one complete application](../images/multi-agent-rag-system/1785799221949-979800836.png)

*This synthesis is exactly what makes a multi-agent RAG system such a fitting near-final example drawing together the full agentic RAG module into one working design.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A task fitting one clear role needs only a single agent. A task spanning multiple distinct specialties is worth the added complexity of a multi-agent system.

![A task fitting one clear role needing single agent and a task spanning multiple distinct specialties being worth multi-agent complexity](../images/multi-agent-rag-system/1785799223479-277548011.png)

*This decision framework is exactly how a team should decide whether a genuinely multi-agent design is warranted rather than adding unnecessary complexity.*

### 5.2 Component interaction

- A multi-agent RAG system directly implements multi-agent systems dynamic routing and tool calling all covered in the agentic RAG module.
- It can combine specialized retrieval strategies such as those covered for research assistants and code assistants earlier in this module.
- Large-scale enterprise RAG covered in the next lesson could itself use a multi-agent architecture for its most complex query types.

### 5.3 Scalability considerations

Each additional agent adds coordination overhead and cost. Anthropic reported in 2025 that its multi-agent research system used about 15 times more tokens than a normal chat. Choose the number of specialists based on genuine task complexity and run independent specialists in parallel to keep latency down.

### 5.4 Where it fits in production

A multi-agent RAG system fits well for genuinely complex applications such as comprehensive research reports or multi-step business workflows.

---

## 6. Examples

### 6.1 Beginner example

Start with two agents and a typed handoff. The research agent returns a Pydantic object with each claim and its source ID. The writer can only use what is in that object so nothing gets lost or invented between them.

```python
from pydantic import BaseModel

class Finding(BaseModel):
    claim: str
    source_id: str

class ResearchNotes(BaseModel):
    question: str
    findings: list[Finding]

DOCS = {
    "hr-12": "Employees get 24 days of paid leave per year.",
    "hr-15": "Unused paid leave up to 10 days carries over to the next year.",
}

def research_agent(question):
    hits = [Finding(claim=text, source_id=doc_id) for doc_id, text in DOCS.items() if "leave" in question.lower()]
    return ResearchNotes(question=question, findings=hits)

def writer_agent(notes):
    lines = [f"{f.claim.rstrip('.')} [{f.source_id}]." for f in notes.findings]
    return " ".join(lines) if lines else "No supporting documents found."

notes = research_agent("How much paid leave do I get and does it carry over?")
print(notes.model_dump_json(indent=1))
print(writer_agent(notes))
```

```text
{
 "question": "How much paid leave do I get and does it carry over?",
 "findings": [
  {
   "claim": "Employees get 24 days of paid leave per year.",
   "source_id": "hr-12"
  },
  {
   "claim": "Unused paid leave up to 10 days carries over to the next year.",
   "source_id": "hr-15"
  }
 ]
}
Employees get 24 days of paid leave per year [hr-12]. Unused paid leave up to 10 days carries over to the next year [hr-15].
```

### 6.2 Intermediate example

Next add a coordinator that decides which specialists a request needs. This LangGraph graph routes from the coordinator to each needed specialist in turn and stops when the to do list is empty. A request that needs no specialist ends straight away.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    request: str
    todo: list[str]
    outputs: dict

def coordinator(state):
    text = state["request"].lower()
    todo = ["policy"] if "policy" in text or "leave" in text else []
    if "sales" in text or "revenue" in text:
        todo.append("sales")
    return {"todo": todo, "outputs": {}}

def policy_agent(state):
    return {"outputs": {**state["outputs"], "policy": "24 days paid leave [hr-12]"}, "todo": state["todo"][1:]}

def sales_agent(state):
    return {"outputs": {**state["outputs"], "sales": "Q1 revenue up 8 percent [fin-3]"}, "todo": state["todo"][1:]}

def route(state):
    return state["todo"][0] if state["todo"] else END

graph = StateGraph(State)
graph.add_node("coordinator", coordinator)
graph.add_node("policy", policy_agent)
graph.add_node("sales", sales_agent)
graph.add_edge(START, "coordinator")
for node in ("coordinator", "policy", "sales"):
    graph.add_conditional_edges(node, route, ["policy", "sales", END])
app = graph.compile()

print(app.invoke({"request": "What is our leave policy?", "todo": [], "outputs": {}})["outputs"])
print(app.invoke({"request": "Summarise Q1 revenue and the leave policy", "todo": [], "outputs": {}})["outputs"])
print(app.invoke({"request": "What is the weather?", "todo": [], "outputs": {}})["outputs"])
```

```text
{'policy': '24 days paid leave [hr-12]'}
{'policy': '24 days paid leave [hr-12]', 'sales': 'Q1 revenue up 8 percent [fin-3]'}
{}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic's Research feature in Claude uses a lead agent that plans the work and starts several subagents that search in parallel. A separate step then attaches citations to the final report. Anthropic reported that this setup beat a single agent on its internal research evaluation while using far more tokens.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable multi-agent RAG system. Each specialist has its own corpus and retriever. A fact checker drops any finding whose text does not match the source it claims. Every step is written to a trace and a step budget stops runaway loops. The coordinator uses keyword routing so the example runs without an API key. In production that plan would come from an LLM call with a structured output schema.

```python
import re
from dataclasses import dataclass, field

CORPORA = {
    "policy": {"hr-12": "Employees get 24 days of paid leave per year.",
               "hr-20": "Work from home is allowed two days a week with manager approval."},
    "sales": {"fin-3": "Q1 revenue grew 8 percent over Q4 led by the Bengaluru region.",
              "fin-4": "Q1 operating margin fell to 14 percent because of higher cloud costs."},
}
ROUTES = {"policy": {"leave", "policy", "home", "hr"}, "sales": {"revenue", "sales", "margin", "q1"}}

def tokens(text):
    return re.findall(r"[a-z0-9]+", text.lower())

@dataclass
class Finding:
    agent: str
    source_id: str
    text: str

@dataclass
class Run:
    budget: int = 6
    trace: list = field(default_factory=list)

    def step(self, who, what):
        if len(self.trace) >= self.budget:
            raise RuntimeError("step budget exceeded")
        self.trace.append(f"{who}: {what}")

def make_specialist(name):
    docs = CORPORA[name]

    def specialist(sub_question, run, k=1):
        query = set(tokens(sub_question))
        scored = sorted(((len(query & set(tokens(text))), doc_id) for doc_id, text in docs.items()), reverse=True)
        found = [Finding(name, doc_id, docs[doc_id]) for score, doc_id in scored[:k] if score >= 2]
        run.step(name, f"retrieved {[f.source_id for f in found]}")
        return found
    return specialist

SPECIALISTS = {name: make_specialist(name) for name in CORPORA}

def coordinator(request, run):
    words = set(tokens(request))
    plan = [name for name, keys in ROUTES.items() if words & keys]
    run.step("coordinator", f"plan {plan}")
    return plan

def fact_checker(findings, run):
    ok = [f for f in findings if CORPORA[f.agent].get(f.source_id) == f.text]
    run.step("fact_checker", f"kept {len(ok)} of {len(findings)}")
    return ok

def writer(findings, run):
    run.step("writer", f"wrote {len(findings)} sentences")
    if not findings:
        return "I could not find this in the company documents."
    return " ".join(f"{f.text.rstrip('.')} [{f.source_id}]." for f in findings)

def multi_agent_rag(request):
    run = Run()
    findings = []
    for name in coordinator(request, run):
        findings += SPECIALISTS[name](request, run)
    answer = writer(fact_checker(findings, run), run)
    return answer, run.trace

answer, trace = multi_agent_rag("How did Q1 revenue look and how many leave days do we get?")
print(answer)
print("\n".join(trace))

answer, trace = multi_agent_rag("What is on the canteen menu today?")
print(answer)
print("\n".join(trace))
```

```text
Employees get 24 days of paid leave per year [hr-12]. Q1 revenue grew 8 percent over Q4 led by the Bengaluru region [fin-3].
coordinator: plan ['policy', 'sales']
policy: retrieved ['hr-12']
sales: retrieved ['fin-3']
fact_checker: kept 2 of 2
writer: wrote 2 sentences
I could not find this in the company documents.
coordinator: plan []
fact_checker: kept 0 of 0
writer: wrote 0 sentences
```

### 7.2 Code explanation

- make_specialist builds one agent per corpus. The HR agent can never see finance documents which also keeps access control simple.
- The coordinator returns a plan as a list of specialist names. An empty plan means the request is out of scope and the writer says so instead of guessing.
- Findings carry the agent name source ID and text. This typed handoff lets the fact checker confirm each finding against the real corpus.
- Run.step records every action and raises an error once the budget of six steps is used up.
- The trace printed under each answer is exactly what you would send to an agent tracing tool in production.

### 7.3 Best coding practices

- Keep each specialist agent's role narrow and clearly defined avoiding overlap or ambiguity.
- Use typed handoff objects such as Pydantic models instead of free text between agents.
- Give every request a step and token budget.
- Run specialists that do not depend on each other in parallel.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for explicit graphs with conditional routing and CrewAI for role based crews.
- The OpenAI Agents SDK which has built in handoffs between agents.
- Google's Agent Development Kit and Microsoft Agent Framework. The latter carries forward AutoGen and Semantic Kernel.

### 8.2 Frameworks

Agent frameworks provide routing shared state retries and tracing. LangGraph gives the most control over the exact flow while the OpenAI Agents SDK and CrewAI need less code for common patterns.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse and any OpenTelemetry backend show each agent step with its inputs outputs tokens and time. This is the observability practice from an earlier module applied per agent.

### 8.4 When to use each

Build a multi-agent RAG system for genuinely complex tasks that benefit from specialized division of labor avoiding unnecessary complexity for simpler tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles genuinely complex multi-faceted tasks better than a single generalist agent.
- Each specialist can use tools and techniques specifically suited to its narrow role.

### 9.2 Drawbacks

- Adds significant coordination complexity compared to a single-agent system.
- Errors can occur at handoff points between the coordinator and specialists.

### 9.3 Trade-offs

A multi-agent RAG system trades added coordination complexity for meaningfully better results on genuinely complex multi-faceted tasks.

### 9.4 Common mistakes

- Building a multi-agent system for tasks simple enough that a single agent would have handled just as well.
- Not defining clear handoff formats causing information loss between the coordinator and specialists.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice keeps each agent's role narrow and clearly defined with well-tested handoff formats between them.

### 10.2 Optimization techniques

Reserve multi-agent architecture for genuinely complex tasks using dynamic routing covered in an earlier module to decide when it is actually needed.

### 10.3 Performance recommendations

Monitor each agent's individual contribution and success rate separately identifying which specific agent needs improvement.

---

## 11. Real Company Usage

### 11.1 Anthropic Research

Anthropic described its Research feature as an orchestrator and worker system. A lead agent plans and starts parallel subagents and a citation step grounds the final report. It reported about 15 times the tokens of a normal chat.

### 11.2 OpenAI Agents SDK

OpenAI released the Agents SDK in 2025 with handoffs as a core feature. One agent can transfer a conversation to a specialist agent along with the context it needs.

### 11.3 Google ADK and A2A

Google released the open source Agent Development Kit for building agent hierarchies. It also introduced the Agent2Agent protocol so agents from different vendors can delegate tasks to each other. A2A is now hosted by the Linux Foundation.

### 11.4 Amazon Bedrock multi-agent collaboration

Amazon Bedrock supports a supervisor agent that routes requests to collaborator agents. Each collaborator can have its own knowledge base for RAG.

### 11.5 Microsoft Agent Framework

Microsoft Research built AutoGen for multi-agent conversations. Microsoft later combined its ideas with Semantic Kernel in the Microsoft Agent Framework for production use.

### 11.6 A counterpoint from Cognition

Cognition the company behind Devin published a 2025 post titled Don't Build Multi-Agents. It argued that agents working in parallel without shared context make conflicting decisions. It is a useful reminder to start with one agent and split only when a task truly needs it.

### 11.7 Production architecture

A typical production system tackling genuinely complex tasks uses a multi-agent architecture with specialized agents coordinated by a central orchestrator.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a three-agent coordinated system for a complex report-writing task and test its output quality.

### 12.2 Step-by-step implementation

1. Implement a research agent an analysis agent and a writing agent each with a narrow clear role.
2. Build a coordinator that plans and delegates a complex request across these three agents.
3. Test on a genuinely multi-faceted task requiring all three specialties.
4. Compare the coordinated result against a single generalist agent attempting the same task.

### 12.3 Production-ready approach

A production-ready approach defines clear agent roles and handoff formats monitors each agent's contribution and uses dynamic routing to invoke multi-agent coordination only when genuinely needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a free text handoff where the writer drops the source IDs the researcher found so the final answer has no citations. Another is two specialists retrieving the same document and the writer repeating it twice.

### 13.2 Debugging techniques

If a multi-agent system produces poor results isolate and test each specialist agent individually to find where the issue originates.

### 13.3 Monitoring

Monitor per agent success rate latency and token use. Also track how often the coordinator picks each specialist since a specialist that is never chosen usually means a routing bug.

### 13.4 Logging

Log every coordinator decision and specialist handoff providing full traceability for debugging complex multi-agent behavior.

### 13.5 Security

Give each specialist only the tools and corpora it needs. Pass the user's identity through every handoff so each retriever applies document level access control for that user and not for the system as a whole.

### 13.6 Cost optimization

Reserve multi-agent coordination for genuinely complex tasks since each additional agent adds meaningful compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- A multi-agent RAG system uses several specialized coordinating agents for complex tasks.
- It brings together multi-agent systems dynamic routing and tool calling all covered in the agentic RAG module.
- Clear agent roles and well-defined handoff formats are essential for reliable coordination.

### 14.2 Important points to remember

- Keep each specialist agent's role narrow and clearly defined.
- Reserve multi-agent architecture for genuinely complex multi-faceted tasks.
- The next lesson covers large-scale enterprise RAG designing a system for millions of documents and users.

### 14.3 Quick revision

A multi-agent RAG system uses several specialized coordinating agents bringing together multi-agent systems dynamic routing and tool calling into one complete application. The next lesson covers large-scale enterprise RAG exploring how to design a system handling millions of documents and users closing out this system design module and the entire rag-vector-search category.

