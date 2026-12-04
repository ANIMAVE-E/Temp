# Multi-Agent Collaboration in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/multi-agent-collaboration

The previous lesson covered agent workflows where code fixes the order of steps for one agent. Some tasks are better split between several agents that each have their own instructions and tools. This lesson covers multi-agent collaboration with MCP: how agents can be exposed as MCP servers and how they share work through a common MCP server and how a review loop settles disagreements.

![A research agent and a writing agent both working toward a shared goal producing a combined output](../images/multi-agent-collaboration/1785832794182-318771698.png)

*This is exactly what multi-agent collaboration looks like: specialized agents each doing their part combining their work into a single shared outcome.*

---

## 1. Introduction

### 1.1 What is it?

Multi-agent collaboration means two or more agents with different roles working on one shared goal. Each agent has its own system prompt and its own set of tools and usually its own context window. In an MCP system collaboration happens in two common ways. An agent can be wrapped as an MCP server so other agents call it like a tool. Or several agents can read and write a shared MCP server such as a notes board or a ticket system.

### 1.2 Why does it exist?

One agent with fifty tools and a huge prompt gets confused. It picks the wrong tool and its context fills with details from unrelated sub tasks. Splitting the work gives each agent a small focused context and a short tool list. A separate reviewer also catches mistakes the writer cannot see in its own output.

### 1.3 Why should you learn it?

Research assistants and coding agents and content pipelines increasingly use several cooperating agents. Multi-agent systems are also easy to overbuild. You need to know when a second agent helps and how to stop agents from looping or contradicting each other.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A newspaper desk in Delhi has a reporter who gathers facts and a sub editor who writes the copy and a fact checker who compares the copy with the reporter's notes. They all work from the same shared notes file. If the checker finds a wrong name the copy goes back to the sub editor. Nobody does everything and the shared file is how they coordinate.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech blog team asks one agent to research and write and fact check posts about UPI. The single agent writes from memory and states that RBI runs UPI. It is actually run by NPCI. A collaborating setup with a researcher that posts sourced facts and a reviewer that checks every claim against those facts catches the error before publishing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agent to agent communication in the Advanced MCP Concepts module covered how agents exchange messages. Workflows in the previous lesson covered fixed steps for one agent. Collaboration combines them: several agents with distinct roles exchanging work through MCP with a clear rule for who decides when they disagree.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Specialised agent | An agent with one role and its own prompt and tools such as researcher or reviewer |
| Agent as a tool | An agent wrapped in an MCP server so another agent calls it through one tool |
| Shared workspace | A common MCP server such as a notes board that several agents read and write. Also called a blackboard |
| Handoff | Passing control and the needed context from one agent to another |
| Review loop | A writer and a reviewer iterate until the reviewer approves or a round limit is reached |
| Conflict resolution | The rule that decides when agents disagree such as the reviewer wins or a human decides |

### 3.2 Fundamental principles

A single generalist agent carries every detail in one context. Specialised agents each carry only what their role needs. Collaboration works when three things are clear: who owns which part and what format the handoff uses and what happens when agents disagree.

![One agent doing everything alone compared with specialized agents collaborating together](../images/multi-agent-collaboration/1785832796161-312273701.png)

*This comparison is exactly why multi-agent collaboration matters: it lets specialization improve overall quality much like a team of specialists usually outperforms one generalist.*

### 3.3 Important components

- Role definitions: a short system prompt and a narrow tool list per agent.
- Communication channel: direct tool calls between agents or a shared MCP server.
- Handoff format: structured notes such as kind and author and content instead of free text.
- Stopping rule: a maximum number of rounds and an escalation path to a human.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The goal is split into roles such as research and writing and review.
> - The researcher calls its tools and posts facts to the shared board.
> - The writer reads the facts and posts a draft.
> - The reviewer checks the draft against the facts and posts approved or a list of problems.
> - If problems are found the writer revises. The loop stops on approval or after the round limit.
> - Without agreement the work goes to a human.

### 4.2 Internal processing

Every interaction is an MCP call. The researcher's post_note and the writer's read_notes are ordinary tools/call requests to the same server. Each agent has its own client session. The server is the single source of truth so agents never need to pass long histories to each other.

![A shared goal driving a research agent then a writing agent then a review agent each contributing in turn](../images/multi-agent-collaboration/1785832798194-513834431.png)

*This flow is exactly the standard multi-agent collaboration pattern letting each specialized agent contribute its part toward one shared outcome.*

