# Agent Handoffs

*AI Engineer › Orchestration Frameworks › Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/agent-handoffs

The previous lesson covered the Planner-Executor Pattern where a planner writes the steps and executors carry them out. Supervisor Pattern before it kept one central agent in charge. This lesson covers agent handoffs: one agent passing control of the conversation directly to another agent together with the context it needs. There is no central boss in a pure handoff. The active agent decides who takes over.

![One agent finishing its part and needing to pass work to another agent handoffs defining exactly how control and context transfer between agents every agent picking up precisely where the last one genuinely left off](../images/agent-handoffs/1785998639218-96456499.png)

*This is exactly what agent handoffs provide: a defined mechanism ensuring every agent picks up precisely where the previous one genuinely left off.*

---

## 1. Introduction

### 1.1 What is it?

An agent handoff is a transfer of control from the current agent to another agent. After the handoff the new agent owns the conversation and talks to the user or continues the task. A good handoff carries a context package: the user goal and the facts found so far and what has already been done and what is still open. In most frameworks a handoff is exposed to the model as a tool such as transfer_to_billing so the model decides when to hand off.

### 1.2 Why does it exist?

Specialist agents work best with short prompts and few tools. But users do not know which specialist they need. A support chat may start with a login issue and turn into a refund question. Handoffs let a front line triage agent route the user to the right specialist and let specialists pass the user on when the topic changes. Without a structured handoff the next agent asks the user to repeat everything or acts on half the facts.

### 1.3 Why should you learn it?

Every multi-agent system that passes work between agents depends on handoffs. Most real failures in such systems happen at these boundaries: a missing order ID or a lost constraint or two agents passing the user back and forth. Learning to design the handoff package and the rules around it is what makes multi-agent orchestration from earlier in this module work in practice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a patient moved from the emergency ward to the ICU at a city hospital. The emergency doctor does not just say here is a patient. They give a structured handover often in the SBAR format: situation and background and assessment and recommendation. The ICU team takes full charge after that. An agent handoff should work the same way: a clear transfer of responsibility with a structured summary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom support bot had a triage agent and separate agents for billing and network issues and plan changes. The triage agent handed off with only the user's last message. The billing agent did not know the customer was already verified so it asked for the OTP again. Customers dropped off. The team added a structured handoff package with verified status and account ID and the issue summary. Repeated questions disappeared and chats got shorter.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-Agent Orchestration showed several ways to connect agents and the Supervisor Pattern kept a central router in charge. Handoffs are needed when the conversation itself should move to another agent. Without clear handoff rules control can be lost or duplicated or bounced between agents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Handoff | Transfer of control from the active agent to another agent which then owns the conversation |
| Handoff tool | A tool such as transfer_to_billing that the model calls to trigger a handoff |
| Context package | Structured data passed with the handoff: goal and facts and work done and open questions |
| Input filter | A rule that decides which parts of the history the receiving agent sees |
| Allowed targets | The list of agents a given agent may hand off to |
| Ping-pong | A failure where two agents keep handing the same task back and forth |

### 3.2 Fundamental principles

Handoffs differ from the supervisor style. In a supervisor design the central agent calls a worker and gets the result back and stays in charge. In a handoff the receiving agent takes over and the sender is done. That makes handoffs natural for conversations where the user should keep talking to the specialist. It also means the receiver must get everything it needs at the moment of transfer because it cannot ask the sender later. OpenAI's Agents SDK uses the same split: handoffs move control while agents as tools return results to the caller.

![Multi-Agent Orchestration covered in the previous lesson coordinating several agents broadly compared with Agent Handoffs being the specific mechanism for passing control between two particular agents](../images/agent-handoffs/1785998641151-134255018.png)

*This comparison shows exactly how agent handoffs provide the concrete mechanism the broader coordination covered in the previous lesson relies on.*

### 3.3 Important components

- Handoff tools that the model can call with names that clearly describe the target agent.
- An allowed targets list per agent so a handoff cannot go anywhere.
- A context package schema that is validated before the transfer.
- An input filter that removes noise such as raw tool logs from the receiver's view.
- A limit on handoffs per conversation to stop ping-pong.
- Logging of every handoff with its reason.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The active agent works on the request until it sees that another specialist should take over.
> - The model calls a handoff tool such as transfer_to_billing and fills in the reason and key facts.
> - The orchestrator checks that the target is allowed and validates the context package.
> - It builds the receiver's input: its own system prompt plus the filtered history plus the package.
> - The receiving agent becomes active and continues the conversation.
> - The handoff counter goes up. If it passes the limit the conversation goes to a human or a fallback agent.

