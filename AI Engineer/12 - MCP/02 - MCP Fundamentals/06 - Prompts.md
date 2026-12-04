# MCP Prompts

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompts

The previous lesson covered resources. A resource is data that the host application decides to attach to the conversation. This lesson covers prompts. A prompt is the third core MCP primitive and the only one that the user triggers directly.

![A user selecting a prompt template to produce a structured request](../images/prompts/1785824524201-72355581.png)

*This diagram shows a prompt as a user controlled template.*

---

## 1. Introduction

### 1.1 What is it?

A prompt is a reusable message template that an MCP server publishes. It has a name and a short description and it can take arguments. When the user picks a prompt and fills in the arguments the server returns one or more ready made messages. The host then places those messages into the conversation with the AI model.

On the wire this needs only two methods. The client calls prompts/list to see which templates the server offers. It calls prompts/get with a prompt name and argument values to receive the filled in messages. The server never runs the model itself. It only builds the text that starts the conversation.

### 1.2 Why does it exist?

Good instructions for a model take effort to write. A team that has found a request pattern that works wants everyone to use it in the same way. Prompts let the server owner package that pattern once. Every user can then trigger it by name instead of typing it from memory and getting it slightly different each time.

### 1.3 Why should you learn it?

Tools and resources cover what the model can do and what data it can see. Prompts cover how a user starts a task. Knowing when to use each primitive is one of the main design decisions when you build an MCP server. A wrong choice gives a server that is confusing to use.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu with pre-designed combo meals lets a customer pick a well-thought-out option instead of ordering every ingredient separately. A prompt works similarly giving a user a pre-designed request template instead of writing every instruction to the AI model from scratch.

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
| Prompt name | The unique identifier the client sends in prompts/get |
| Title and description | Human readable text the host shows in its menu |
| Prompt arguments | Named values the user fills in. Each has a name and a required flag and an optional description |
| prompts/list | Request that returns every prompt the server offers |
| prompts/get | Request that returns the filled in messages for one prompt |
| Prompt message | One message in the result with a role of user or assistant and some content |

### 3.2 Fundamental principles

The key word is user controlled. The model never decides to run a prompt by itself. The host shows the available prompts in its interface. Common forms are a slash command or a menu item. The user chooses one and fills in the arguments. Only then does the host call prompts/get and send the returned messages to the model.

![A user selecting a prompt template the prompt filling in parameters and a structured message being sent to the model](../images/prompts/1785800777219-107167614.png)

*The user starts the flow. The server only fills in the template.*

### 3.3 Important components

- Name: a stable identifier such as code_review that the client uses in prompts/get.
- Description: one clear sentence that tells the user what the prompt produces.
- Arguments: the inputs the template needs. Each one says whether it is required.
- Messages: the result. It is a list of user and assistant messages and not a single string.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server declares the prompts capability when the connection starts. This tells the client that it can ask for prompts.
> - The client sends a prompts/list request. The host shows the returned names and descriptions to the user.
> - The user selects a prompt and types values for its arguments.
> - The client sends prompts/get with the prompt name and the argument values.
> - The server fills in the template and returns a list of messages. The host adds them to the conversation and the model answers.

### 4.2 Internal processing

A prompt definition has a name and a description and a list of arguments. It can also carry an optional title for display. This is the same shape that tools and resources use. A name for the machine and text for the human. On the wire every argument value is sent as a string. The Python SDK converts it to the type in your function signature. So a parameter typed as int receives the number 5 when the client sends the string 5.

![A prompt composed of a name a description and arguments](../images/prompts/1785800778628-465356356.png)

*Every prompt has a name and a description and its arguments.*

### 4.3 Data flow

Here is the real traffic for a summarize prompt. The client first lists the prompts. It then asks for one prompt with an argument value. This output was captured from a running Python server over stdio.

```json
// prompts/list response
{"jsonrpc": "2.0", "id": 2, "result": {"prompts": [
  {"name": "summarize",
   "description": "Summarise a piece of text in three bullet points.",
   "arguments": [{"name": "text", "required": true}]}
]}}

// prompts/get request
{"jsonrpc": "2.0", "id": 3, "method": "prompts/get",
 "params": {"name": "summarize",
            "arguments": {"text": "The monsoon reached Kerala this week."}}}

// prompts/get response
{"jsonrpc": "2.0", "id": 3, "result": {
  "description": "Summarise a piece of text in three bullet points.",
  "messages": [{"role": "user", "content": {"type": "text",
    "text": "Summarise the following text in three short bullet points:\n\nThe monsoon reached Kerala this week."}}]
}}
```

