# How Context Flows in MCP

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/how-context-flows-in-mcp

The previous lesson compared MCP against proprietary plugin systems. This lesson goes deeper into a topic that has come up piece by piece across earlier modules. It traces exactly how context flows through an MCP based system from a user message to a model response and back.

![A user message moving through the host client and server with tool and resource results flowing back through a context store into the model](../images/how-context-flows-in-mcp/1785840351311-758218101.png)

*Context is not one thing it is several pieces that get combined right before the model sees them.*

---

## 1. Introduction

### 1.1 What is it?

Context flow is the path that conversation history, resource contents, prompts and tool results travel through an MCP system before they reach the model. It also covers the path new information travels after the model responds, including requests that servers send back to the client.

### 1.2 Why does it exist?

Context has to flow deliberately because a model only ever sees what is placed in its input. If context is dropped duplicated or mixed up between sessions the model answers with the wrong information or none at all.

### 1.3 Why should you learn it?

This topic pulls together the Context Management module the Context Sharing concept from Advanced MCP Concepts and the Messages and Session Lifecycle topics from MCP Fundamentals into one end-to-end mental model that is exactly what a strong system design answer needs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A support agent loses track of an earlier answer**
> 
> A support assistant looks up a customer account in one turn then in a later turn is asked to update that same account. If the account details from the first lookup were not carried forward as context the assistant has to look them up again or worse guesses.

### 2.2 Business problem

> 💡 **Lost context means repeated work and wrong answers**
> 
> Every dropped piece of context is either a repeated tool call that costs latency or a wrong answer that costs trust. Companies running production assistants care deeply about getting this flow right.

### 2.3 Why this concept is needed

> 💡 **Multi-step multi-server systems need an explicit context story**
> 
> Once an assistant spans several tool calls and several MCP servers context does not flow automatically. Someone has to design where it lives how it is combined and when it is trimmed or the system falls apart under real use.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Conversation history | The sequence of past user and model messages in the session |
| Resource content | Data pulled in from an MCP resource and placed into context |
| Tool result | Output from a tool call that becomes part of the ongoing context |
| Context window | The combined set of information actually sent to the model on a given turn |
| Context propagation | Passing context along as a request moves between components |
| Context compression | Shrinking accumulated context so it fits within model limits |
| Control model | Who decides when each MCP primitive enters context. Tools are model controlled, resources are application controlled and prompts are user controlled |
| Sampling | A server asking the client's model to generate text. The host decides what context to include and can ask the user to approve |
| Elicitation | A server asking the user for missing information through the client in the middle of a task |
| Roots | Folders or URIs the client tells a server it may work inside, such as the open project folder |

### 3.2 Fundamental principles

Context should flow through one clear path rather than several inconsistent ones. Every piece of context, whether it comes from history, a resource or a tool result, should be traceable back to where it came from. That matters both for debugging and for trust in the final answer. A second principle is that servers never see the conversation directly. The host decides what each server receives as tool arguments and what each server's output adds to the model's input.

### 3.3 Important components

- Host that owns the overall session and often the final context assembly
- Client that requests resources and tools and receives their results
- Server that produces resource content and tool results
- Context store that holds accumulated context across turns
- Compression logic that keeps the context window within limits

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Tracing one turn of context flow**
> 
> - A user sends a message to the host
> - The host adds the message to conversation history
> - The client may fetch a resource or call a tool through a server
> - The server returns resource content or a tool result
> - The client hands that result back to the host
> - The host combines history resource content and tool results into one context window
> - The model receives that combined context and produces a response
> - The response is added back into history for the next turn

### 4.2 Internal processing

Internally resource and tool results travel as normal MCP messages exactly as described in the MCP Communication Protocol module. Each primitive enters context in its own way. The model asks for tool calls, so tool results arrive because the model wanted them. Resources are picked by the application or the user and attached to the conversation, such as a file the user selects. Prompts are templates the user picks, often as slash commands. Context can also flow the other way. A server can send a sampling request asking the client's model to write something, or an elicitation request asking the user a question. In both cases the host stays in control of what is shared.