### 4.2 Internal processing

Inside the runtime a handoff is just a special tool call. When the model of the active agent returns a call to transfer_to_billing the orchestrator does not run a normal tool. It switches the active agent pointer to billing and prepares the new context. The next model call uses billing's system prompt and tools. In LangGraph a node returns Command(goto=...) with a state update to do the same thing in one step.

![One agent completes its own specific part of a larger shared goal a handoff explicitly passing control and relevant context to the next agent in line checking if the receiving agent gets everything it genuinely needs to continue the task correctly the next agent picking up smoothly continuing the task without losing anything if yes missing context causing the next agent to repeat work or make mistakes if no](../images/agent-handoffs/1785998642834-461991346.png)

*This flow is exactly the practical process behind reliably transferring control and context between two agents.*

### 4.3 Data flow

The context package is the heart of the data flow. It carries the user goal in the user's own words and verified facts such as order ID and amount and whether identity was checked. It lists what has been done so the receiver does not repeat it and what is still open. The input filter usually keeps user messages and the package and drops raw tool output that the receiver does not need. This keeps the receiver's context short and focused.

![Why agent handoffs matter as the connective mechanism between agents including a multi-agent system being only as reliable as its weakest handoff between agents preventing lost context or repeated work as control passes from one agent to another and completing Multi-Agent Orchestration covered in the previous lesson with the concrete mechanism it actually needs](../images/agent-handoffs/1785998644631-788863017.png)

*Recognizing these benefits together is exactly why agent handoffs fittingly close this module as the concrete connective mechanism between agents.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production a handoff router sits in the conversation service. It keeps the active agent per conversation and the history and the handoff count. Each agent's allowed targets are set in configuration. Every handoff is written to the trace with the package and the reason. When the limit is reached or no agent fits the router hands off to a human support queue.

![An agent completing its assigned portion of a larger shared task a structured handoff packaging relevant context and results for the next agent the receiving agent loading that handed-off context before beginning its own work the task continuing seamlessly with no real loss of information between agents](../images/agent-handoffs/1785998646407-769182739.png)

*This end-to-end view is exactly how structured handoffs preserve continuity as control transfers between agents.*

### 5.2 Component interaction

- The previous lesson covered the Planner-Executor Pattern where work follows a written plan.
- Supervisor Pattern earlier in this module keeps a central agent in charge. Handoffs move control to the receiver instead.
- The next lesson covers Shared Memory where agents share knowledge through a common store instead of passing everything in the package.
- State Management in Module 4 covers how the active agent and handoff history are stored between turns.

### 5.3 Scalability considerations

Handoffs scale well because each agent sees only its own prompt and a filtered context. The risks grow with the number of agents: more possible targets means more wrong handoffs. Keep each agent's allowed target list short and add a router agent when the list grows long.

### 5.4 Where it fits in production

Use handoffs in conversational systems where the user should talk directly to a specialist: customer support and banking assistants and IT help desks. Use a supervisor instead when a central agent must collect results from several workers and write one answer.

---

## 6. Examples

### 6.1 Beginner example

A handoff package defined with Pydantic. A complete package passes validation. A package without the user goal or the work done so far is rejected before the transfer happens.

```python
from pydantic import BaseModel, Field, ValidationError


class Handoff(BaseModel):
    from_agent: str
    to_agent: str
    reason: str
    user_goal: str
    facts: dict[str, str]
    done_so_far: list[str]
    open_questions: list[str] = Field(default_factory=list)


good = Handoff(
    from_agent="triage",
    to_agent="billing",
    reason="customer reports a double charge",
    user_goal="get back the extra 799 rupees",
    facts={"order_id": "OD-7781", "payment": "UPI", "charged_twice_on": "2026-11-28"},
    done_so_far=["verified customer phone number", "found two UPI debits of 799"],
    open_questions=["was the second debit auto reversed by the bank?"],
)
print(good.model_dump_json(indent=1))

try:
    Handoff(from_agent="triage", to_agent="billing", reason="refund", facts={})
except ValidationError as error:
    missing = [e["loc"][0] for e in error.errors()]
    print("Handoff rejected. Missing fields:", missing)
```

