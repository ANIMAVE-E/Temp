# Agent Handoff

*AI Engineer › AI Agents & Tool Calling › Multi-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/agent-handoff

The previous lesson covered specialist agents each handling one narrow area well. This lesson covers agent handoff the mechanism that transfers a task from one agent to a better-suited one when the current agent recognizes it is outside its own strength.

![A first agent working on a task handing off control through agent handoff to a better-suited agent resulting in a second agent continuing the task with full context](../images/agent-handoff/1785917090184-935227307.png)

*This is exactly what agent handoff provides: transferring a task to a better-suited agent with full context mid-task.*

---

## 1. Introduction

### 1.1 What is it?

Agent handoff transfers control of a conversation or task from one agent to another better-suited agent and passes along the context and progress made so far. After the handoff the receiving agent talks to the user directly. The first agent does not wait for a result. This is the key difference from the supervisor pattern where the supervisor calls a worker and always gets control back.

### 1.2 Why does it exist?

Agent handoff exists because a single agent even a specialist will meet requests outside its own strength. A front desk agent cannot fix a billing dispute and a billing agent should not debug an app crash. Handing the conversation over produces a better answer than struggling through it. In LLM systems a handoff is usually offered to the model as a tool such as transfer_to_billing. When the model calls that tool the application switches which agent is active.

### 1.3 Why should you learn it?

This builds directly on specialist agents covered in the previous lesson since handoff is exactly the mechanism that lets a system of specialists work together smoothly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A receptionist transferring a call to the right department along with a summary of what the caller already explained avoids making the caller repeat themselves. Agent handoff works the same way preserving context across the transfer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's billing agent occasionally received a technical question it couldn't handle well. Adding agent handoff let it transfer the conversation to a technical specialist agent with full context rather than giving a poor answer itself.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Specialist agents covered in the previous lesson each handle a narrow area well. Agent handoff is the connective mechanism that moves a task to the right specialist when the current one isn't the right fit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Handoff trigger | The condition or model decision that causes an agent to transfer a task |
| Handoff tool | A tool like transfer_to_billing that the LLM can call to request a handoff |
| Context transfer | Passing along relevant progress and information during a handoff |
| Input filter | A rule that decides which parts of the history the receiving agent sees |
| Receiving agent | The agent that takes over control after a handoff |
| Active agent | The agent that currently owns the conversation and answers the next user message |

### 3.2 Fundamental principles

A single agent without handoff gets stuck handling a task outside its strength. Agent handoff instead transfers the task to whichever agent is actually best suited. Two rules keep handoffs healthy. Each agent should only be able to hand off to a short known list of other agents. And the system must cap how many handoffs can happen in one turn so two agents cannot keep passing the user back and forth.

![Single agent without handoff getting stuck handling a task outside its strength compared with agent handoff transferring the task to whichever agent is actually best suited](../images/agent-handoff/1785917092201-966417397.png)

*This comparison shows exactly what agent handoff solves: avoiding a single agent being stuck with a task it isn't well suited for.*

### 3.3 Important components

- A handoff trigger recognizing that a task or sub-task is outside the current agent's strength.
- Context packaging capturing relevant progress before the transfer.
- The receiving agent taking over with that context intact.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - First agent recognizes the task needs a different specialty.
> - Agent packages its current context and progress.
> - Control is transferred to the more suitable agent.
> - Second agent continues the task with full context intact.

### 4.2 Internal processing

Internally the application keeps track of the active agent and the shared conversation history. On each turn it sends the history to the active agent's LLM along with that agent's tools and its handoff tools. If the model calls a handoff tool the application checks that the target is allowed. It adds a short handoff note to the history and switches the active agent. Then it runs the new agent on the same turn so the user gets an answer without asking again. The active agent is saved so the next user message goes straight to the specialist.

![First agent recognizing the task needs a different specialty agent packaging its current context and progress control transferred to the more suitable agent second agent continuing the task with full context intact](../images/agent-handoff/1785917094091-864598366.png)

*This flow is exactly the practical process behind smoothly transferring a task between agents.*

### 4.3 Data flow