### 4.3 Data flow

![Conversation history resource contents and tool call results all feeding into one combined context window that becomes the model input](../images/how-context-flows-in-mcp/1785840353108-747939591.png)

*The model never sees these three sources separately it sees whatever the host decided to combine.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![A session starting with capability negotiation context accumulating each turn being compressed when too large and ending when the session closes](../images/how-context-flows-in-mcp/1785840354561-155380172.png)

### 5.2 Component interaction

The host is usually the single place where context assembly happens since it is the only component that sees the full conversation plus every tool and resource result. Servers stay focused on the request in front of them and never talk to each other. If a fact from the docs server is needed by the ticket server, the host passes it as part of the tool arguments the model writes.

### 5.3 Scalability considerations

As sessions run longer context can grow past what a model can accept that is exactly why context compression covered in the Context Management module matters. In multi-server setups context also has to be merged from more than one source without duplicating overlapping information.

### 5.4 Where it fits in production

![A model receiving merged context assembled from two different servers combined by the client before reaching the model](../images/how-context-flows-in-mcp/1785840356100-869769367.png)

*Multi-server context sharing was introduced conceptually in Advanced MCP Concepts this is what it looks like end to end.*

---

## 6. Examples

### 6.1 Beginner example

A single turn assistant where context flow is simple. One user message goes in, the model may call one tool, the tool result is added and the model answers. There is no history to carry forward to the next turn.

### 6.2 Intermediate example

A multi turn assistant reads a ticket resource in the first turn. In the second turn the user asks a follow up and the model answers from the ticket text still held in context without reading the resource again.

### 6.3 Real-world production example

> 💡 **Context flow across a multi-server assistant**
> 
> In a production assistant spanning a docs server and a ticket server context flow means a fact fetched from docs in one turn stays available when the ticket server is called two turns later without either server ever needing to know about the other.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but complete host side example with the MCP Python SDK 2.x and tiktoken. A tickets server offers a resource template and a tool. The host reads a resource, calls a tool and tags every entry with its source. When the context goes over a token budget it drops whole old turns so a tool call is never separated from its result, while pinned resources stay.

```python
import asyncio

import tiktoken
from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("tickets")
TICKETS = {"42": "status: open, owner: Asha, issue: refund not received"}


@server.resource("tickets://{ticket_id}")
def ticket(ticket_id: str) -> str:
    """One support ticket."""
    return TICKETS[ticket_id]


@server.tool()
def add_comment(ticket_id: str, text: str) -> str:
    """Add a comment to a ticket."""
    return f"comment added to ticket {ticket_id}"


ENC = tiktoken.get_encoding("o200k_base")


class ContextWindow:
    def __init__(self, budget_tokens: int):
        self.budget = budget_tokens
        self.system = "You are a support assistant."
        self.resources: dict[str, str] = {}
        self.turns: list[list[dict[str, str]]] = []

    def new_turn(self, user_text: str):
        self.turns.append([{"role": "user", "source": "user", "text": user_text}])

    def add(self, role: str, source: str, text: str):
        self.turns[-1].append({"role": role, "source": source, "text": text})

    def render(self) -> str:
        lines = [f"[system] {self.system}"]
        lines += [f"[resource {uri}] {text}" for uri, text in self.resources.items()]
        for turn in self.turns:
            lines += [f"[{m['role']} from {m['source']}] {m['text']}" for m in turn]
        return "\n".join(lines)

    def tokens(self) -> int:
        return len(ENC.encode(self.render()))

    def fit(self):
        while self.tokens() > self.budget and len(self.turns) > 1:
            self.turns.pop(0)


async def main():
    ctx = ContextWindow(budget_tokens=90)
    async with Client(server) as client:
        ctx.new_turn("What is the status of ticket 42?")
        res = await client.read_resource("tickets://42")
        ctx.resources["tickets://42"] = res.contents[0].text
        ctx.add("assistant", "model", "Ticket 42 is open and owned by Asha.")

        ctx.new_turn("Tell Asha the customer called again.")
        ctx.add("assistant", "model", "calling add_comment")
        result = await client.call_tool("add_comment", {"ticket_id": "42", "text": "Customer called again"})
        ctx.add("tool", "tickets.add_comment", result.content[0].text)

        ctx.new_turn("Also what is our refund policy?")
        print(f"before fit: {ctx.tokens()} tokens, {len(ctx.turns)} turns")
        ctx.fit()
        print(f"after fit: {ctx.tokens()} tokens, {len(ctx.turns)} turns")
        print(ctx.render())


asyncio.run(main())

```

