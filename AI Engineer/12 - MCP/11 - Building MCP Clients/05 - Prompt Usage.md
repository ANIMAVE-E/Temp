# Prompt Usage

*AI Engineer › MCP › Building MCP Clients* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompt-usage

The previous lesson covered resource consumption. This lesson covers prompt usage specifically examining exactly how a client implementation discovers presents and triggers prompts on behalf of a real user.

![A client discovering prompts presenting to user having the user fill arguments and triggering and sending](../images/prompt-usage/1785829862406-536055141.png)

*This is exactly the prompt usage workflow this lesson covers: turning discovered prompt templates into an actual triggered request from a real user.*

---

## 1. Introduction

### 1.1 What is it?

Prompt usage is the client-side process of discovering available prompts presenting them to the user collecting argument values and triggering the selected prompt.

### 1.2 Why does it exist?

MCP describes prompts as user controlled. Tools are picked by the model and resources are picked by the application but a prompt runs only when a person chooses it. That is why prompt usage needs a real user interface and not just backend logic.

### 1.3 Why should you learn it?

Prompt usage is genuinely different from tool or resource usage since it requires building a real user-facing interaction not just internal application logic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant's ordering app presents a menu lets a customer select a combo meal fills in any customization options and submits the order. Prompt usage follows this same pattern for a user selecting and triggering a prompt.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A host application needs a genuine user interface not just backend logic to let users discover and correctly fill in a prompt's arguments before triggering it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The human-facing naming and argument design principles covered in Module 8 only deliver value if the client implementation actually presents them clearly to a real user.

---

## 3. Core Concepts

### 3.1 Key terminology

| Step | What Happens |
|---|---|
| Discovery | prompts/list returns each prompt with its name and optional title and description and arguments |
| Presentation | Surfacing discovered prompts to the user often as slash commands or a menu |
| Argument collection | Each argument has a name and description and a required flag. Values are always sent as strings |
| Completion | completion/complete lets the client ask the server for suggested values while the user types |
| Triggering | prompts/get with the collected arguments returns a list of messages each with a role and content |

### 3.2 Fundamental principles

A host UI typically presents discovered prompts as a slash command or menu letting the user select one directly.

![A host UI presenting a slash command or menu with the user selecting a prompt](../images/prompt-usage/1785829864918-184531563.png)

*This UI pattern is exactly the practical implementation of the prompt discovery lesson covered back in Module 8 now built into a real user interface.*

### 3.3 Important components

- Presentation covered in this lesson as surfacing discovered prompts to the user.
- Argument collection covered here as gathering the values a user needs to provide.
- Triggering covered here as the final step calling the prompt with those values.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client discovers every prompt a connected server currently exposes.
> - The host presents these to the user typically as selectable options.
> - Once selected the host collects values for the prompt's required and optional arguments.
> - The client calls get_prompt with these arguments and the resulting message gets sent to the AI model.

### 4.2 Internal processing

Once a prompt is selected the host shows a field for each argument and marks the required ones. The protocol only tells the client whether an argument is required. It does not send default values. If the user leaves an optional argument empty the client simply leaves it out and the server applies its own default. In the Python SDK that default is the default value of the prompt function parameter.

![A selected prompt with a required argument field and an optional argument field with a default](../images/prompt-usage/1785829867733-536715530.png)

*This form is exactly the practical implementation of the prompt parameter design principles covered back in Module 8 minimizing friction for the user.*

### 4.3 Data flow

On the client side calling get_prompt sends a prompts/get request with the prompt name and the argument values. The server returns a list of messages. Each message has a role of user or assistant and a content block that is usually text but can also be an image or audio or an embedded resource. If the server's prompt list changes it can send notifications/prompts/list_changed so the client refreshes its menu.

![A client calling get_prompt with arguments and the server returning a generated message](../images/prompt-usage/1785829869451-518884079.png)

*This client-side call is exactly the practical implementation of the prompt triggering operation first covered back in Module 8.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user triggering a prompt through the client ultimately produces a message sent to the AI model tying prompt usage into the broader conversation flow.

![A user connecting through a client to a server with a message sent to the AI model](../images/prompt-usage/1785829871052-173104540.png)

*This end-to-end view is exactly how prompt usage fits within the broader host client server architecture covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers multi-server support examining how a client manages connections to several servers at once.
- This connects directly to every lesson in Module 8 MCP Prompts that this lesson turns into practical client implementation.
- It also connects to prompt discovery covered in Module 8 the foundation this lesson's presentation step builds on.

### 5.3 Scalability considerations

A well-organized presentation of a growing prompt library helps users find the right prompt quickly even as the number of discovered prompts increases.

### 5.4 Where it fits in production

Every production host application that surfaces prompts to users relies on this exact discovery presentation and triggering workflow.

---

## 6. Examples

### 6.1 Beginner example

A command line menu built from prompts/list. Save the server below as server.py. It has two prompts and a completion handler that the later examples use.