Data flows like this. The user message and the history go to the active agent. The agent either replies or emits a handoff with a target and a short summary. The summary and the filtered history become the input of the receiving agent. Its reply goes back to the user and the history now records which agent said what. When to hand off what context to pass and who to hand off to are the three decisions in this flow.

![Agent handoff considerations including when to hand off recognizing a task is outside current strength what context to pass preserving progress across the handoff and who to hand off to choosing the actually best-suited agent](../images/agent-handoff/1785917095879-314047513.png)

*Recognizing these considerations together is exactly what a developer needs to implement reliable agent handoff.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A system with several specialist agents covering different strengths has the first agent detect a task outside its own specialty mid-task. Context and progress are packaged and transferred to the better-suited agent and the task continues seamlessly with the right agent in control.

![A system with several specialist agents covering different strengths first agent detecting a task outside its own specialty mid-task context and progress packaged and transferred to the better-suited agent task continuing seamlessly with the right agent in control](../images/agent-handoff/1785917097643-95364640.png)

*This end-to-end view is exactly how agent handoff fits into a real system of specialist agents working together.*

### 5.2 Component interaction

- The next lesson covers collaborative agents where several agents work on the same task at once.
- This builds directly on specialist agents covered in the previous lesson.
- It also connects to the router pattern covered in the next module that decides where a task should initially go before any handoff is needed.
- The Orchestration Frameworks category has an Agent Handoffs lesson that compares how different frameworks implement this.

### 5.3 Scalability considerations

A system with many specialist agents benefits from clear well-tested handoff logic since ambiguous handoff conditions become harder to manage as the number of specialists grows.

### 5.4 Where it fits in production

Production systems use agent handoff for tasks like escalating a conversation from a general assistant to a specialist without losing any context the user already provided.

---

## 6. Examples

### 6.1 Beginner example

A general assistant agent hands off a billing question to a dedicated billing specialist agent. The specialist sees the user's original message so the user does not have to repeat it.

### 6.2 Intermediate example

A support agent hands off a technical issue to a specialist agent with a short summary and the full conversation history. If the specialist finds the issue is really about billing it can hand off again but only up to a fixed limit. After that the system brings in a human.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support system starts every conversation with a general assistant handing off to a specialist billing or technical agent the moment the conversation clearly needs one without the customer repeating themselves.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of an agent handoff with context transfer. It uses only plain Python.

```python
# A simplified illustration of agent handoff

def general_agent(conversation):
    if "billing" in conversation[-1].lower():
        return {"handoff_to": "billing_agent", "context": conversation}
    return {"response": "How can I help you today?"}

def billing_agent(context):
    return f"Billing specialist reviewing: {context}"

if __name__ == "__main__":
    conversation = ["I have a question about my billing statement."]
    result = general_agent(conversation)

    if "handoff_to" in result:
        print(f"Handing off to: {result['handoff_to']}")
        final_response = billing_agent(result["context"])
        print(final_response)
    else:
        print(result["response"])
```

Output:

```text
Handing off to: billing_agent
Billing specialist reviewing: ['I have a question about my billing statement.']
```

### 7.2 Code explanation

- general_agent decides whether the conversation needs to be handed off to a specialist.
- billing_agent represents the receiving specialist continuing with the full conversation context passed along.
- Running this file prints the handoff decision and the specialist's response using the transferred context.

The next version is closer to a real system. A stub LLM either replies or asks for a handoff with a summary. The loop checks that the target is allowed records a handoff note keeps track of the active agent and stops after two handoffs by bringing in a human.

```python
def fake_llm(agent: str, history: list[dict]) -> dict:
    last = history[-1]["content"].lower()
    if agent == "triage" and "charged twice" in last:
        return {"handoff": "billing", "summary": "Customer says card was charged twice for order 4521"}
    if agent == "billing":
        return {"reply": "I can see two charges for order 4521. The duplicate will be reversed in 3 to 5 working days."}
    return {"reply": "Could you tell me a little more about the problem?"}


AGENTS = {"triage": "Front desk agent", "billing": "Billing specialist"}
ALLOWED_HANDOFFS = {"triage": ["billing"], "billing": ["triage"]}


def run_turn(history: list[dict], active: str, max_handoffs: int = 2) -> str:
    for _ in range(max_handoffs + 1):
        decision = fake_llm(active, history)
        if "reply" in decision:
            history.append({"role": "assistant", "agent": active, "content": decision["reply"]})
            return active
        target = decision["handoff"]
        if target not in ALLOWED_HANDOFFS[active]:
            raise ValueError(f"{active} may not hand off to {target}")
        print(f"handoff: {active} -> {target} ({decision['summary']})")
        history.append({"role": "system", "content": f"Handoff note: {decision['summary']}"})
        active = target
    history.append({"role": "assistant", "agent": active, "content": "Let me connect you to a human colleague."})
    return active


history = [{"role": "user", "content": "I was charged twice for order 4521"}]
active = run_turn(history, "triage")
print(f"active agent now: {AGENTS[active]}")
print(f"{active}: {history[-1]['content']}")

```