Running the file prints this output.

```text
{
 "from_agent": "triage",
 "to_agent": "billing",
 "reason": "customer reports a double charge",
 "user_goal": "get back the extra 799 rupees",
 "facts": {
  "order_id": "OD-7781",
  "payment": "UPI",
  "charged_twice_on": "2026-11-28"
 },
 "done_so_far": [
  "verified customer phone number",
  "found two UPI debits of 799"
 ],
 "open_questions": [
  "was the second debit auto reversed by the bank?"
 ]
}
Handoff rejected. Missing fields: ['user_goal', 'done_so_far']
```

### 6.2 Intermediate example

Handoffs as tools with an input filter. The triage agent's tool list contains one transfer tool per allowed target. When the model picks one the active agent changes. The billing agent sees the user message and the handoff note but not the raw gateway log.

```python
AGENTS = {
    "triage": {"instructions": "Find out what the user needs and transfer.", "can_transfer_to": ["billing", "tech_support"]},
    "billing": {"instructions": "Handle payments and refunds.", "can_transfer_to": ["triage"]},
    "tech_support": {"instructions": "Fix login and app problems.", "can_transfer_to": ["triage"]},
}


def transfer_tools(agent):
    return [f"transfer_to_{name}" for name in AGENTS[agent]["can_transfer_to"]]


def filter_history(history):
    return [m for m in history if m["role"] in ("user", "handoff")]


history = [
    {"role": "user", "content": "My app shows payment failed but money got deducted"},
    {"role": "tool", "content": "raw payment gateway log: 4 KB of JSON"},
    {"role": "handoff", "content": "triage -> billing: UPI debit with failed order OD-7781"},
]

active = "triage"
print("triage can call:", transfer_tools(active))
model_choice = "transfer_to_billing"
target = model_choice.removeprefix("transfer_to_")
assert target in AGENTS[active]["can_transfer_to"]
active = target
print("active agent is now:", active)
print("billing sees", len(filter_history(history)), "of", len(history), "messages:")
for m in filter_history(history):
    print(" ", m["role"], "|", m["content"])
```

Running the file prints this output.

```text
triage can call: ['transfer_to_billing', 'transfer_to_tech_support']
active agent is now: billing
billing sees 2 of 3 messages:
  user | My app shows payment failed but money got deducted
  handoff | triage -> billing: UPI debit with failed order OD-7781
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The OpenAI Agents SDK makes handoffs a built in feature. An agent lists other agents in its handoffs and the SDK shows each one to the model as a tool named like transfer_to_refund_agent. The handoff function also accepts an input_filter that decides which history the next agent sees and an input_type for structured data the model must send with the handoff. This is the same design as the examples in this lesson.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below builds a support system in LangGraph where agents hand off with Command. Each node decides where to go next and appends a context package to the state. The billing agent can pass the user on to tech support when a second issue remains. A MAX_HANDOFFS limit protects against ping-pong.

```python
from typing import Literal, TypedDict

from langgraph.graph import START, StateGraph
from langgraph.types import Command

MAX_HANDOFFS = 3


class State(TypedDict):
    query: str
    handoffs: list[dict]
    reply: str


def make_handoff(state, src, dst, reason, facts):
    package = {"from": src, "to": dst, "reason": reason, "facts": facts}
    return state["handoffs"] + [package]


def triage(state) -> Command[Literal["billing", "tech_support", "__end__"]]:
    q = state["query"].lower()
    if "deducted" in q or "refund" in q:
        return Command(goto="billing", update={"handoffs": make_handoff(
            state, "triage", "billing", "payment problem", {"order_id": "OD-7781", "amount": "799"})})
    if "login" in q or "otp" in q:
        return Command(goto="tech_support", update={"handoffs": make_handoff(
            state, "triage", "tech_support", "login problem", {"device": "Android"})})
    return Command(goto="__end__", update={"reply": "Could you tell me a bit more about the problem?"})