Notice that the result is a list of messages. Each message has a role and a content object. Content can be text. It can also be an image or audio or an embedded resource. The roles are only user and assistant. There is no system role in a prompt result. If you need setup instructions you put them in the first user message.

![summarize_document code_review and translate_text as prompt examples](../images/prompts/1785800780084-662656042.png)

*Common prompts are summarise and review and translate.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The three primitives differ in who is in control. The model decides when to call a tool. The application decides which resources to attach. The user decides when to run a prompt.

![A tool as model controlled a resource as application controlled and a prompt as user controlled](../images/prompts/1785800781481-254627541.png)

*Model controlled tools and application controlled resources and user controlled prompts.*

### 5.2 Component interaction

- The next lesson covers context examining how information actually flows through an MCP session tying together tools resources and prompts.
- Module 8 MCP Prompts covers prompt templates dynamic prompts and prompt composition in much greater depth.
- This connects directly to prompt engineering a broader AI concept that prompts as an MCP primitive help operationalize into reusable templates.

### 5.3 Scalability considerations

A server can offer many prompts. The prompts/list result supports a cursor so a client can page through a long list. If the server sets listChanged in its prompts capability it can send a notifications/prompts/list_changed message. The client then fetches the list again and the menu stays current without a reconnect.

### 5.4 Where it fits in production

In production prompts usually encode team workflows. Examples are a standard pull request review or an incident summary in a fixed format or a release note in the house style. The server owner improves the wording once and every user gets the better version the next time they run it.

---

## 6. Examples

### 6.1 Beginner example

A prompt with one argument. The server exposes summarize and an in memory client lists it and then fetches it. Client(mcp) connects straight to the server object so you can test without starting a process.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("notes")


@mcp.prompt()
def summarize(text: str) -> str:
    """Summarise a piece of text in three bullet points."""
    return f"Summarise the following text in three short bullet points:\n\n{text}"


async def main():
    async with Client(mcp) as client:
        listed = await client.list_prompts()
        for prompt in listed.prompts:
            print(prompt.name, "|", prompt.description, "|", [a.name for a in prompt.arguments])
        result = await client.get_prompt("summarize", {"text": "The monsoon reached Kerala this week."})
        message = result.messages[0]
        print(message.role, "->", message.content.text)


asyncio.run(main())
```

```text
summarize | Summarise a piece of text in three bullet points. | ['text']
user -> Summarise the following text in three short bullet points:

The monsoon reached Kerala this week.
```

### 6.2 Intermediate example

A prompt with several arguments. Two of them have default values so they are optional. Field descriptions travel to the client so the host can show helpful hints next to each input box.

```python
import asyncio
from typing import Annotated

from pydantic import Field

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("review")


@mcp.prompt(title="Code Review")
def code_review(
    code: Annotated[str, Field(description="The code to review")],
    language: Annotated[str, Field(description="Programming language")] = "python",
    focus: Annotated[str, Field(description="bugs, style or performance")] = "bugs",
) -> str:
    """Ask the model for a focused review of a code snippet."""
    return (
        f"You are reviewing {language} code. Focus on {focus}.\n"
        f"List each problem with the line it is on and a suggested fix.\n\n{code}"
    )


async def main():
    async with Client(mcp) as client:
        listed = await client.list_prompts()
        for arg in listed.prompts[0].arguments:
            print(f"{arg.name:<9} required={arg.required!s:<5} {arg.description}")
        result = await client.get_prompt("code_review", {"code": "def avg(xs): return sum(xs) / len(xs)", "focus": "bugs"})
        print(result.messages[0].content.text)


asyncio.run(main())
```

```text
code      required=True  The code to review
language  required=False Programming language
focus     required=False bugs, style or performance
You are reviewing python code. Focus on bugs.
List each problem with the line it is on and a suggested fix.

