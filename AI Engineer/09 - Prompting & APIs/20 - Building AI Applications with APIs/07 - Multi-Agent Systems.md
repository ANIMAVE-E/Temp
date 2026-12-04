# Multi-Agent Systems

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/multi-agent-systems

The previous lesson covered AI workflows where your code chains focused LLM steps in a fixed order. This lesson covers multi agent systems. Here several agents each with its own role instructions and tools work together on one task and pass work between each other.

![Agent one and agent two collaborating together toward one shared goal](../images/multi-agent-systems/1785845287545-39507508.png)

*This is exactly what a multi-agent system is: several agents working together each contributing toward a shared goal.*

---

## 1. Introduction

### 1.1 What is it?

A multi agent system is an application made of two or more agents. Each agent is an LLM with its own system prompt and often its own tools as you saw in the AI Agents lesson. A coordinator or a fixed handoff order decides which agent works next and the agents share results through messages or a shared store.

### 1.2 Why does it exist?

One agent with a huge prompt and twenty tools gets confused. It picks the wrong tool forgets instructions and is hard to debug. Splitting the job among specialists such as a researcher a writer and a checker keeps each prompt short and each tool set small. A separate checker agent also catches mistakes the writer did not notice.

### 1.3 Why should you learn it?

Multi agent designs are common in research assistants customer support with separate billing and technical agents and coding tools with planner and reviewer agents. Knowing when they help and when they only add cost is an important design skill. Frameworks such as CrewAI and AutoGen in the Frameworks and Tools module are built around this idea.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A newsroom has reporters who gather facts writers who draft the story and fact checkers who send it back if a claim has no source. Nobody does everything. A multi agent system organises AI agents in the same way with clear roles and handoffs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A single agent asked to research write and fact check a report kept adding confident claims that were not in its sources. Adding a separate checker agent whose only job was to compare each claim with the gathered facts caught these errors before the report reached a reader.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Workflows from the previous lesson fix every step in code. Multi agent systems add agents that each decide how to do their part and can send work back to each other. They help when sub tasks need different instructions tools or a separate reviewer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi agent system | Several agents with different roles working together on one task |
| Specialist agent | An agent with its own system prompt and tools for one kind of sub task |
| Coordinator | An agent or code function that assigns work to specialists and combines results; also called orchestrator or supervisor |
| Handoff | Passing the task and its context from one agent to another |
| Shared state | A common store such as a dict or database where agents read and write results |
| Reviewer loop | A checker agent that sends work back for revision until it passes or a round limit is hit |

### 3.2 Fundamental principles

A coordinator directs specialists such as a research agent a writing agent and a fact check agent. Each specialist sees only what it needs. The two most common shapes are a supervisor that calls specialists like tools and a handoff chain where each agent passes the work on. Either way the system needs clear message formats and a round limit.

![A coordinator agent directing Research Agent Writing Agent and Fact-Check Agent](../images/multi-agent-systems/1785795438006-439211884.png)

*This division of labor into specialized agents is exactly what defines a multi-agent system distributing a complex task across focused specialized contributors.*

### 3.3 Important components

- Specialist agents each with a narrow role short instructions and only the tools it needs.
- A coordinator that assigns sub tasks and decides when the work is done.
- A handoff format such as JSON with fields for task facts and feedback.
- Shared state that holds results so agents do not repeat work.
- Limits on rounds tokens and time for the whole system.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break a larger task into sub-tasks suited to different specialized agents.
> - Assign each sub-task to its matching specialist agent.
> - Have agents hand off their results to the next agent in the process as needed.
> - Combine all specialist contributions into the final coherent output.

### 4.2 Internal processing

A task moves from the research agent which gathers facts to the writing agent which drafts from those facts to the fact check agent which verifies the draft. If the checker finds an unsupported claim it hands the draft back to the writer with feedback. The loop ends when the checker approves or the round limit is reached.

![A task assigned going through Research Agent gathering facts Writing Agent drafting answer Fact-Check Agent verifying producing final output](../images/multi-agent-systems/1785795439509-951919768.png)