Running the file prints this output.

```text
before fit: 105 tokens, 3 turns
after fit: 76 tokens, 2 turns
[system] You are a support assistant.
[resource tickets://42] status: open, owner: Asha, issue: refund not received
[user from user] Tell Asha the customer called again.
[assistant from model] calling add_comment
[tool from tickets.add_comment] comment added to ticket 42
[user from user] Also what is our refund policy?
```

### 7.2 Code explanation

The tickets server exposes tickets://{ticket_id} as a resource template and add_comment as a tool. The host reads tickets://42 once and pins it in resources so the fact is not repeated in history every turn. Each turn is a group of messages so trimming removes a whole turn at a time. Many model APIs reject a tool result whose matching tool call was removed, which is why item by item trimming is risky. fit counts real tokens with tiktoken and keeps dropping the oldest turn until the context fits the budget of 90 tokens. The output shows the first turn removed while the ticket resource and the latest tool call and result survive. The source tags such as tickets.add_comment show where each line came from.

### 7.3 Best coding practices

- Keep one clear function or component responsible for final context assembly
- Pin resource content instead of re-adding it to history on every turn
- Count tokens and trim or summarize before the limit rather than waiting for a model error about context length
- Trim whole turns so a tool call and its result always stay together
- Tag context entries with their source so debugging a bad answer is easier

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK and TypeScript SDK for building the client and host pieces that assemble context
- tiktoken or a model provider's token counting API for measuring context size before sending it to a model

### 8.2 Frameworks

- LangGraph state and checkpointers for passing and saving context between steps in a multi step agent
- The OpenAI Agents SDK sessions feature which stores conversation history across runs

### 8.3 Tools

- MCP Inspector for observing exactly what resource and tool content a server returns
- Tracing tools for following a piece of context from its source through to the final model input

### 8.4 When to use each

Use simple in-memory context management like the example above for a prototype. Bring in a framework memory module once the system needs persistence across sessions or more advanced summarization strategies.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear context flow makes multi-turn multi-server conversations feel coherent
- Caching resource content avoids redundant tool calls
- Tagged traceable context makes debugging wrong answers much easier

### 9.2 Drawbacks

- Context management adds real code and real bugs of its own
- Poorly tuned trimming can drop information the model actually still needs
- Merging context from multiple servers can silently duplicate overlapping facts

### 9.3 Trade-offs

- Keeping more history improves coherence but increases context size and cost
- Aggressive summarization saves space but can lose nuance
- Centralizing context assembly simplifies debugging but creates a single component every request depends on

### 9.4 Common mistakes

- Letting context grow unbounded until a request fails with a length error
- Re-fetching a resource every turn instead of keeping content already retrieved
- Trimming single messages so a tool result loses its matching tool call
- Mixing context from two tenants or two unrelated sessions in a shared store

---

## 10. Best Practices

### 10.1 Industry standards

- Set an explicit context size budget and enforce it in code not by hoping it stays small
- Tag every context entry with its source history resource or tool result
- Summarize old turns instead of dropping them silently

### 10.2 Optimization techniques

- Cache resource content keyed by its URI
- Deduplicate overlapping facts when merging context from multiple servers
- Summarize long tool outputs before adding them to history

### 10.3 Performance recommendations

- Measure context size in tokens before every model call not after a failure
- Prefer trimming least-recent turns over trimming randomly
- Keep resource caches scoped to a session not shared globally across unrelated sessions