Output:

```text
handoff: triage -> billing (Customer says card was charged twice for order 4521)
active agent now: Billing specialist
billing: I can see two charges for order 4521. The duplicate will be reversed in 3 to 5 working days.
```

Because run_turn returns the active agent the next message from this customer goes straight to billing. Replace fake_llm with a model call where the handoff is offered as a tool and the loop stays the same.

### 7.3 Best coding practices

- Pass along enough context during a handoff that the receiving agent never needs to ask the user to repeat themselves.
- Make handoff conditions explicit and testable rather than relying on vague implicit judgment.

Keep a fixed allow list of handoff targets per agent and a cap on handoffs per turn. Both are cheap and they stop the most common handoff failure which is two agents passing the user back and forth.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OpenAI Agents SDK where you list other agents in an agent's handoffs. The SDK turns each one into a transfer tool for the model and supports an input filter and an on_handoff callback.
- LangGraph where a node or tool returns Command(goto=...) to move control to another agent. LangChain also publishes langgraph-swarm for handoff based teams.
- Multi-agent frameworks like CrewAI and AutoGen covered in the Prompting & APIs category. AutoGen's Swarm team uses handoff messages to pass control.
- Google's Agent Development Kit where a parent agent lists sub agents and the model can call transfer_to_agent.

### 8.2 Frameworks

LangGraph covered in the Prompting & APIs category is commonly used to model explicit handoff transitions between agents. A node returns a Command object that names the next node and updates the shared state in one step. The example below runs without an LLM so you can see the mechanics:

```python
from typing import Literal, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import Command


class ChatState(TypedDict):
    question: str
    handoff_note: str
    answer: str


def triage(state: ChatState) -> Command[Literal["billing", "tech"]]:
    topic = "billing" if "refund" in state["question"].lower() else "tech"
    return Command(goto=topic, update={"handoff_note": f"triage sent this to {topic}"})


def billing(state: ChatState) -> dict:
    return {"answer": f"Billing agent: refund started. ({state['handoff_note']})"}


def tech(state: ChatState) -> dict:
    return {"answer": f"Tech agent: please update the app and retry. ({state['handoff_note']})"}


builder = StateGraph(ChatState)
builder.add_node("triage", triage)
builder.add_node("billing", billing)
builder.add_node("tech", tech)
builder.add_edge(START, "triage")
builder.add_edge("billing", END)
builder.add_edge("tech", END)
graph = builder.compile()

for q in ["Where is my refund?", "The app crashes on login"]:
    print(graph.invoke({"question": q, "handoff_note": "", "answer": ""})["answer"])

```

Output:

```text
Billing agent: refund started. (triage sent this to billing)
Tech agent: please update the app and retry. (triage sent this to tech)
```

The Literal type hint on triage tells LangGraph which nodes it may jump to. That list is your allow list and it also shows up when you draw the graph.

### 8.3 Tools

Tracing tools such as LangSmith Langfuse or the built-in tracing in the OpenAI Agents SDK show each handoff as its own span. This makes it easy to check which agent answered and what context it received.

### 8.4 When to use each

Use a handoff when the specialist should take over the conversation with the user. Use a supervisor or the agent as a tool approach when one agent must stay in charge and combine results from others. Use a plain router at the start when the right agent is obvious from the first message and no mid-conversation switch is needed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Agent handoff ensures each part of a task is handled by the agent actually best suited for it.
- Preserving context across the handoff avoids the user or system repeating information unnecessarily.