*This handoff sequence between specialized agents is exactly how a multi-agent system turns a complex task into a coordinated pipeline of expert contributions.*

### 4.3 Data flow

With a single agent one generalist prompt handles everything. With a multi agent system each specialist handles one part. Each extra agent is another set of LLM calls so this only pays off when specialisation clearly improves the result.

![A single agent being one generalist handling everything and a multi-agent system being specialists each handling what they do best](../images/multi-agent-systems/1785795440938-116595223.png)

*This specialization is exactly the practical advantage multi-agent systems offer over relying on a single do-everything agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Agents coordinate through shared state. In the simplest case it is a Python dict passed between them. In production it is a database or a framework managed state such as a LangGraph graph state. Every agent reads the parts it needs and writes its result back so the coordinator always knows the current status.

![Shared memory letting agents coordinate using common information](../images/multi-agent-systems/1785795442379-117861502.png)

*This shared state is what keeps several specialised agents working on the same task with the same facts instead of in isolation.*

### 5.2 Component interaction

- Each agent uses tool calling and the agent loop from the AI Agents lesson for its own sub task.
- The coordinator is often a router like the classify step in the AI Workflows lesson.
- The next lesson covers voice assistants which add speech input and output on top of these patterns.

### 5.3 Scalability considerations

Every agent adds LLM calls and every handoff resends context. Cost and latency grow with the number of agents and rounds. Keep the number of agents small run independent specialists in parallel and pass short summaries rather than full transcripts between agents.

### 5.4 Where it fits in production

Multi agent systems fit tasks with clearly different sub tasks such as research then writing then review or support triage that routes to billing technical and sales specialists. For simple tasks a single agent or a workflow is cheaper and easier to run.

---

## 6. Examples

### 6.1 Beginner example

Two specialist agents with different system prompts. The researcher lists facts and the writer turns them into a paragraph without adding new facts. It needs an OPENAI_API_KEY.

```python
from openai import OpenAI

client = OpenAI()

def run_agent(instructions, task):
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[
            {"role": "system", "content": instructions},
            {"role": "user", "content": task},
        ],
    )
    return response.choices[0].message.content

RESEARCHER = "You are a researcher. List 5 short factual bullet points on the topic. No opinions."
WRITER = "You are a writer. Turn the given bullet points into one clear paragraph. Add no new facts."

topic = "How UPI payments work in India"
facts = run_agent(RESEARCHER, topic)
article = run_agent(WRITER, f"Topic: {topic}\nFacts:\n{facts}")
print(article)
```

Each agent is the same model with a different system prompt. The writer only sees the researcher's output which keeps its job narrow.

### 6.2 Intermediate example

A coordinator that routes each support message to a specialist. The triage agent returns JSON with the team name and the code checks it before handing off.

```python
import json
from openai import OpenAI

client = OpenAI()

SPECIALISTS = {
    "billing": "You handle billing: payments, invoices and refunds. Be precise about amounts.",
    "technical": "You handle technical problems: app crashes, login errors and bugs. Give clear steps.",
    "sales": "You handle plans and pricing questions. Be helpful and brief.",
}

def triage(message):
    response = client.chat.completions.create(
        model="gpt-5-mini",
        response_format={"type": "json_object"},
        messages=[
            {"role": "system", "content": "Pick the team for this message. Reply as JSON: "
                                          '{"team": "billing" | "technical" | "sales"}'},
            {"role": "user", "content": message},
        ],
    )
    team = json.loads(response.choices[0].message.content).get("team")
    return team if team in SPECIALISTS else "technical"

def handle(message):
    team = triage(message)
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[
            {"role": "system", "content": SPECIALISTS[team]},
            {"role": "user", "content": message},
        ],
    )
    return team, response.choices[0].message.content

print(handle("I was charged twice for my October invoice."))
```

