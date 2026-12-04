# What Are MCP Prompts?

*AI Engineer › MCP › MCP Prompts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/what-are-mcp-prompts

Module 7 covered tools which are the model controlled action primitive. Module 8 now turns to prompts which are the user controlled template primitive. Prompts were first introduced in Module 2 and this module covers them in full depth.

![A user selecting a prompt template filling in parameters producing a structured message to the model](../images/what-are-mcp-prompts/1785826911998-710012612.png)

*This is exactly what a prompt is: a user controlled template the subject this entire module explores in much greater depth.*

---

## 1. Introduction

### 1.1 What is it?

An MCP prompt is a reusable message template that a server exposes and a user chooses to run. It has a name and a description and a list of arguments. When the user picks it and fills in the arguments the server returns a ready made list of messages that the host adds to the conversation with the model.

### 1.2 Why does it exist?

Prompts exist to let a server package up a well-designed reusable request pattern that a user can trigger directly rather than needing to write it from scratch every time.

### 1.3 Why should you learn it?

Prompts are how a server shares its best ways of asking for things. This module covers templates and dynamic prompts and parameters and discovery and composition and security and reusability. This first lesson sets up the basic model that the rest build on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu with pre-designed combo meals lets a customer pick a well-thought-out option instead of ordering every ingredient separately. A prompt works similarly giving a user a pre-designed request template instead of writing every instruction from scratch.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team keeps writing slightly different versions of the same code review request to their AI assistant. A prompt template exposed by a server standardizes this into one well-designed reusable request the user can trigger directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without prompts well-designed request patterns would need to be manually recreated by every user rather than packaged once and reused consistently.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt | A user controlled message template exposed by a server |
| Prompt name | The unique identifier a client uses to request the template |
| Prompt description | A short human readable explanation of what the template does |
| Prompt arguments | The named values a user fills in before the template is used. Each can be marked required |
| prompts/list | The request a client sends to find out which prompts a server offers |
| prompts/get | The request a client sends with a prompt name and argument values to receive the filled messages |

### 3.2 Fundamental principles

A tool is model controlled a resource is application controlled and a prompt is user controlled completing the three core MCP primitives first covered in Module 2.

![A tool as model controlled a resource as application controlled and a prompt as user controlled](../images/what-are-mcp-prompts/1785826916071-674437513.png)

*This contrast is exactly the foundation this module builds on now examining prompts with much greater depth.*

### 3.3 Important components

- The prompt name which the user or host selects.
- The prompt description which explains to the user what the template produces.
- Prompt arguments which the user fills in. They are passed as strings.
- The returned messages. Each has a role of user or assistant and content such as text or an embedded resource.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server registers a prompt with a name and description and its expected arguments. It declares the prompts capability during initialisation.
> - A client discovers the available prompts with a prompts/list request.
> - The host shows them to the user often as slash commands. The user selects one and fills in its arguments.
> - The client sends prompts/get with the name and argument values.
> - The server fills in the template and returns a list of messages. The host places them in the conversation and the model then answers.

### 4.2 Internal processing

Common prompt examples include summarising a document and reviewing code and translating text. Each is a request pattern that someone has already tuned so other users do not have to.

![summarize_document code_review and translate_text as prompt examples](../images/what-are-mcp-prompts/1785826917715-575747348.png)

*These examples are exactly the kind of user controlled template a prompt is meant to represent each packaging a well-designed request a user can trigger directly.*

### 4.3 Data flow

This module reopens the prompt primitive from Module 2. It moves on to templates and dynamic generation and parameters and discovery and composition and security and reusability.

![Module 7 complete covering tools model controlled actions in full depth and Module 8 starting with mcp prompts beginning with what are prompts](../images/what-are-mcp-prompts/1785826914249-940789859.png)

*This transition marks the start of a full module dedicated entirely to the prompt primitive going far beyond its introductory coverage in Module 2.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A prompt template on the server gets triggered by a user and ultimately delivers a structured message the AI model receives as the start of a request.

![A host connecting through a client to a server prompt template triggered by a user and received by the model](../images/what-are-mcp-prompts/1785826920330-792049045.png)

*This end-to-end view is exactly where a prompt fits within the broader MCP architecture covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers prompt templates which structure reusable requests in more depth.
- This connects to the prompts lesson in Module 2 which first introduced the three primitives.
- It also connects to context injection in the Prompting and APIs course since the messages a prompt returns become part of the context sent to the model.

