# Prompt Composition

*AI Engineer › MCP › MCP Prompts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompt-composition

The previous lesson covered prompt discovery and how a client learns which prompts a server offers. This lesson covers prompt composition. It examines how a larger template can be built by combining smaller reusable prompt fragments rather than copying the same text into every prompt.

![A base prompt used to build specialized prompt A and specialized prompt B](../images/prompt-composition/1785827441489-920343687.png)

*Prompt composition is exactly this: reusing a shared base to build multiple specialized templates rather than duplicating shared content across each one.*

---

## 1. Introduction

### 1.1 What is it?

Prompt composition is the practice of building a prompt from smaller shared fragments such as tone rules or an output format or a checklist. The MCP protocol has no special feature for it. It is done in the server code before prompts/get returns its messages so the client only ever sees the final result.

### 1.2 Why does it exist?

Composition exists because many prompts share common elements like guidelines or formatting instructions and duplicating these everywhere creates a maintenance burden.

### 1.3 Why should you learn it?

As a prompt library grows composition becomes essential for keeping shared content consistent and easy to update in one place.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company style guide gets referenced by many different documents rather than copied into each one individually so updating it once updates everything that references it. Prompt composition applies this same principle to shared prompt content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team with ten different prompts each copy-pasting the same tone and formatting guidelines faces a real maintenance burden updating all ten every time those shared guidelines need a change.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without composition shared content inevitably drifts out of sync across different prompts as some get updated and others are forgotten.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fragment | A small reusable piece of prompt text such as tone rules or an output format |
| Base prompt | A shared fragment or message list reused across several specialised prompts |
| Composition | Combining shared fragments with task specific content to build a complete prompt |
| Fragment drift | The problem where copied text falls out of sync because only some copies were updated |

### 3.2 Fundamental principles

Without composition guidelines copy-pasted across prompt 1 and prompt 2 create duplicated maintenance since updating one does not automatically update the other.

![Guidelines copy pasted into prompt 1 and prompt 2 causing duplicated maintenance](../images/prompt-composition/1785827443369-486147484.png)

*This is exactly the problem prompt composition is designed to solve replacing duplicated content with one shared reusable fragment.*

### 3.3 Important components

- Shared fragments which hold text that many prompts need.
- A compose step in the server code which joins fragments with task specific content.
- Message level composition where a shared helper builds the whole list of user and assistant messages.
- Fragment drift which is the maintenance problem composition avoids.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A team spots text repeated across several prompts such as tone guidelines.
> - They move it into one named fragment in the server code.
> - Each specialised prompt combines that fragment with its own task specific text when prompts/get runs.
> - Changing the shared fragment changes every prompt that uses it on the next request.

### 4.2 Internal processing

A shared guidelines fragment can be reused by both prompt 1 and prompt 2 keeping them consistent without duplicating the underlying content.

![Shared guidelines reused by prompt 1 and prompt 2](../images/prompt-composition/1785827444966-627132442.png)

*This shared reuse is exactly what composition achieves keeping content consistent across many prompts from one single source of truth.*

### 4.3 Data flow

A composed prompt usually layers shared guidelines first and task specific content after them. Remember that MCP prompt messages only have user and assistant roles so the shared guidelines go into the first user message rather than a system message.

![Shared guidelines plus task specific content producing a complete prompt](../images/prompt-composition/1785827446449-593660390.png)

*This layering is exactly how composition works in practice combining a stable shared foundation with content unique to each specific prompt.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A composed prompt on the server is built from shared reusable fragments keeping the overall prompt library consistent and maintainable.

![A host connecting through a client to a server composed prompt built from shared reusable fragments](../images/prompt-composition/1785827448165-785789966.png)

*This end-to-end view is exactly how composition fits within the broader architecture letting a growing prompt library stay maintainable over time.*

### 5.2 Component interaction

- The next lesson covers prompt security which examines how prompts can be attacked and protected.
- This connects to prompt templates covered earlier in this module which composition builds on.
- It also connects to prompt reusability later in this module since composition is one of the main techniques for reuse.

### 5.3 Scalability considerations

Composition scales well as a prompt library grows since shared updates only need to happen in one place rather than across every individual prompt.

### 5.4 Where it fits in production

Production prompt libraries with more than a handful of templates commonly rely on composition to stay maintainable and consistent.