The code falls back to the technical team if the triage reply is not one of the allowed teams. Never trust a routing decision from the model without checking it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic has described its multi agent research system in which a lead agent plans the research and starts several sub agents that search in parallel and then combines their findings. It reported better results on broad research questions but also much higher token use than a single agent which is the core trade off of this pattern.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete multi agent system that runs offline. Each agent's run method stands in for an LLM call with that role's instructions. The coordinator runs a reviewer loop with a round limit and the agents share a board dictionary.

```python
from dataclasses import dataclass

FACTS_DB = {
    "upi": [
        "UPI was launched by NPCI in 2016.",
        "UPI lets users pay using a virtual payment address.",
        "One UPI app can link accounts from many banks.",
    ]
}

@dataclass
class Agent:
    name: str
    role: str

    def run(self, board):
        if self.name == "researcher":
            board["facts"] = FACTS_DB[board["topic"]]
            return f"found {len(board['facts'])} facts"
        if self.name == "writer":
            sentences = list(board["facts"])
            if "feedback" not in board:
                sentences.append("UPI is the only payment system in India.")
            board["draft"] = " ".join(sentences)
            return "draft revised" if "feedback" in board else "first draft written"
        if self.name == "checker":
            claims = [s.strip() + "." for s in board["draft"].split(".") if s.strip()]
            unsupported = [c for c in claims if c not in board["facts"]]
            if unsupported:
                board["feedback"] = unsupported
                return f"rejected: {unsupported[0]}"
            board["approved"] = True
            return "approved"

def coordinator(topic, max_rounds=3):
    researcher = Agent("researcher", "gathers facts")
    writer = Agent("writer", "drafts text from facts only")
    checker = Agent("checker", "rejects any claim not in the facts")
    board = {"topic": topic}
    print(f"{researcher.name}: {researcher.run(board)}")
    for _ in range(max_rounds):
        print(f"{writer.name}: {writer.run(board)}")
        print(f"{checker.name}: {checker.run(board)}")
        if board.get("approved"):
            return board["draft"]
    return None

if __name__ == "__main__":
    final = coordinator("upi")
    print("final:", final)

# researcher: found 3 facts
# writer: first draft written
# checker: rejected: UPI is the only payment system in India.
# writer: draft revised
# checker: approved
# final: UPI was launched by NPCI in 2016. UPI lets users pay using a virtual payment address. One UPI app can link accounts from many banks.
```

### 7.2 Code explanation

- The researcher fills the shared board with facts. In a real system it would call a search or retrieval tool.
- The writer's first draft adds a claim that is not in the facts. This mimics the confident unsupported claims LLMs often add.
- The checker compares every sentence with the facts and hands the draft back with feedback when something is unsupported.
- The coordinator runs the writer and checker loop until approval or max_rounds and returns None if the agents never agree.

### 7.3 Best coding practices

- Give each agent one clear responsibility and only the tools it needs.
- Define handoff formats as structured data not free text.
- Always set a round limit for loops between agents.
- Log every handoff with the sending agent the receiving agent and the payload.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- CrewAI for role based crews of agents with tasks.
- LangGraph for supervisor and handoff patterns built as graphs with shared state.
- Microsoft AutoGen for conversational multi agent setups.
- The OpenAI Agents SDK which supports handoffs between agents.

### 8.2 Frameworks

These frameworks are covered in the Frameworks and Tools module. They provide handoffs shared state round limits and tracing so you do not have to build them by hand. Learn the plain pattern first so you understand what the framework is doing.

### 8.3 Tools

Tracing tools such as LangSmith Langfuse and the OpenAI Agents SDK tracing view show each agent's calls and handoffs in one timeline. Evaluation runs should compare the multi agent setup with a single agent on the same test set to prove it is worth the extra cost.

### 8.4 When to use each

Start with one agent. Move to a workflow when the steps are fixed. Move to multiple agents only when sub tasks need clearly different instructions or tools or when a separate reviewer measurably improves quality.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each agent has a short focused prompt and a small tool set which improves reliability.
- A separate reviewer agent catches errors the author agent missed.
- Independent specialists can run in parallel on different parts of a task.

