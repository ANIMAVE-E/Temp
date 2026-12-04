# Multi-Agent Communication

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/multi-agent-communication

The previous lesson covered multi-step reasoning inside a single agent. This lesson covers multi-agent communication. It extends multi-agent prompting from Module 3 Advanced Prompting Techniques with the practical detail of how agents pass structured information to each other.

![Agent A passing a structured message to agent B resulting in the second agent acting on the first agent's output](../images/multi-agent-communication/1785884796450-604635209.png)

*This is exactly what multi-agent communication handles: passing structured usable information from one agent to another so they can collaborate coherently.*

---

## 1. Introduction

### 1.1 What is it?

Multi-agent communication means defining a clear structured format for the messages agents pass to each other. One agent's output then becomes another agent's reliable input. A good message carries the content plus who sent it and who should read it and what kind of message it is and a trace id that links every message in one job.

### 1.2 Why does it exist?

Multi-agent communication exists because agents that pass loose free text to each other lose details and misread them. A model reading another model's paragraph has to guess which parts are facts and which are opinions and which are open questions. A fixed format removes the guessing.

### 1.3 Why should you learn it?

Most real multi-agent bugs are handoff bugs and not reasoning bugs. One agent drops a field or the next agent misreads it. If you can design and validate the messages between agents you can build systems where several specialised agents work together without silent failures.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A relay race only works if each runner hands off the baton cleanly at the right moment in the right way. Multi-agent communication ensures agents hand off information to each other just as cleanly and reliably.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's two-agent system had a research agent pass loosely formatted text to a writing agent that sometimes misread key details. Defining a clear structured message format between them eliminated the miscommunication.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-agent prompting in Module 3 Advanced Prompting Techniques introduced distinct collaborating roles. This lesson covers the practical mechanics of how information moves reliably between those roles.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-agent communication | A structured format for messages passed between collaborating agents |
| Handoff | The point where one agent's output becomes another agent's input |
| Coordinator | An agent specifically responsible for managing communication between others |

### 3.2 Fundamental principles

Isolated agents each work alone with no shared context. Multi-agent communication instead passes structured messages between agents.

![Isolated agents each working alone with no shared context compared with multi-agent communication passing structured messages between agents](../images/multi-agent-communication/1785884798467-987948922.png)

*This comparison shows exactly why structured communication matters once a task involves more than one agent working together.*

### 3.3 Important components

- A defined message format. Structured outputs from Module 4 make each agent produce data that matches a schema.
- Clear handoff points marking exactly when one agent's work becomes another agent's input.
- A coordination mechanism. This is either a designated coordinator agent or a fixed sequential flow.
- A trace id carried on every message so you can follow one job across all agents in your logs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a clear message format between agents.
> - One agent produces output in that format.
> - Another agent consumes that output as its input.
> - Agents collaborate coherently toward a shared goal.

### 4.2 Internal processing

Each agent is asked to return its result in a schema. Your code wraps that result in an envelope with the sender and receiver and message kind and trace id. Before the receiving agent sees anything your code validates the envelope and the payload. A valid message is turned into the receiving agent's prompt in a fixed layout. An invalid message never reaches the model. Your code sends an error message back to the sender or to the coordinator with the exact fields that failed. The sender can then retry with that feedback instead of the system carrying a broken handoff forward.

![Defining a clear message format between agents one agent producing output in that format another agent consuming it as input agents collaborating coherently toward a shared goal](../images/multi-agent-communication/1785884800232-261130946.png)

*This flow is exactly the practical mechanics behind reliable multi-agent collaboration whether two agents or many more are involved.*

### 4.3 Data flow

Common multi-agent communication patterns are sequential handoff from one agent to the next and shared memory or a blackboard that all agents read and write and a coordinator agent that decides who acts next. Between separate services agents can also talk over an open protocol such as Google's Agent2Agent protocol. That protocol defines how agents describe their skills and exchange tasks and messages over HTTP.

![Common multi-agent communication patterns including sequential handoff one agent to the next shared memory or a blackboard between agents and a coordinator agent managing communication](../images/multi-agent-communication/1785884802240-26110497.png)

*Choosing among these patterns is exactly the practical architectural decision behind designing a well-coordinated multi-agent system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A multi-agent system with distinct specialized roles passes structured messages between agents. Each agent consumes and produces compatible output resulting in the system collaborating coherently toward a shared goal.

![A multi-agent system with distinct specialized roles structured messages passed between agents each agent consuming and producing compatible output system collaborating coherently toward a shared goal](../images/multi-agent-communication/1785884804076-197338994.png)

*This end-to-end view is exactly how multi-agent communication ties a collection of specialized agents into one genuinely functioning coordinated system.*

### 5.2 Component interaction

- The next lesson covers dynamic prompt generation which builds a prompt on the fly from the current context.
- This connects directly to multi-agent prompting in Module 3 Advanced Prompting Techniques. This lesson gives the communication mechanics for those collaborating roles.
- It also connects to schema based outputs and Pydantic models in Module 4 Structured Outputs. Those are the usual tools for formalising an inter-agent message format.

### 5.3 Scalability considerations

As the number of agents grows a coordinator or well-defined shared format becomes increasingly important to avoid communication complexity growing unmanageably.

### 5.4 Where it fits in production

Production multi-agent systems define explicit tested message formats between agents rather than relying on loosely structured free text handoffs.

---

## 6. Examples

### 6.1 Beginner example

A research agent passes a structured JSON object to a writing agent instead of an unstructured paragraph of notes. The object separates key points from confidence and open questions so the writer knows exactly what is settled.

```python
import json

loose_handoff = "Found some stuff on solar. Prices fell a lot I think and storage is big now."

structured_handoff = {
    "topic": "solar power in India",
    "key_points": [
        "Module prices fell sharply between 2010 and 2023.",
        "New solar parks increasingly include battery storage.",
    ],
    "confidence": "medium",
    "open_questions": ["Latest state wise capacity numbers"],
}

message = json.dumps(structured_handoff)
received = json.loads(message)
print("points:", len(received["key_points"]))
print("needs follow up:", received["open_questions"][0])
```

Running it prints:

```text
points: 2
needs follow up: Latest state wise capacity numbers
```

### 6.2 Intermediate example

Several specialised agents write to a shared blackboard. A coordinator looks at which fields are still empty and picks the agent that should act next. No agent talks to another directly. They only read and write the shared state.

```python
blackboard = {"question": "Should we launch in Pune?", "market_size": None, "competitors": None, "recommendation": None}


def market_agent(board):
    board["market_size"] = "about 40000 target customers"


def competitor_agent(board):
    board["competitors"] = "two local players and one national brand"


def strategy_agent(board):
    board["recommendation"] = f"Launch in Pune. Market: {board['market_size']}. Competition: {board['competitors']}."


def coordinator(board):
    if board["market_size"] is None:
        return market_agent
    if board["competitors"] is None:
        return competitor_agent
    if board["recommendation"] is None:
        return strategy_agent
    return None


while (agent := coordinator(blackboard)) is not None:
    print("coordinator picks", agent.__name__)
    agent(blackboard)

print(blackboard["recommendation"])
```

Running it prints:

```text
coordinator picks market_agent
coordinator picks competitor_agent
coordinator picks strategy_agent
Launch in Pune. Market: about 40000 target customers. Competition: two local players and one national brand.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content production pipeline has a research agent pass structured findings to a writing agent that passes a structured draft to a review agent each handoff using a clearly defined schema producing reliable high-quality final content.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a two agent handoff with a validated message envelope. Pydantic checks both the envelope and the research payload. The second call sends a malformed message so you can see the receiving side reject it with a precise error instead of guessing.

```python
# A simplified illustration of structured communication between two agents

def research_agent(topic):
    # A placeholder for a real research agent, returning structured findings
    return {"topic": topic, "key_points": ["Point one about the topic.", "Point two about the topic."]}

def writing_agent(research_output):
    # A placeholder for a real writing agent, consuming the research agent's structured output
    points = " ".join(research_output["key_points"])
    return f"Summary of {research_output['topic']}: {points}"

if __name__ == "__main__":
    research_output = research_agent("renewable energy trends")
    print(f"Research agent output: {research_output}")

    final_summary = writing_agent(research_output)
    print(f"Writing agent output: {final_summary}")
```

Running the file prints:

```text
draft
Notes on renewable energy in India
- Rooftop solar capacity in India grew sharply after 2023. [https://example.org/solar]
- Battery storage tenders are now common for new solar parks. [https://example.org/storage]
error
findings.0.claim: String should have at least 10 characters; findings.0.source_url: Field required
```

### 7.2 Code explanation

- Finding and ResearchResult define the payload schema. Every finding needs a claim of at least 10 characters and a source URL.
- Message is the envelope. It has a trace id and a sender and receiver and a message kind limited to known values with Literal.
- research_agent stands in for a real research agent. It returns a Message instead of free text.
- writing_agent validates the raw JSON before using it. On failure it returns an error message that names each failing field so the sender can fix it and retry.
- Running the file prints a draft for the valid handoff and then an error that lists the two problems in the malformed one.

### 7.3 Best coding practices

- Define and validate a clear message schema for any inter-agent handoff rather than relying on loosely structured free text.
- Log every inter-agent message making it easy to debug where a miscommunication happened in a multi-agent system.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- CrewAI and AutoGen in Module 21 Frameworks and Tools are frameworks built for multi-agent collaboration.
- Pydantic from Module 4 Structured Outputs is well suited to defining and validating inter-agent message schemas.
- The OpenAI Agents SDK has handoffs where one agent passes the conversation to another agent.

### 8.2 Frameworks

LangGraph in Module 21 models agents as nodes in a graph with shared state. A node can return a Command that updates the state and names the next node to run. That is a structured handoff built into the framework.

### 8.3 Tools

Observability tools covered later in this category help trace and debug communication between multiple agents in a live system.

### 8.4 When to use each

Use structured multi-agent communication whenever a system involves more than one agent collaborating on a shared task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Structured communication reduces the risk of one agent misunderstanding another's output.
- It makes multi-agent systems easier to debug since every handoff has a clear checkable format.

### 9.2 Drawbacks

- Defining and maintaining message schemas adds design overhead compared to loosely structured communication.
- As agent count grows coordinating communication can become genuinely complex without careful design.

### 9.3 Trade-offs

Structured multi-agent communication trades some added design effort for meaningfully more reliable debuggable collaboration between agents.

### 9.4 Common mistakes

- Passing loosely formatted free text between agents risking misinterpretation of important details.
- Not logging inter-agent messages making multi-agent system failures hard to diagnose.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines explicit validated message schemas for any inter-agent communication in a production multi-agent system.

### 10.2 Optimization techniques

Use a coordinator agent or shared memory pattern once a system grows beyond a simple sequential handoff between two agents.

### 10.3 Performance recommendations

Test multi-agent communication specifically against malformed or unexpected messages confirming the receiving agent handles them gracefully.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced the Agent2Agent protocol in April 2025 and later moved it to the Linux Foundation. Each agent publishes an Agent Card in JSON that lists its skills and endpoint. Agents then exchange tasks and messages in a defined structure over HTTP.

### 11.2 OpenAI

The OpenAI Agents SDK supports handoffs. The model sees each possible handoff as a tool such as transfer_to_refund_agent. Calling it moves the conversation to that agent. You can also attach a typed input that the model must fill during the handoff.

### 11.3 Anthropic

Anthropic described its multi-agent research system in 2025. A lead agent plans the work and starts subagents in parallel. The team found that each subagent needs a clear objective and output format and task boundaries. Vague task messages led subagents to duplicate each other's work.

### 11.4 LangChain

LangGraph from LangChain supports supervisor and handoff patterns. Agents hand control to each other by returning a Command with the next agent and a state update. All agents share one typed state object.

### 11.5 Amazon

Amazon Bedrock supports multi-agent collaboration. A supervisor agent splits a request and routes parts to collaborator agents and then combines their replies.

### 11.6 Microsoft

Microsoft Research built AutoGen around agents that exchange messages in conversations such as group chats. In 2025 Microsoft announced the Microsoft Agent Framework which brings AutoGen and Semantic Kernel together for multi-agent workflows.

### 11.7 Production architecture

A typical production multi-agent architecture defines validated message schemas between agents logging every handoff for debugging and review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small two-agent system with a structured message format testing how the second agent handles both valid and malformed input from the first.

### 12.2 Step-by-step implementation

1. Define a structured message format between two agents.
2. Implement the first agent producing output in that format.
3. Implement the second agent consuming that structured output.
4. Test with a malformed message and observe how the second agent handles it.

### 12.3 Production-ready approach

A production-ready approach defines and validates structured message schemas logs every handoff and tests against malformed or unexpected messages.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a receiving agent silently misinterpreting a malformed or unexpected message from another agent producing a confusing downstream error.

### 13.2 Debugging techniques

When a multi-agent system produces an unexpected result inspect the exact message passed at each handoff to find where the miscommunication occurred.

### 13.3 Monitoring

Monitor message validation failures at each handoff point treating them as a real signal of communication reliability problems.

### 13.4 Logging

Log every inter-agent message in full making the complete data flow through a multi-agent system visible for debugging.

### 13.5 Security

Validate messages between agents just as carefully as external input since a compromised or malfunctioning agent could otherwise pass harmful content downstream.

### 13.6 Cost optimization

Reliable structured communication reduces wasted cost from retries or corrections caused by miscommunication between agents.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-agent communication defines a clear structured format for messages passed between collaborating agents.
- It reduces misinterpretation and makes multi-agent systems easier to debug.
- Common patterns include sequential handoff shared memory and a coordinator agent.

### 14.2 Important points to remember

- Define and validate explicit message schemas between agents.
- Log every inter-agent handoff for debugging.
- The next lesson covers dynamic prompt generation building a prompt on the fly based on context.

### 14.3 Quick revision

Multi-agent communication defines a clear structured message format between collaborating agents reducing misinterpretation and making the system easier to debug. The next lesson covers dynamic prompt generation building a prompt on the fly based on context.