def avg(xs): return sum(xs) / len(xs)
```

The required flag comes from the function signature. A parameter without a default is required. A parameter with a default is optional. If a client leaves out a required argument the server rejects the prompts/get request with an error.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team keeps a reply_to_customer prompt on an internal MCP server. Agents run it from their chat tool and paste in the complaint. Every draft follows the same tone rules and never promises a refund date. When the legal team changes a rule the server owner edits one function and every agent gets the new wording.

---

## 7. Code Implementation

### 7.1 Complete implementation

A prompt can return several messages. This example sets the house style in a first user message. It adds an assistant message that acknowledges it and then adds the actual complaint. This is how you give a model a short worked setup before the real request.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.prompts.base import AssistantMessage, Message, UserMessage

mcp = MCPServer("support-desk")

TONES = {"formal": "polite and formal", "friendly": "warm and simple"}


@mcp.prompt(title="Reply to Customer")
def reply_to_customer(complaint: str, tone: str = "friendly") -> list[Message]:
    """Draft a reply to a customer complaint in the house style."""
    style = TONES.get(tone, TONES["friendly"])
    return [
        UserMessage(f"Our house style is {style}. Never promise a refund date."),
        AssistantMessage("Understood. Share the complaint and I will draft the reply."),
        UserMessage(f"Complaint: {complaint}"),
    ]


async def main():
    async with Client(mcp) as client:
        result = await client.get_prompt(
            "reply_to_customer",
            {"complaint": "My order from Indore arrived two days late.", "tone": "formal"},
        )
        print("description:", result.description)
        for message in result.messages:
            print(f"{message.role:>9}: {message.content.text}")


asyncio.run(main())
```

```text
description: Draft a reply to a customer complaint in the house style.
     user: Our house style is polite and formal. Never promise a refund date.
assistant: Understood. Share the complaint and I will draft the reply.
     user: Complaint: My order from Indore arrived two days late.
```

### 7.2 Code explanation

- MCPServer is the high level server class in the MCP Python SDK 2.x. In version 1.x the same class was called FastMCP and lived in mcp.server.fastmcp.
- The @mcp.prompt() decorator registers the function. The function name becomes the prompt name and the docstring becomes the description.
- complaint has no default so it is a required argument. tone has a default so it is optional.
- Returning a str gives one user message. Returning a list of UserMessage and AssistantMessage objects gives a full message sequence.
- Client(mcp) talks to the server in memory. A real host would connect over stdio or HTTP but the prompts/list and prompts/get calls stay the same.

### 7.3 Best coding practices

- Build prompts around request patterns that people really repeat. A prompt that nobody runs is clutter in the menu.
- Keep the argument list short and name each argument clearly. Give defaults to anything optional.
- Write the description for a human who is scanning a menu. One sentence about the output is enough.
- Validate and limit argument values inside the function. They are free text typed by a user.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK. In version 2.x the high level class is MCPServer with the @mcp.prompt() decorator. Version 1.x code imported FastMCP from mcp.server.fastmcp and that import no longer works on 2.x.
- The standalone fastmcp package. It grew out of the original FastMCP project and offers a similar decorator based API with extra features.
- The official TypeScript SDK and other language SDKs. They expose a registerPrompt style method that does the same job.

### 8.2 Frameworks

Hosts decide how prompts appear. Claude Code shows MCP prompts as slash commands named after the server and the prompt. VS Code Copilot Chat also lists MCP prompts as slash commands. Claude Desktop lets the user attach a prompt from its connectors menu. The protocol does not mandate any particular user interface. It only says that prompts are meant to be chosen by the user.

### 8.3 Tools

MCP Inspector lets you browse available prompts and test filling in their arguments during development.

### 8.4 When to use each

Use a prompt when the user should choose to start a known task. Use a tool when the model should decide on its own to take an action or fetch live data. Use a resource when the application should attach some data as context. A code review checklist is a prompt. Running the test suite is a tool. The contents of README.md is a resource.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prompts standardize common high-value requests into reusable templates.
- Users get direct control over triggering a well-designed request pattern.

### 9.2 Drawbacks

- Prompts help only if the user knows they exist. A tool can be used by the model without the user ever seeing it.
- A rigid template can feel limiting for unusual requests. Users then fall back to typing their own text.
- Not every host shows prompts in its interface. Some clients support only tools.

### 9.3 Trade-offs

Prompts trade some flexibility for consistency standardizing a request pattern that would otherwise vary each time a user writes it manually.

### 9.4 Common mistakes

- Creating a prompt for a request that is rarely repeated.
- Using a prompt when the model should act on its own. That need calls for a tool.
- Expecting a system role in the result. Prompt messages can only be user or assistant.
- Placing secrets or internal notes in the template text. The full text goes to the host and the model.

---

## 10. Best Practices

### 10.1 Industry standards