---

## 11. Real Company Usage

### 11.1 Google

Gemini models have very long context windows, yet Google's own guidance still recommends caching repeated content and keeping prompts focused. A bigger window does not remove the need to decide what belongs in it.

### 11.2 OpenAI

OpenAI's Responses API can store conversation state on the server and continue it with previous_response_id, and the Agents SDK offers sessions that keep history across runs. These are ready made versions of the context store in this lesson.

### 11.3 Anthropic

Anthropic designed the MCP primitives with separate control: tools for the model, resources for the application and prompts for the user. Its API also offers prompt caching and context editing features that remove old tool results as a conversation grows.

### 11.4 LangChain

LangGraph saves agent state with checkpointers after every step so a multi step conversation can resume later with the same context. It also provides helpers for trimming message history by token count.

### 11.5 Amazon

Amazon Bedrock AgentCore Memory gives agents managed short term memory for the current session and long term memory across sessions, which is the context store pattern offered as a service.

### 11.6 Microsoft

Microsoft 365 Copilot grounds answers in data from Microsoft Graph such as mail, files and meetings and only uses items the signed in user can already access. This is context assembly with an access check at every source.

### 11.7 Production architecture

![Context from two different servers each passing through an access check before reaching a shared context store with one blocked at a tenant boundary](../images/how-context-flows-in-mcp/1785840358044-513747034.png)

*Merging context safely means checking access at each source a concern this module explores further in Multi-Tenant MCP Systems.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the ContextWindow from the code example into a small multi turn assistant that talks to two different MCP servers and keeps their results coherent across three or more turns.

### 12.2 Step-by-step implementation

1. Start with the ContextWindow class and two small MCP servers such as tickets and docs
2. Add a user turn then read a resource from the first server and pin it
3. Add a follow up turn that depends on that pinned content
4. Call a tool on the second server and add its result to the same turn
5. Print the assembled context and its token count before each simulated model call
6. Lower the budget and confirm whole old turns are dropped first while pinned resources stay

### 12.3 Production-ready approach

In production back the context store with persistent storage so sessions survive a restart. Summarize older turns instead of only dropping them, refresh pinned resources when the server sends a resource updated notification and scope every store to one user and one tenant.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Context silently exceeding a model limit and truncating from the wrong end
- Stale resource content served from cache after the underlying data changed
- Context from one session leaking into another due to a shared unscoped cache

### 13.2 Debugging techniques

- Log the exact assembled context sent to the model for a failing turn
- Check resource cache freshness against the underlying source when an answer looks outdated
- Reproduce a multi-turn bug by replaying the same sequence of messages against a test session

### 13.3 Monitoring

Track average and maximum context size per session and alert before sessions start hitting model context limits rather than after users see failures.

### 13.4 Logging

Log context size and composition per turn history length resource count tool result count without logging full sensitive content unless actively debugging.

### 13.5 Security

Scope context stores per session and per tenant strictly. Context is often where sensitive data ends up and the Context Security topic from earlier in this category applies directly here.

### 13.6 Cost optimization

Smaller well-curated context windows cost less per model call. Caching and summarization are the two biggest levers for keeping context lean without losing important information.

---

## 14. Summary

### 14.1 Key takeaways

- Context flows from history, resources, prompts and tool results into one combined window before the model sees it
- Tools are model controlled, resources are application controlled and prompts are user controlled
- The host assembles context and servers never see the conversation directly
- Sampling and elicitation let servers ask the client for model output or user input while the host stays in control

### 14.2 Important points to remember

- Tag context by source to make debugging easier
- Scope context stores per session and per tenant to avoid leaks
- The next lesson How to Scale MCP Servers looks at scaling the servers that produce this context under real load

### 14.3 Quick revision

- History plus resource content plus tool results equals the context window
- Cache and trim deliberately do not let context grow unbounded
- Up next: how to scale MCP servers

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/how-context-flows-in-mcp/1785840359514-65868176.png)