---

## 6. Examples

### 6.1 Beginner example

Two support prompts that share one guidelines fragment. Each adds its own line about the kind of question. Section 7 shows them in full.

### 6.2 Intermediate example

A family of code review prompts built from three fragments. Tone and output format are shared and a checklist is picked per review type. A helper builds the full message list so each prompt is a single line.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import AssistantMessage, MCPServer, Message, UserMessage

mcp = MCPServer("Review Server")

TONE = "Be direct and kind. Explain why, not only what."
OUTPUT_FORMAT = "Answer as a numbered list. Put the most serious issue first."
CHECKLISTS = {
    "security": "Look for injection, hard coded secrets and missing input checks.",
    "performance": "Look for N+1 queries, repeated work inside loops and large copies.",
}


def compose(*parts: str) -> str:
    return "\n".join(part for part in parts if part)


def review_messages(focus: str, code: str) -> list[Message]:
    return [
        UserMessage(compose(TONE, CHECKLISTS[focus], OUTPUT_FORMAT)),
        AssistantMessage("Ready. Send the code."),
        UserMessage(f"Code to review:\n{code}"),
    ]


@mcp.prompt()
def security_review(code: str) -> list[Message]:
    """Review code for security problems"""
    return review_messages("security", code)


@mcp.prompt()
def performance_review(code: str) -> list[Message]:
    """Review code for performance problems"""
    return review_messages("performance", code)


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.get_prompt("security_review", {"code": "query = 'SELECT * FROM users WHERE id=' + uid"})
        for message in result.messages:
            print(f"[{message.role}] {message.content.text}")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
[user] Be direct and kind. Explain why, not only what.
Look for injection, hard coded secrets and missing input checks.
Answer as a numbered list. Put the most serious issue first.
[assistant] Ready. Send the code.
[user] Code to review:
query = 'SELECT * FROM users WHERE id=' + uid
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production support team maintains one shared tone and escalation guidelines fragment composing it into ten different task-specific support prompts letting a single guideline update instantly improve every one of them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example with MCP Python SDK 2.x. Two prompts share one GUIDELINES fragment and an in-process client requests both.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Support Server")

GUIDELINES = "Reply politely in at most four sentences and address the customer by name."


@mcp.prompt()
def order_issue(name: str, question: str) -> str:
    """Draft a reply to an order question"""
    return f"{GUIDELINES}\n\nCustomer {name} asks about an order: {question}"


@mcp.prompt()
def billing_issue(name: str, question: str) -> str:
    """Draft a reply to a billing question"""
    return f"{GUIDELINES}\n\nCustomer {name} asks about billing: {question}"


async def main() -> None:
    async with Client(mcp) as client:
        for prompt, question in [("order_issue", "Where is my package?"), ("billing_issue", "Why was I charged twice?")]:
            result = await client.get_prompt(prompt, {"name": "Priya", "question": question})
            print(result.messages[0].content.text)
            print("---")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
Reply politely in at most four sentences and address the customer by name.

Customer Priya asks about an order: Where is my package?
---
Reply politely in at most four sentences and address the customer by name.