### 9.2 Drawbacks

- More LLM calls mean higher cost and latency.
- Information can be lost or distorted at handoffs.
- Agents can loop by sending work back and forth without a round limit.

### 9.3 Trade-offs

Multi-agent systems trade added coordination complexity for meaningfully better results on genuinely complex multi-faceted tasks.

### 9.4 Common mistakes

- Using several agents for a task one agent could handle.
- Passing long free text transcripts between agents instead of structured summaries.
- No round limit on reviewer loops.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to keep the number of agents small give each a narrow role use structured handoffs set round and budget limits and trace every handoff.

### 10.2 Optimization techniques

Pass only what the next agent needs. Use smaller models for simple roles such as routing and checking formats. Run independent specialists in parallel.

### 10.3 Performance recommendations

Measure each agent separately: how often the checker rejects how many rounds a task takes and where tokens are spent. Improve the weakest agent first.

---

## 11. Real Company Usage

### 11.1 Anthropic: multi agent research

Anthropic published an engineering post on how it built Claude's Research feature as a multi agent system with a lead agent and parallel sub agents.

### 11.2 OpenAI: Agents SDK handoffs

OpenAI's Agents SDK includes handoffs as a core feature so one agent can pass a conversation to a more specialised agent.

### 11.3 Microsoft: AutoGen

Microsoft Research created AutoGen an open source framework for building applications where multiple agents converse to solve tasks.

### 11.4 CrewAI

CrewAI is an open source framework built around crews of role based agents with defined tasks and processes.

### 11.5 Amazon: Bedrock multi agent collaboration

Amazon Bedrock Agents supports multi agent collaboration where a supervisor agent coordinates specialist agents.

### 11.6 LangChain: LangGraph

LangChain's LangGraph documents supervisor and swarm style multi agent architectures built as graphs with shared state.

### 11.7 Production architecture

A typical production system uses a supervisor agent a few specialists with narrow tools structured handoffs shared state in a database round and budget limits and full tracing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a three-agent pipeline for research writing and fact-checking testing it on a real research question.

### 12.2 Step-by-step implementation

1. Implement a research agent that gathers facts on a topic.
2. Implement a writing agent that drafts only from those facts.
3. Implement a fact check agent that rejects unsupported claims and sends feedback.
4. Add a coordinator with a round limit and a shared state dict.
5. Compare quality cost and latency with a single agent doing the whole task.

### 12.3 Production-ready approach

A production ready approach uses structured handoffs round and budget limits tracing of every agent call and an evaluation set that proves the multi agent design beats a single agent.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is agents passing work back and forth forever because the reviewer's criteria are vague. Give the reviewer concrete checks and always set a round limit.

### 13.2 Debugging techniques

Test each agent on its own with fixed inputs. Then replay a full run from the logged handoffs to find the first agent whose output went wrong.

### 13.3 Monitoring

Monitor each agent's individual success rate and contribution identifying which specific agent needs improvement.

### 13.4 Logging

Log every agent handoff including what gets passed between agents providing full traceability for debugging.

### 13.5 Security

Give each agent only the tools and data it needs. A research agent that reads web pages should not also have a tool that sends emails because injected text could misuse it.

### 13.6 Cost optimization

Every agent and round adds tokens. Use small models for simple roles pass short summaries between agents and stop as soon as the reviewer approves.

---

## 14. Summary

### 14.1 Key takeaways

- A multi agent system splits a task among specialist agents with their own roles and tools.
- A coordinator or handoff chain decides who works next and shared state holds results.
- Use it only when specialisation or a separate reviewer clearly improves results.

### 14.2 Important points to remember

- Keep agents few and their roles narrow.
- Use structured handoffs and always set a round limit.
- The next lesson covers voice assistants which add speech input and output to LLM applications.

### 14.3 Quick revision

Multi agent systems split a task among specialist agents coordinated by a supervisor or a handoff chain with shared state and round limits. They help when roles truly differ but cost more than a single agent. The next lesson covers voice assistants.