### 4.3 Data flow

When the reviewer rejects a draft its review note is the input for the writer's next round. A round limit guarantees the loop ends. A human tie breaker handles the cases that the agents cannot settle.

![Two agents disagreeing a resolution rule or human tiebreaker settling it and collaboration continuing](../images/multi-agent-collaboration/1785832799851-335760665.png)

*This is exactly why conflict resolution matters: without it disagreement between collaborating agents could stall progress indefinitely.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A coordinator starts the agents and enforces the round limit. The researcher and writer and reviewer each connect to the shared board server. The researcher may also connect to its own private servers such as search.

![A coordinator directing a research agent a writing agent and a review agent toward one shared output](../images/multi-agent-collaboration/1785832802031-370107953.png)

*This end-to-end view is exactly how multi-agent collaboration fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Agent to agent communication from the Advanced MCP Concepts module is the messaging layer used here.
- Agent workflows from the previous lesson can define the fixed order of the roles.
- Context sharing from the Advanced MCP Concepts module explains why a shared server beats copying histories between agents.
- The next lesson covers agent orchestration which formalises how a coordinator assigns and tracks the agents' work.

### 5.3 Scalability considerations

Every extra agent adds model calls and tokens. Anthropic reported that its multi-agent research system used about 15 times more tokens than a normal chat. Collaboration pays off only for tasks valuable enough to justify that cost. Parallel agents speed up wide tasks such as researching ten companies but they need a shared workspace that handles concurrent writes.

### 5.4 Where it fits in production

Production systems use collaboration for research reports and code generation with review and content pipelines. They keep the number of agents small and log every handoff so a bad result can be traced to the agent that produced it.

---

## 6. Examples

### 6.1 Beginner example

The simplest form of collaboration is an agent as a tool. The travel research agent below has private helpers for fares and weather. Another agent sees only one tool research_trip and gets back a short brief. The caller does not need to know how the research is done.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

FARE_TABLE = {("Delhi", "Goa"): 5400, ("Delhi", "Kochi"): 6100}
WEATHER = {"Goa": "sunny 31 C", "Kochi": "heavy rain 26 C"}

travel_agent = MCPServer("travel-research-agent")


def lookup_fare(source: str, city: str) -> int:
    return FARE_TABLE[(source, city)]


def lookup_weather(city: str) -> str:
    return WEATHER[city]


@travel_agent.tool()
def research_trip(source: str, cities: list[str]) -> list[str]:
    """Research agent: compares fares and weather for candidate cities and returns a short brief per city."""
    return [f"{city}: fare Rs {lookup_fare(source, city)}, weather {lookup_weather(city)}" for city in cities]


async def main():
    async with Client(travel_agent) as coordinator:
        tools = (await coordinator.list_tools()).tools
        print("coordinator sees:", [t.name for t in tools])
        result = await coordinator.call_tool("research_trip", {"source": "Delhi", "cities": ["Goa", "Kochi"]})
        for line in result.structured_content["result"]:
            print(line)


asyncio.run(main())
```

```text
coordinator sees: ['research_trip']
Goa: fare Rs 5400, weather sunny 31 C
Kochi: fare Rs 6100, weather heavy rain 26 C
```

### 6.2 Intermediate example

Section 7 uses a shared board server with three agents and a review loop. The writer first states from memory that RBI runs UPI. The reviewer flags RBI as unsupported by the posted facts. The writer revises using the researcher's fact and the reviewer approves in round 2.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic described its Research feature as a lead agent that plans the work and starts several subagents to search in parallel. Each subagent has its own context window and returns condensed findings to the lead agent. A separate step adds citations. This is collaboration through delegation with a clear owner for the final answer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Three agents share one MCP board server and each agent has its own client session. The agent logic is simple Python so it runs without an API key. In a real system the writer and reviewer would be model calls with role prompts and the round limit and board would stay exactly the same.

```python
import asyncio
import re

from mcp import Client
from mcp.server.mcpserver import MCPServer

board = MCPServer("shared-board")
NOTES: list[dict[str, str]] = []


@board.tool()
def post_note(author: str, kind: str, content: str) -> int:
    """Add a note to the shared board. kind is fact or draft or review."""
    NOTES.append({"author": author, "kind": kind, "content": content})
    return len(NOTES)


@board.tool()
def read_notes(kind: str) -> list[dict[str, str]]:
    """Read every note of one kind in the order they were posted."""
    return [n for n in NOTES if n["kind"] == kind]