```python
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.prompts.base import AssistantMessage, UserMessage
from mcp.types import Completion, PromptReference

mcp = MCPServer("writing-desk")

LANGUAGES = ["English", "Hindi", "Marathi", "Tamil", "Telugu"]


@mcp.prompt(title="Summarize text", description="Summarize a piece of text in a few bullet points")
def summarize(text: str, bullets: str = "3") -> str:
    return f"Summarize the following text in {bullets} bullet points:\n\n{text}"


@mcp.prompt(title="Translate text", description="Translate text into another language")
def translate(text: str, language: str) -> list:
    return [
        UserMessage(f"Translate this into {language}:\n{text}"),
        AssistantMessage(f"Sure. Here is the {language} translation:"),
    ]


@mcp.completion()
async def complete(ref, argument, context):
    if isinstance(ref, PromptReference) and ref.name == "translate" and argument.name == "language":
        matches = [lang for lang in LANGUAGES if lang.lower().startswith(argument.value.lower())]
        return Completion(values=matches)
    return None


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            listing = await session.list_prompts()
            for number, prompt in enumerate(listing.prompts, start=1):
                args = ", ".join(
                    f"{a.name}{'' if a.required else '?'}" for a in prompt.arguments or []
                )
                print(f"{number}. /{prompt.name}  {prompt.title}  ({args})")
                print(f"   {prompt.description}")


asyncio.run(main())
```

Output:

```text
1. /summarize  Summarize text  (text, bullets?)
   Summarize a piece of text in a few bullet points
2. /translate  Translate text  (text, language)
   Translate text into another language
```

The question mark marks an optional argument. bullets is optional because the server function gives it a default of 3.

### 6.2 Intermediate example

A client that checks which required arguments are still missing and asks the server for suggestions while the user types. The user typed ta in the language field and the server's completion handler suggests Tamil.

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from mcp.types import PromptReference


def missing_arguments(prompt, values: dict[str, str]) -> list[str]:
    return [a.name for a in prompt.arguments or [] if a.required and not values.get(a.name)]


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            prompts = {p.name: p for p in (await session.list_prompts()).prompts}
            translate = prompts["translate"]

            typed = {"text": "Meeting moved to 4 pm"}
            print("missing:", missing_arguments(translate, typed))

            suggestions = await session.complete(
                PromptReference(type="ref/prompt", name="translate"),
                {"name": "language", "value": "ta"},
            )
            print("suggestions for 'ta':", suggestions.completion.values)

            typed["language"] = suggestions.completion.values[0]
            print("missing:", missing_arguments(translate, typed))
            print("ready to send:", typed)


asyncio.run(main())
```

Output:

```text
missing: ['language']
suggestions for 'ta': ['Tamil']
missing: []
ready to send: {'text': 'Meeting moved to 4 pm', 'language': 'Tamil'}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production chat application presents discovered prompts as selectable slash commands letting a user type /summarize and fill in a simple form before the client triggers the prompt and sends the resulting message to the AI model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete slash command handler. It resolves the command to a prompt and validates the required arguments on the client side. It converts every value to a string and calls get_prompt. Finally it turns the returned messages into the role and content dictionaries that chat model APIs expect.

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from mcp.types import TextContent


class PromptError(ValueError):
    pass


async def run_slash_command(session: ClientSession, command_line: str, values: dict[str, str]) -> list[dict]:
    name = command_line.removeprefix("/").strip()
    prompts = {p.name: p for p in (await session.list_prompts()).prompts}
    if name not in prompts:
        raise PromptError(f"unknown command /{name}. Try one of {sorted(prompts)}")

    prompt = prompts[name]
    missing = [a.name for a in prompt.arguments or [] if a.required and not values.get(a.name)]
    if missing:
        raise PromptError(f"/{name} needs {', '.join(missing)}")

    known = {a.name for a in prompt.arguments or []}
    arguments = {k: str(v) for k, v in values.items() if k in known}
    result = await session.get_prompt(name, arguments=arguments)

    messages = []
    for message in result.messages:
        if isinstance(message.content, TextContent):
            messages.append({"role": message.role, "content": message.content.text})
        else:
            messages.append({"role": message.role, "content": f"[{message.content.type} content]"})
    return messages


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            requests = [
                ("/translate", {"text": "Train is late by 20 minutes"}),
                ("/translate", {"text": "Train is late by 20 minutes", "language": "Hindi"}),
                ("/summarize", {"text": "Our team shipped the new checkout page and fixed three bugs this sprint.", "bullets": 2}),
            ]
            for command, values in requests:
                try:
                    for m in await run_slash_command(session, command, values):
                        print(f"{m['role']}: {m['content']!r}")
                except PromptError as error:
                    print("error:", error)
                print("---")