### 5.3 Scalability considerations

A server can expose many prompts. prompts/list supports pagination with a cursor so a client can load a large library page by page. Servers can also send a list changed notification when their set of prompts changes.

### 5.4 Where it fits in production

Production servers commonly use prompts to standardize common high-value requests across an entire team or organization.

---

## 6. Examples

### 6.1 Beginner example

A summarize prompt with one argument called text. It wraps whatever the user pastes in a clear instruction. This is the smallest useful prompt.

### 6.2 Intermediate example

A debug_error prompt with two arguments that returns a short conversation instead of one message. The assistant message sets up how the model should continue. The file below defines both prompts and requests them through an in-process client. The language argument has a default so the client can leave it out.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import AssistantMessage, MCPServer, Message, UserMessage

mcp = MCPServer("Writing Server")


@mcp.prompt()
def summarize(text: str) -> str:
    """Summarise any text in three bullet points"""
    return f"Summarise the following text in three short bullet points:\n\n{text}"


@mcp.prompt()
def debug_error(error: str, language: str = "python") -> list[Message]:
    """Start a debugging conversation for an error message"""
    return [
        UserMessage(f"I am getting this {language} error:\n{error}"),
        AssistantMessage("I can help. What were you trying to do when it happened?"),
    ]


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.get_prompt("summarize", {"text": "MCP has three primitives."})
        print(result.messages[0].content.text)
        print("---")
        result = await client.get_prompt("debug_error", {"error": "KeyError: 'id'"})
        for message in result.messages:
            print(f"[{message.role}] {message.content.text}")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
Summarise the following text in three short bullet points:

MCP has three primitives.
---
[user] I am getting this python error:
KeyError: 'id'
[assistant] I can help. What were you trying to do when it happened?
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An engineering team runs an internal MCP server with a code_review prompt that already lists the team's checklist for security and naming and tests. Every developer gets the same review request from their editor instead of writing their own version each time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example with MCP Python SDK 2.x where the old FastMCP class is now MCPServer. It defines a prompt and then lists and requests it through an in-process client exactly as a host would.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Review Server")


@mcp.prompt(title="Code review")
def code_review(code: str, language: str) -> str:
    """Generate a structured code review request"""
    return f"Review this {language} code for bugs, style issues and possible improvements:\n\n{code}"


async def main() -> None:
    async with Client(mcp) as client:
        listing = await client.list_prompts()
        for prompt in listing.prompts:
            args = [a.name for a in prompt.arguments or []]
            print(f"{prompt.name}: {prompt.description} {args}")

        result = await client.get_prompt(
            "code_review", {"code": "def add(a, b): return a+b", "language": "python"}
        )
        for message in result.messages:
            print(f"[{message.role}] {message.content.text}")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
code_review: Generate a structured code review request ['code', 'language']
[user] Review this python code for bugs, style issues and possible improvements:

def add(a, b): return a+b
```

### 7.2 Code explanation

- @mcp.prompt() registers the function as a prompt. The function name becomes the prompt name and the docstring becomes its description.
- The code and language parameters become the prompt arguments that a user fills in. Parameters without a default are marked required.
- Returning a plain string makes the SDK wrap it in a single user message.
- list_prompts and get_prompt are what a host calls behind the scenes when it shows the prompt menu and when the user picks one.

### 7.3 Best coding practices

- Design prompt templates around request patterns that people really repeat.
- Keep prompt arguments few and clearly named so the template is easy to fill in correctly.
- Write a description a user can understand at a glance since hosts show it in their menus.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK whose MCPServer provides the @mcp.prompt() decorator (FastMCP in 1.x).
- The official TypeScript SDK which offers registerPrompt for Node servers.
- Lower level server APIs in both SDKs for custom handling of prompts/list and prompts/get.

### 8.2 Frameworks

Host applications decide how to show prompts. Claude Code for example lists MCP prompts as slash commands and Claude Desktop lets users attach them from its menu.

### 8.3 Tools

MCP Inspector lets you browse available prompts and test filling in their arguments during development.

### 8.4 When to use each

Use a prompt when you want to give the user a reusable well-designed request template distinct from a tool the model decides to call or a resource the application attaches automatically.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prompts standardize common high-value requests into reusable templates.
- Users get direct control over triggering a well-designed request pattern.

### 9.2 Drawbacks

- Prompts require the user to know they exist and choose to use them unlike tools which the model can invoke automatically.
- Overly rigid prompt templates can feel limiting compared to freeform requests.

### 9.3 Trade-offs

Prompts trade some flexibility for consistency standardizing a request pattern that would otherwise vary each time a user writes it manually.

### 9.4 Common mistakes

- Creating a prompt for a request pattern that is not actually common enough to be worth standardizing.
- Confusing a prompt with a tool when the actual need is for the model to decide on an action rather than the user selecting a template.

---

## 10. Best Practices

### 10.1 Industry standards

A good rule is to create a prompt only for a request that several people make often and that benefits from careful wording. One off requests do not need a template.

### 10.2 Optimization techniques

Keep prompt argument counts low since each additional argument adds friction for the user filling in the template.

### 10.3 Performance recommendations

Keep prompts/get fast because the user is waiting before the model even starts. If a prompt needs slow data such as a large file fetch it once and cache it.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic defined prompts as one of the three MCP server primitives. Claude Code shows MCP prompts as slash commands named after the server and prompt so a user can run a server's template by typing a slash.

### 11.2 GitHub

GitHub Copilot in Visual Studio Code supports MCP prompts. A user can invoke a server's prompt from the chat input with a slash command.

### 11.3 Official reference servers

The MCP project's own reference servers on GitHub include an everything server that exposes sample prompts with and without arguments. It is a useful way to see how a host renders prompts.

### 11.4 Internal engineering teams

Teams running internal MCP servers often publish prompts for incident summaries or code reviews so that everyone uses the same checklist. This is a common pattern rather than a feature of one company.

### 11.5 Documentation servers

Servers that wrap product documentation can offer prompts such as explain this API or write a migration plan. The prompt bundles the right instructions with the right docs.

### 11.6 Database servers

Database MCP servers can offer prompts such as analyse this table. The prompt fetches the table schema and returns it with a ready made analysis request.

### 11.7 Production architecture

A typical production server exposes a small curated set of prompts for the organization's most common high-value request patterns.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server that exposes two prompt templates and test each one through MCP Inspector and through a small Python client.

### 12.2 Step-by-step implementation

1. Define a prompt template with one argument that returns a single string.
2. Define a second prompt with two arguments that returns a user message and an assistant message.
3. Run the server with MCP Inspector and check that both prompts and their arguments appear in the list.
4. Request each prompt with test arguments and read the returned messages.
5. Call one prompt without a required argument and note the error the server returns.

### 12.3 Production-ready approach

A production-ready approach curates prompts around genuinely common high-value request patterns keeping the set small and well-maintained.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a template that breaks when an optional argument is missing. For example it prints the word None into the message. Give optional arguments sensible defaults.

### 13.2 Debugging techniques

When a prompt produces unexpected output call prompts/get directly from MCP Inspector or a test client. Compare the returned messages with what you expected before blaming the model.

### 13.3 Monitoring

Track how often each prompt gets used useful for identifying which templates are genuinely valuable versus rarely triggered.

### 13.4 Logging

Log every prompt invocation with its arguments making it easy to trace exactly what request was generated for a user.

### 13.5 Security

Argument values come from the user and go straight into the model's context. Check their length and type. Remember that a pasted document can contain hidden instructions so prompt security later in this module covers this in detail.

### 13.6 Cost optimization

A well tuned prompt gets a good answer on the first try. That saves the extra model calls a user would spend rewording a vague request.

---

## 14. Summary

### 14.1 Key takeaways

- A prompt is a user controlled message template exposed by a server.
- A prompt has a name and a description and arguments and returns a list of messages.
- Clients use prompts/list to discover prompts and prompts/get to fill one in.

### 14.2 Important points to remember

- Tools are model controlled while resources are application controlled and prompts are user controlled.
- Reserve prompts for common high value request patterns worth standardising.
- The next lesson covers prompt templates in more depth.

### 14.3 Quick revision

A prompt is a user controlled template defined by its name and description and arguments. A client lists prompts with prompts/list and fills one with prompts/get to get messages for the model. The next lesson covers prompt templates in more depth.