async def read(client: Client, kind: str) -> list[dict[str, str]]:
    return (await client.call_tool("read_notes", {"kind": kind})).structured_content["result"]


async def researcher(client: Client) -> None:
    facts = [
        "UPI processed 20 billion transactions in a single month in 2025",
        "UPI is run by NPCI",
    ]
    for fact in facts:
        await client.call_tool("post_note", {"author": "researcher", "kind": "fact", "content": fact})


async def writer(client: Client, round_no: int) -> None:
    facts = " ".join(n["content"] for n in await read(client, "fact"))
    reviews = await read(client, "review")
    operator = "RBI"
    if reviews:
        print(f"writer read review: {reviews[-1]['content']}")
        operator = re.search(r"run by (\w+)", facts).group(1)
    draft = f"UPI, run by {operator}, crossed 20 billion transactions in a single month in 2025."
    await client.call_tool("post_note", {"author": "writer", "kind": "draft", "content": draft})
    print(f"round {round_no} draft: {draft}")


async def reviewer(client: Client) -> bool:
    facts = " ".join(n["content"] for n in await read(client, "fact"))
    draft = (await read(client, "draft"))[-1]["content"]
    unsupported = [w for w in re.findall(r"\b[A-Z]{2,}\b", draft) if w not in facts]
    verdict = "approved" if not unsupported else f"unsupported names {unsupported}"
    await client.call_tool("post_note", {"author": "reviewer", "kind": "review", "content": verdict})
    return not unsupported


async def main(max_rounds: int = 3) -> None:
    async with Client(board) as r, Client(board) as w, Client(board) as v:
        await researcher(r)
        for round_no in range(1, max_rounds + 1):
            await writer(w, round_no)
            if await reviewer(v):
                print("reviewer: approved")
                break
        else:
            print("no agreement, sending to a human editor")
        print("notes on board:", len(NOTES))