def billing(state) -> Command[Literal["tech_support", "__end__"]]:
    facts = state["handoffs"][-1]["facts"]
    if "otp" in state["query"].lower() and len(state["handoffs"]) < MAX_HANDOFFS:
        return Command(goto="tech_support", update={"handoffs": make_handoff(
            state, "billing", "tech_support", "refund done but OTP issue remains", {**facts, "refund": "initiated"})})
    return Command(goto="__end__", update={"reply": f"Refund of Rs {facts['amount']} for {facts['order_id']} initiated."})


def tech_support(state) -> Command[Literal["__end__"]]:
    facts = state["handoffs"][-1]["facts"]
    note = f" Refund status: {facts['refund']}." if "refund" in facts else ""
    return Command(goto="__end__", update={"reply": "Reset your OTP settings from Profile > Security." + note})


builder = StateGraph(State)
builder.add_node("triage", triage)
builder.add_node("billing", billing)
builder.add_node("tech_support", tech_support)
builder.add_edge(START, "triage")
graph = builder.compile()

for query in ["Money deducted but order failed", "Money deducted and now OTP not coming"]:
    out = graph.invoke({"query": query, "handoffs": [], "reply": ""})
    path = " -> ".join([out["handoffs"][0]["from"]] + [h["to"] for h in out["handoffs"]])
    print(f"{query}\n  path: {path}\n  reply: {out['reply']}")
```

Running the file prints this output.

```text
Money deducted but order failed
  path: triage -> billing
  reply: Refund of Rs 799 for OD-7781 initiated.
Money deducted and now OTP not coming
  path: triage -> billing -> tech_support
  reply: Reset your OTP settings from Profile > Security. Refund status: initiated.