### 9.2 Drawbacks

- Poorly defined handoff conditions can cause tasks to bounce between agents unnecessarily.
- Losing context during a handoff can produce a worse experience than not handing off at all.

### 9.3 Trade-offs

Agent handoff trades some added coordination complexity for genuinely better-suited handling of a task's different parts.

### 9.4 Common mistakes

- Not passing enough context during a handoff forcing a user to repeat information.
- Defining vague handoff conditions causing tasks to bounce unnecessarily between agents.
- Passing the whole raw history including another agent's tool outputs when a short summary would be clearer and cheaper.
- Forgetting to save the active agent so the next user message goes back to the front desk agent.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines explicit testable handoff conditions and ensures full context transfers reliably with every handoff.

### 10.2 Optimization techniques

Limit unnecessary handoffs by making the initial routing decision covered in the router pattern as accurate as possible. Give each handoff tool a clear one line description of when to use it because the model chooses handoffs from those descriptions.

### 10.3 Performance recommendations

Every handoff adds at least one extra LLM call before the user gets an answer. Cap handoffs per turn and test handoff scenarios explicitly to confirm context transfers correctly and the receiving agent picks up smoothly.

---

## 11. Real Company Usage

### 11.1 Zendesk

Zendesk's AI agents can hand a conversation over to a human agent in Zendesk with the conversation history attached so the customer does not repeat the problem.

### 11.2 Salesforce

Salesforce Agentforce Service Agent can escalate a conversation to a human service representative through Salesforce's routing so the case lands with the right team.

### 11.3 Intercom

Intercom's Fin AI agent hands the conversation to a human teammate when it cannot resolve the question and the teammate sees the full transcript.

### 11.4 OpenAI

OpenAI's Agents SDK makes handoffs a first class feature. Its public customer service example starts with a triage agent that hands off to FAQ and seat booking agents.

### 11.5 Google

Google's open source Agent Development Kit documents LLM driven delegation where an agent calls transfer_to_agent to pass control to one of its sub agents.

### 11.6 Microsoft

Microsoft's AutoGen framework has a Swarm team where agents pass control to each other with a HandoffMessage. Its documentation includes a travel agent and a flight refund example built this way.

### 11.7 Production architecture

A typical production architecture defines clear handoff conditions reliably transfers full context and monitors how often handoffs occur to catch unnecessary bouncing between agents.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that detects when a task needs handoff and transfers context to a specialist agent.

### 12.2 Step-by-step implementation

1. Write a function representing a general agent that detects when a handoff is needed.
2. Write a function representing a specialist agent receiving the handed-off context.
3. Test the full handoff flow with a sample conversation.
4. Discuss what context would be essential to pass during a real handoff.

### 12.3 Production-ready approach

A production-ready approach defines explicit testable handoff conditions reliably transfers full context and monitors handoff frequency for unnecessary bouncing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a receiving agent missing important context because it wasn't properly packaged and transferred during the handoff.

### 13.2 Debugging techniques

When a receiving agent seems to lack context check exactly what was packaged and passed during the handoff step.

### 13.3 Monitoring

Monitor handoff frequency and whether tasks bounce between agents unnecessarily that can reveal poorly defined handoff conditions.

### 13.4 Logging

Log every handoff including the context transferred supporting debugging of context loss or unnecessary bouncing.

### 13.5 Security

Ensure sensitive context transferred during a handoff still respects the same access controls as the original conversation.

### 13.6 Cost optimization

Reduce unnecessary handoffs by improving initial routing accuracy since every handoff adds some overhead to completing a task.

---

## 14. Summary

### 14.1 Key takeaways

- Agent handoff transfers a task to a better-suited agent preserving context across the transfer.
- Clear handoff conditions and reliable context transfer are essential for smooth handoffs.
- It connects specialist agents into a working coordinated system.

### 14.2 Important points to remember

- Define explicit testable handoff conditions.
- Always pass full relevant context during a handoff.
- The next lesson covers collaborative agents several agents working together on the same task at once.

### 14.3 Quick revision

Agent handoff transfers a task to a better-suited agent packaging and preserving context so the receiving agent can continue smoothly. The next lesson covers collaborative agents several agents working together on the same task at once.