Keep a small curated set of prompts per server and give each one a clear name in snake_case. Version the wording like code. Review changes to a prompt the same way you review a change to a function.

### 10.2 Optimization techniques

Use defaults for optional arguments and keep required arguments to one or two. Every extra input box is friction for the user.

### 10.3 Performance recommendations

Building the messages should be cheap and fast because the user is waiting. If a prompt needs data from a database fetch only what it needs. Clients can cache the prompts/list result and refresh it when they receive a list_changed notification.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code exposes every prompt from a connected MCP server as a slash command. A team can ship a review prompt in its server and everyone runs it the same way from the terminal.

### 11.2 OpenAI

The OpenAI Agents SDK can connect to MCP servers. Its MCP server classes include list_prompts and get_prompt methods. Agent code can fetch a server prompt and use the result as instructions.

### 11.3 Microsoft

VS Code supports MCP servers in Copilot Chat agent mode. Prompts from a connected server can be run as slash commands in the chat input.

### 11.4 Google

Gemini CLI can connect to MCP servers configured in its settings file. It also surfaces MCP prompts as slash commands.

### 11.5 Reference servers

The official modelcontextprotocol servers repository includes an Everything server built to exercise every protocol feature. It has simple and complex prompts with arguments. It is a good server to point an Inspector or a new client at while learning.

### 11.6 Internal team servers

The most common real use is inside companies. A platform team publishes prompts for its own workflows. Typical ones are an incident summary or a design review checklist or a migration plan template.

### 11.7 Production architecture

A typical production setup keeps prompts next to the tools of the same domain. The code review prompt lives in the same server as the repository tools. The server is versioned and deployed like any service and prompt changes go through code review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server with two prompts. One takes a single argument and one takes several arguments with defaults. Test both with an in memory client and then with MCP Inspector.

### 12.2 Step-by-step implementation

1. Create a summarize prompt with one required text argument.
2. Create a code_review prompt with code as required and language and focus as optional.
3. Write a small script with Client(mcp) that lists both prompts and prints the arguments with their required flags.
4. Run the server and open it in MCP Inspector with npx @modelcontextprotocol/inspector. Open the Prompts tab and fill in the arguments.
5. Check that leaving out a required argument gives an error and that defaults are applied.

### 12.3 Production-ready approach

For production add tests that call prompts/get with sample arguments and compare the output with an expected snapshot. Then a wording change shows up clearly in review. Keep the set of prompts small and remove the ones that analytics show nobody uses.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing required argument. The server rejects the request and the user sees an unhelpful error. Another one is a template that breaks on unusual input such as very long text or text with braces. Give optional arguments sensible defaults and test the template with odd values.

### 13.2 Debugging techniques

Open the server in MCP Inspector and call the prompt with the same arguments the user sent. Compare the returned messages with what you expected. If the prompt does not appear at all check that the decorator ran and that the client called prompts/list after connecting.

### 13.3 Monitoring

Track how often each prompt is run and with which arguments. Usage numbers show which templates are worth improving and which can be removed.

### 13.4 Logging

Log the prompt name and the argument names for every prompts/get call. Avoid logging full argument values if they can contain customer data.

### 13.5 Security

Argument values are user text that flows straight into a message for the model. Treat them like any untrusted input. Limit their length and keep them clearly separated from your instructions inside the template. This reduces the chance that pasted text overrides the instructions. A prompt from a third party server can also contain hidden instructions. So hosts should show the user the final messages before they are sent.

### 13.6 Cost optimization

A well written prompt gets a good answer on the first try. That saves the tokens a user would otherwise spend on follow up messages to correct the model.

---

## 14. Summary

### 14.1 Key takeaways

- A prompt is a user controlled message template exposed by a server.
- Clients use prompts/list to discover prompts and prompts/get to fill one in.
- The result is a list of user and assistant messages that the host adds to the conversation.

### 14.2 Important points to remember

- Tools are model controlled. Resources are application controlled. Prompts are user controlled.
- Argument values travel as strings. Required arguments are the ones without defaults.
- In the Python SDK 2.x prompts are registered with @mcp.prompt() on an MCPServer.
- The next lesson covers context and how information flows through an MCP session.

### 14.3 Quick revision

A prompt is a named template with a description and arguments. The user picks it and the server returns ready made messages for the model. Prompts complete the three core primitives next to tools and resources. The next lesson covers context and how information flows through an MCP session.