```

### 7.2 Code explanation

- Each node is typed with Command and a Literal list of allowed targets. This documents and limits where the agent may hand off.
- Command(goto=..., update=...) moves control and writes the handoff package in one step. No edges between agents are needed.
- make_handoff appends a package with the sender and receiver and reason and facts so the full handoff history stays in state.
- billing reads the facts from the last package instead of asking the user again and adds refund status before passing on.
- tech_support uses the refund status from the package so its reply covers both issues.
- MAX_HANDOFFS stops an endless chain. In production the next step after the limit is usually a human agent.

### 7.3 Best coding practices

- Define the handoff package as a schema and validate it.
- Give every agent a short list of allowed targets.
- Filter history so the receiver sees what it needs and not raw tool noise.
- Limit handoffs per conversation and route to a human after the limit.
- Log every handoff with its reason.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI Agents SDK: handoffs list on each agent plus the handoff function with input_filter and input_type and on_handoff.
- LangGraph: Command(goto=...) for handoffs between nodes and Command.PARENT for handing off from a subgraph.
- AutoGen: the Swarm team where agents pass control with handoff messages.
- Google Agent Development Kit: agents can transfer control to sub agents through a transfer_to_agent call.

### 8.2 Frameworks

LangGraph in Module 8 supports handoffs with Command and also offers prebuilt swarm style setups. AutoGen in Module 8 has a Swarm team built around handoffs. Choose the framework that makes the handoff package and the input filter easy to control.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show which agent was active on each turn and the handoff calls between them. This is the fastest way to find a lost fact or a ping-pong loop.

### 8.4 When to use each

Use a handoff when the receiving agent should take over the conversation. Use an agent as a tool or a supervisor when the caller needs the result back and must stay in charge. Use Shared Memory from the next lesson when many agents need the same facts over a long time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each agent keeps a short prompt and a small tool set.
- Users reach the right specialist without a central router in every turn.
- A structured package stops repeated questions and repeated work.

### 9.2 Drawbacks

- The receiver cannot ask the sender for missing details after the transfer.
- Wrong or bouncing handoffs frustrate users.
- Each new agent adds targets and package fields to design and test.

### 9.3 Trade-offs

Handoffs trade central control for simpler specialist agents and direct conversations. The cost is careful design of what moves with the handoff and rules that stop control from bouncing around.

### 9.4 Common mistakes

- Passing only the last user message and losing verified facts.
- Passing the whole raw history including large tool logs.
- Letting any agent hand off to any other agent.
- No handoff limit so two agents bounce a user back and forth.
- Not telling the user that they are now talking to a different specialist when that matters.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to treat the handoff package like an API contract. It has a schema and a version and tests. Each target agent's prompt explains what it will receive and what it must not ask again.

### 10.2 Optimization techniques

Keep the package small: goal and verified facts and work done and open questions. Put large data such as documents in a shared store and pass a reference ID instead.

### 10.3 Performance recommendations

Write clear handoff tool descriptions that say when to use them and when not to. Vague descriptions lead to early or wrong transfers.

---

## 11. Real Company Usage

### 11.1 OpenAI Agents SDK

The OpenAI Agents SDK treats handoffs as a core primitive. Handoffs are shown to the model as tools and can carry structured input and filter the history that the next agent receives.

### 11.2 OpenAI Swarm

Before the Agents SDK OpenAI released Swarm as an experimental educational library. It showed that agents plus handoffs implemented as functions returning another agent are enough for many multi-agent designs.

### 11.3 LangGraph

LangGraph documents multi-agent handoffs using Command. A node returns a Command with goto set to the next agent and an update with the data to pass along.

### 11.4 AutoGen

AutoGen's AgentChat includes a Swarm team. Agents decide who speaks next by sending handoff messages instead of using a central selector.

### 11.5 Google ADK

Google's Agent Development Kit lets an agent delegate to its sub agents. The model can call transfer_to_agent with a target name and the framework moves control to that agent.

### 11.6 Hospitals and SBAR

Hospitals around the world use structured handover formats such as SBAR to reduce errors when a patient moves between teams. The same idea of a fixed set of fields applies directly to agent handoff packages.

### 11.7 Production architecture

A typical production setup has a conversation service that tracks the active agent and the handoff history. Each agent has allowed targets and a handoff schema. Every handoff is traced and a limit sends long chains to a human queue.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a bank help desk with three agents: triage and cards and loans. Triage hands off to the right specialist and specialists can hand off back to triage when the topic changes.

### 12.2 Step-by-step implementation

1. Define a Pydantic handoff package with goal and verified facts and work done and open questions.
2. Write each agent as a LangGraph node that returns Command with goto and an update.
3. Limit allowed targets for each agent and add a MAX_HANDOFFS check.
4. Add an input filter so specialists do not see raw tool output.
5. Test five conversations including one that changes topic and one that would bounce forever.

### 12.3 Production-ready approach

For production version the handoff schema and validate it on every transfer. Trace every handoff. Send long chains and failed validations to a human. Review handoff reasons each week to find agents that transfer too early.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a lossy handoff where a key fact such as order ID or verified identity is not in the package. Another is ping-pong where triage sends the user to billing and billing sends them back because neither agent owns the request.

### 13.2 Debugging techniques

Look at the package at the exact moment of the failed handoff. If a fact is missing fix the schema or the sender's prompt. If agents bounce compare their descriptions and give one of them clear ownership of that request type.

### 13.3 Monitoring

Track handoffs per conversation and the share of conversations that hit the limit and the share that reach a human. Watch for handoff pairs that appear often in both directions.

### 13.4 Logging

Log each handoff with conversation ID and sender and receiver and reason and package size. Mask personal data such as card numbers and Aadhaar numbers before writing logs.

### 13.5 Security

A handoff can move a user from a low privilege agent to one that can issue refunds or change account details. Check on the server that the user is verified before such an agent acts and never trust a verified flag that the model wrote in the package without proof. Filter out content that came from outside sources so injected text cannot instruct the next agent.

### 13.6 Cost optimization

Good packages avoid repeated tool calls and repeated questions which saves tokens. Filtering history keeps the receiver's prompt short. Each handoff still starts a new model context so avoid unnecessary transfers.

---

## 14. Summary

### 14.1 Key takeaways

- A handoff moves control of the conversation from one agent to another.
- Handoffs are usually tools the model calls such as transfer_to_billing.
- Pass a structured package: goal and facts and work done and open questions.
- Limit allowed targets and the number of handoffs.

### 14.2 Important points to remember

- The receiver cannot ask the sender later so the package must be complete.
- Filter history and drop raw tool noise.
- Verify identity on the server and not from the package alone.
- The next lesson covers Shared Memory: a common store that many agents can read and write.

### 14.3 Quick revision

Agent handoffs transfer control and a structured context package from one agent to another so the receiver can continue without repeated questions. Clear targets and limits and filters keep them reliable. The next lesson covers Shared Memory where agents share knowledge through a common store.