asyncio.run(main())
```

Output with the server from section 6.1:

```text
error: /translate needs language
---
user: 'Translate this into Hindi:\nTrain is late by 20 minutes'
assistant: 'Sure. Here is the Hindi translation:'
---
user: 'Summarize the following text in 2 bullet points:\n\nOur team shipped the new checkout page and fixed three bugs this sprint.'
---
```

### 7.2 Code explanation

- list_prompts gives the client every prompt and its arguments so it can map /translate to the right prompt or show a helpful error.
- Required arguments are checked before any request is sent so the user gets a clear message instead of a server error.
- Values are converted with str because MCP prompt arguments are strings. The bullets value 2 arrives at the server as the string 2.
- get_prompt returns messages and not a single string. The translate prompt returns two messages so the model sees a short conversation that is already started.
- Content that is not text is labelled instead of being dropped silently. A real host would pass images or embedded resources on in the format its model API supports.

### 7.3 Best coding practices

- Show the title and description of each prompt so users know what it does.
- Validate required arguments on the client before calling get_prompt.
- Send every argument value as a string and leave out optional arguments the user did not fill.
- Handle every content type in the returned messages and not only text.
- Refresh the prompt menu when the server sends a list changed notification.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs with list_prompts and get_prompt and complete on the session.
- UI component libraries for building argument forms and autocomplete fields in a host application.

### 8.2 Frameworks

Hosts present prompts in their own way. Claude Code turns MCP prompts into slash commands named after the server and the prompt. VS Code also offers MCP prompts as slash commands in its chat view. Both then ask for the arguments the prompt needs.

### 8.3 Tools

MCP Inspector lets you manually trigger a prompt with test arguments useful for verifying its behavior during development.

### 8.4 When to use each

Build a custom presentation and triggering UI when your host application has specific interface needs and rely on a framework's built-in patterns otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear presentation and triggering flow makes a prompt library genuinely usable for real users.
- Argument collection with sensible defaults reduces friction for common use cases.

### 9.2 Drawbacks

- Building a genuinely good presentation UI requires real interface design effort.
- A confusing presentation can undermine even a well-designed prompt library.

### 9.3 Trade-offs

Investing in clear prompt presentation trades some upfront UI development effort for significantly better real-world prompt adoption.

### 9.4 Common mistakes

- Presenting discovered prompts without their descriptions leaving users unsure what each one does.
- Not validating argument values before triggering causing confusing failures the user cannot easily diagnose.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice presents prompts clearly with their descriptions validates arguments before triggering and provides sensible defaults wherever possible.

### 10.2 Optimization techniques

Organize a growing prompt list logically in the presentation UI grouping related prompts together.

### 10.3 Performance recommendations

Cache discovered prompt metadata for the session avoiding unnecessary repeated discovery calls before every presentation.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code exposes every prompt from a connected MCP server as a slash command of the form /mcp__server__prompt. Typing the command and its arguments sends prompts/get and drops the returned messages into the conversation.

### 11.2 Microsoft

VS Code lists prompts from connected MCP servers as slash commands in chat and asks for argument values in a small input box before running them.

### 11.3 MCP specification

The specification calls prompts user controlled and recommends exposing them through explicit user actions such as slash commands. It also defines the completion request that hosts use for argument suggestions.

### 11.4 Production architecture

A typical production host builds its command menu from prompts/list and validates arguments on the client. It offers completions while the user types and refreshes the menu when the server announces a change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple command-line client that discovers presents and triggers a prompt based on user input.

### 12.2 Step-by-step implementation

1. Discover and print every available prompt with its description.
2. Prompt the user to select one and provide its required argument.
3. Trigger the selected prompt with the collected argument.
4. Print the resulting generated message.

### 12.3 Production-ready approach

A production-ready approach presents prompts clearly validates arguments before triggering and provides sensible defaults to minimize user friction.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is triggering a prompt with a missing required argument causing a confusing server-side failure instead of clear upfront client-side validation.

### 13.2 Debugging techniques

When a prompt trigger fails unexpectedly check whether all required arguments were actually collected and validated before the call.

### 13.3 Monitoring

Track which prompts get triggered most often useful for understanding real user adoption and prioritizing refinement.

### 13.4 Logging

Log every prompt trigger with its arguments making it easy to trace exactly what request was generated for a user.

### 13.5 Security

Validate user-provided argument values before triggering applying the prompt security practices covered in Module 8.

### 13.6 Cost optimization

Clear presentation and validation reduces failed or repeated prompt triggers avoiding wasted user time and processing.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt usage discovers presents and triggers prompts based on real user interaction.
- A clear presentation UI using name and description helps users select the right prompt.
- Argument collection with sensible defaults minimizes friction for common use cases.

### 14.2 Important points to remember

- Validate argument values before triggering to avoid confusing server-side failures.
- Organize a growing prompt library clearly in the presentation UI.
- The next lesson covers multi-server support managing several server connections from one client.

### 14.3 Quick revision

Prompt usage discovers clearly presents and triggers prompts based on real user interaction validating collected arguments before calling get_prompt. The next lesson covers multi-server support managing several server connections from one client.