asyncio.run(main())
```

```text
round 1 draft: UPI, run by RBI, crossed 20 billion transactions in a single month in 2025.
writer read review: unsupported names ['RBI']
round 2 draft: UPI, run by NPCI, crossed 20 billion transactions in a single month in 2025.
reviewer: approved
notes on board: 6
```

### 7.2 Code explanation

- The board server is the shared workspace. post_note and read_notes are the only way agents exchange work.
- Each note has author and kind and content. This structured handoff lets each agent read only what it needs such as the writer reading facts and reviews.
- Three Client sessions connect to the same server just as three separate agent processes would.
- The reviewer checks every all caps name in the draft against the posted facts. RBI is not in the facts so it is rejected. This mirrors a reviewer prompt that says only allow claims found in the research notes.
- The writer reads the latest review and revises using the facts. The for loop with else gives up after max_rounds and hands the work to a human.
- The final count of 6 notes is 2 facts and 2 drafts and 2 reviews which is the full audit trail of the collaboration.

### 7.3 Best coding practices

- Give each agent one role and only the tools that role needs.
- Use structured notes with an author field so every claim can be traced to the agent that made it.
- Always set a round limit and an escalation path.
- Let the reviewer check against shared evidence and not against its own memory.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK to expose agents and shared workspaces as servers.
- OpenAI Agents SDK with handoffs between agents and MCP server support.
- Microsoft AutoGen and CrewAI for role based agent teams.
- LangGraph for multi-agent graphs with supervisor and network patterns.

### 8.2 Frameworks

MCP connects agents to tools and data. The Agent2Agent protocol known as A2A started by Google and now hosted by the Linux Foundation targets direct communication between independent agents across vendors. Many systems use both: A2A or framework handoffs between agents and MCP for each agent's tools.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse and the OpenAI Agents SDK tracing view show each agent's calls on one timeline. They are essential to see which agent introduced an error.

### 8.4 When to use each

| Situation | Pattern |
|---|---|
| A specialist capability that many agents need | Agent as a tool behind an MCP server |
| Several agents building one artifact | Shared workspace server with structured notes |
| Output quality needs an independent check | Writer and reviewer loop with a round limit |
| Small task one model handles well | A single agent with no collaboration |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each agent has a small focused context and tool list which improves accuracy.
- An independent reviewer catches errors the writer misses.
- Agents can run in parallel on independent sub tasks.

### 9.2 Drawbacks

- Token cost and latency grow with every agent and every round.
- Agents may make conflicting decisions when they do not share enough context. Cognition's essay Don't Build Multi-Agents argues this point strongly for coding agents.
- Errors are harder to trace without good logging.

### 9.3 Trade-offs

Collaboration trades cost and complexity for focus and independent checking. It suits wide tasks with separable parts and tasks where a review step clearly improves quality. It suits poorly tasks where every decision depends on every other decision.

### 9.4 Common mistakes

- Adding agents for roles that one agent with a good prompt already handles.
- Passing free text between agents so the next agent misreads the handoff.
- No round limit so a writer and reviewer argue until the budget runs out.

---

## 10. Best Practices

### 10.1 Industry standards

Start with one agent. Add a second agent only for a clear reason such as an independent review or parallel research. Give every agent a narrow role and a clear output format.

### 10.2 Optimization techniques

Use a cheaper model for simple roles such as fact extraction and a stronger model for planning and review. Have subagents return short summaries and not raw tool output.

### 10.3 Performance recommendations

Run independent agents in parallel. Keep the shared workspace fast and indexed by kind and task id so reads stay cheap as notes grow.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's engineering post on its multi-agent research system describes a lead agent with parallel subagents. It reported large gains over a single agent on its internal research evaluation along with much higher token use.

### 11.2 OpenAI

The OpenAI Agents SDK has handoffs as a core feature so one agent can pass a conversation to a specialist agent. Agents in the SDK can use MCP servers as tool sources.

### 11.3 Google

Google introduced the Agent2Agent protocol for communication between agents from different vendors and moved it to the Linux Foundation. It is designed to complement MCP.

### 11.4 Microsoft

Microsoft Research built AutoGen for multi-agent conversations and Magentic-One as a team of agents for web and file tasks led by an orchestrator.

### 11.5 Cognition

Cognition the company behind the Devin coding agent published Don't Build Multi-Agents. It argues that agents working in parallel without full shared context make conflicting choices. It is a useful counterpoint before you split a task.

### 11.6 Research

Projects such as MetaGPT and ChatDev assign software team roles to agents. Work on multi-agent debate showed that agents critiquing each other's answers can improve reasoning on some benchmarks.

### 11.7 Production architecture

A typical production system has a coordinator that assigns roles and a shared workspace server for structured handoffs. Each agent has its own MCP servers and there is a round limit with human escalation. Tracing covers every agent's calls.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a three agent team that writes a short explainer on a topic such as FASTag. Use the section 7 board as the shared workspace.

### 12.2 Step-by-step implementation

1. Give the researcher a search tool that returns three fixed facts with a source for each.
2. Store the source with each fact note and make the writer include the source in brackets after each sentence.
3. Make the reviewer reject any sentence without a source that matches a fact note.
4. Run the researcher for two topics in parallel with asyncio.gather and check the board has both sets of facts.
5. Force disagreement by making the writer always miss one source and confirm the human escalation message appears after 3 rounds.

### 12.3 Production-ready approach

Replace the Python agents with model calls that have role prompts. Store the board in a database with a task id. Expose it as a Streamable HTTP server and log each agent's calls with the task id.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent reading notes from another task because the board is not filtered by task id. Another is a reviewer and writer that loop on the same issue because the writer never sees the review.

### 13.2 Debugging techniques

Read the board in order. The author field shows which agent introduced a wrong claim. Then replay just that agent with the same inputs.

### 13.3 Monitoring

Track rounds per task and escalation rate and tokens per agent. A rising number of rounds means the writer and reviewer prompts disagree on the standard.

### 13.4 Logging

Log every note with task id and author and time. Log every model call per agent with its token count.

### 13.5 Security

Give each agent only the tools its role needs. A writer should not have a publish tool. Treat notes from other agents as untrusted text because a researcher that read a malicious web page can pass injected instructions along.

### 13.6 Cost optimization

Cap rounds and use smaller models for simple roles. Summarise before handing off so the next agent reads a few lines instead of pages.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-agent collaboration splits a goal across agents with narrow roles.
- With MCP agents collaborate by calling each other as tools or by sharing a workspace server.
- A review loop with a round limit and human escalation settles disagreements.

### 14.2 Important points to remember

- Add agents only when they clearly help because cost grows quickly.
- Use structured handoffs and log the author of every claim.
- The next lesson covers agent orchestration where a coordinator assigns and tracks work across agents.

### 14.3 Quick revision

Specialised agents share work through MCP: an agent as a tool or a shared board. A reviewer checks against shared facts and a round limit ends the loop. The next lesson covers agent orchestration.