Customer Priya asks about billing: Why was I charged twice?
---
```

### 7.2 Code explanation

- GUIDELINES is defined once and used by both prompts.
- Each prompt adds its own task specific line after the shared fragment.
- The client sees two normal prompts. Composition happens entirely inside the server.
- Changing GUIDELINES and restarting the server changes both prompts at once.

### 7.3 Best coding practices

- Move text into a shared fragment once it appears in two or three prompts.
- Keep composition one or two levels deep so anyone can still read the final prompt.
- Write a test that renders every prompt so a change to a shared fragment is checked everywhere.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plain Python string joins and f strings which are enough for most composition.
- Jinja templates with includes when fragments get larger.
- The official MCP SDKs which do not provide a composition feature so composition stays a coding practice inside the server.

### 8.2 Frameworks

Frameworks outside MCP offer similar ideas. LangChain prompt templates can be combined with the + operator and Jinja supports template inheritance. The same patterns work inside an MCP prompt function.

### 8.3 Tools

MCP Inspector shows the final composed messages for any prompt. Use it after changing a shared fragment to check every prompt that depends on it.

### 8.4 When to use each

Use composition whenever genuinely shared content appears across more than one or two prompts avoiding it for content that is only ever used once.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Composition keeps shared content consistent across a growing prompt library.
- Updating a shared base fragment automatically improves every prompt that composes it.

### 9.2 Drawbacks

- Overly deep composition can make it harder to understand a given prompt's final complete content.
- A poorly designed base fragment affects every prompt that relies on it.

### 9.3 Trade-offs

Composition trades some added indirection for significantly better consistency and maintainability across a growing prompt library.

### 9.4 Common mistakes

- Duplicating shared content across prompts instead of extracting it into a reusable fragment.
- Composing so many layers that a prompt's final content becomes hard to trace and understand.

---

## 10. Best Practices

### 10.1 Industry standards

Extract shared content into named fragments and keep composition shallow so the final prompt is easy to trace. Give each fragment one clear job such as tone or format or checklist.

### 10.2 Optimization techniques

Keep shared fragments focused on genuinely common content avoiding overly specific details that would not actually apply everywhere.

### 10.3 Performance recommendations

Joining a few strings costs microseconds so composition has no real runtime cost. The main concern is keeping the final prompt short enough that it does not waste the model's context window.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain lets developers combine prompt templates and reuse partial templates. Teams that move such prompts into an MCP server usually keep the same fragments as plain Python constants.

### 11.2 Jinja

Jinja templates support includes and inheritance. Larger prompt libraries often store fragments as Jinja files and render them inside the prompt function.

### 11.3 Official reference servers

The MCP reference servers keep each prompt small and build messages in plain code. That is the same pattern used in this lesson and it shows that composition needs no protocol support.

### 11.4 Support teams

Support teams often keep one shared tone and escalation fragment and compose it into many task prompts so a policy change is made in one place. This is a general pattern rather than a claim about one company.

### 11.5 Engineering teams

Engineering teams often compose review prompts from a shared coding standard plus a checklist for security or performance or accessibility as in the intermediate example above.

### 11.6 GitHub

GitHub Copilot lets a repository keep shared custom instructions in one file that applies to every chat request. It is the same idea of writing shared guidance once instead of repeating it in each prompt.

### 11.7 Production architecture

A typical production prompt library keeps fragments in one module and composes them in each prompt function. It renders every prompt in a test so a shared change is checked everywhere.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build two prompts composing a shared base fragment and confirm updating the base improves both.

### 12.2 Step-by-step implementation

1. Build two prompts that share a common GUIDELINES fragment.
2. Request both through a client and confirm they show the same guidelines.
3. Change GUIDELINES once and restart the server.
4. Request both again and confirm both show the update without any other change.
5. Add a third prompt that reuses the helper from the intermediate example.

### 12.3 Production-ready approach

A production-ready approach identifies genuinely shared content early and extracts it into reusable fragments before duplication becomes a maintenance problem.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a prompt that still holds an old pasted copy of the guidelines instead of using the shared fragment. It keeps giving old advice after everyone thinks the guidelines were updated.

### 13.2 Debugging techniques

When prompts give inconsistent guidance search the server code for copies of the guidelines text. Every prompt should reference the fragment by name.

### 13.3 Monitoring

Keep a simple map of which prompts use which fragments. It tells you how many prompts a change to one fragment will affect.

### 13.4 Logging

Log the final fully composed prompt content for debugging since it can be harder to trace than a single flat template.

### 13.5 Security

Review shared fragments carefully since a mistake there spreads to every prompt that uses them. Never compose user supplied text into the guidelines part. Keep it in its own labelled message after the guidelines.

### 13.6 Cost optimization

Composition reduces the ongoing maintenance cost of keeping shared content consistent across a growing prompt library.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt composition builds prompts from smaller shared fragments inside the server code.
- It avoids fragment drift caused by copying the same text into many prompts.
- A shared helper can build whole message lists so each prompt stays one line.

### 14.2 Important points to remember

- Extract shared content into named fragments as a prompt library grows.
- Keep composition shallow so the final prompt is easy to read.
- The next lesson covers prompt security which examines how prompts can be attacked and protected.

### 14.3 Quick revision

Prompt composition builds prompts from shared reusable fragments and avoids the drift that copied text causes. The client only sees the final messages. The next lesson covers prompt security which examines how prompts can be attacked and protected.

