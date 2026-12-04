# Prompt Registration

*AI Engineer › MCP › Building MCP Servers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompt-registration

The previous lesson covered tool registration. This lesson covers prompt registration. You will see exactly how a developer adds prompts to a real server and turns the ideas from Module 8 MCP Prompts into working code.

![A function decorated with a prompt decorator becoming a registered prompt](../images/prompt-registration/1785829207321-462345807.png)

*This is exactly what prompt registration does: turning a plain function into a discoverable user-triggerable prompt template through a simple decorator.*

---

## 1. Introduction

### 1.1 What is it?

Prompt registration is how you add a prompt to a real MCP server. In the official Python SDK you write a normal function and put the @mcp.prompt() decorator on it. The SDK reads the function name as the prompt name. It reads the docstring as the description and the parameters as the prompt arguments. Clients can then list the prompt with prompts/list and fetch the finished messages with prompts/get.

### 1.2 Why does it exist?

A client can only offer prompts that the server advertises. Registration is the step that puts your function into the server's prompt registry. Once it is there the prompt shows up in prompts/list and a prompts/get request with that name runs your function with the arguments the user typed.

### 1.3 Why should you learn it?

Prompts are the one MCP primitive that a person picks directly from a menu. If you can register prompts well you can package your team's best request patterns into commands that anyone can trigger in one click. This lesson turns the template and parameter design ideas from Module 8 into a skill you can use today.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a new combo meal option to a restaurant's ordering system requires registering it before customers can actually select it. Prompt registration works similarly making a template selectable by users.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team with a well-designed request pattern needs a straightforward way to turn it into a genuine selectable MCP prompt without needing to hand-write low-level protocol handling.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a simple registration mechanism every prompt would require significant boilerplate code discouraging teams from standardizing genuinely valuable request patterns.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| @mcp.prompt() | The decorator on MCPServer that registers a function as a prompt |
| Prompt registry | The server side collection of every registered prompt that prompts/list reads from |
| Prompt argument | One function parameter exposed to the user. A parameter without a default is required and one with a default is optional |
| title | An optional human friendly label shown in the client menu while the name stays a stable identifier |
| Return type | Either a single string or a list of user and assistant messages |
| prompts/get | The request that runs the prompt function with the user's arguments and returns the messages |

### 3.2 Fundamental principles

A registered prompt can return a single string. The SDK wraps that string as one user message. It can also return a list of messages. MCP prompt messages have only two roles: user and assistant. There is no system role in a prompts/get result. So any standing instructions go into the first user message and an assistant message can be used to show the model an example reply.

![A single string and a list of role based messages as prompt return types](../images/prompt-registration/1785829209151-847940700.png)

*The two return styles: one string or a list of user and assistant messages.*

### 3.3 Important components

- The @mcp.prompt() decorator which is the core registration mechanism.
- Return types which can be a single string or a list of user and assistant messages.
- Arguments with sensible defaults which matter a lot because a human fills them in by hand.
- The docstring and the optional title which are what the user reads in the client menu.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer writes a function that builds the prompt text from its arguments.
> - They decorate it with @mcp.prompt() and give every optional parameter a default.
> - The SDK stores it in the server's prompt registry when the module loads.
> - A client sends prompts/list and shows the prompt to the user with its title and arguments.
> - The user picks it and fills in the arguments. The client sends prompts/get and the SDK runs the function.
> - The returned messages go into the conversation and the model answers them.

### 4.2 Internal processing

Each parameter of the function becomes a prompt argument. A parameter without a default is marked required: true in prompts/list. A parameter with a default is marked required: false. If a client calls prompts/get without a required argument the SDK rejects the request with an error instead of running your function. In the protocol prompt argument values travel as strings so plain str parameters are the safest choice.

![A prompt function with required arguments and optional arguments with defaults](../images/prompt-registration/1785829210653-801010654.png)

*Required arguments have no default. Optional arguments have one so the user can skip them.*

### 4.3 Data flow

Names matter more for prompts than for tools. A tool name is read by the model. A prompt name is read by a person scrolling a slash command menu. A name like gen_req_1 tells them nothing. A name like summarize_document tells them exactly what they will get. You can also pass title="Summarize a document" so the menu shows a friendly label while the name stays stable for scripts.

![gen_req_1 as a developer facing name compared with summarize_document as a user facing name](../images/prompt-registration/1785829212274-281478806.png)

*A person picks prompts from a menu so the name must make sense to a human.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server's prompt registry holds every registered prompt. It is filled when your module runs its decorators which happens before the server starts answering requests. The prompts capability is declared for you as soon as the server can serve prompts.

![A server prompt registry holding prompt 1 and prompt 2](../images/prompt-registration/1785829213832-877097654.png)

*This end-to-end view is exactly how prompt registration fits within the broader server architecture covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers graceful shutdown cleaning up properly closing out this module.
- This connects directly to every lesson in Module 8 MCP Prompts that this lesson turns into hands-on implementation.
- It also connects to prompt discovery covered in Module 8 that depends entirely on correct registration.

### 5.3 Scalability considerations

Well-organized prompt registration with clear naming and minimal required arguments scales better as a prompt library grows.

### 5.4 Where it fits in production

Every production server's prompts get added through this exact registration mechanism following the human-facing naming and parameter guidance from Module 8.

---

## 6. Examples

### 6.1 Beginner example

A simple prompt registered with one required string argument. This is a full stdio server. Run it under MCP Inspector with npx @modelcontextprotocol/inspector python server.py and open the Prompts tab to see summarize_document with one required argument called text.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("notes-server")


@mcp.prompt()
def summarize_document(text: str) -> str:
    """Summarize a document in five short bullet points."""
    return f"Summarize the following document in five short bullet points:\n\n{text}"


if __name__ == "__main__":
    mcp.run()
```

### 6.2 Intermediate example

A multi-message prompt that returns a list of messages. The first user message carries the instructions. The assistant message shows the model how it should reply. The last user message carries the actual complaint. The script uses the SDK's in-process Client so you can run it without starting a separate server.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import AssistantMessage, MCPServer, Message, UserMessage

mcp = MCPServer("support-server")


@mcp.prompt(title="Reply to a customer complaint")
def complaint_reply(complaint: str, tone: str = "polite") -> list[Message]:
    """Draft a reply to a customer complaint in the chosen tone."""
    return [
        UserMessage(f"You are a support agent for an Indian food delivery app. Keep replies {tone} and under 80 words."),
        AssistantMessage("Understood. Please share the complaint."),
        UserMessage(f"Complaint: {complaint}"),
    ]


async def main():
    async with Client(mcp) as client:
        result = await client.get_prompt(
            "complaint_reply", {"complaint": "My biryani arrived cold after 70 minutes", "tone": "warm"}
        )
        for m in result.messages:
            print(f"{m.role}: {m.content.text}")


asyncio.run(main())
```

Output:

```text
user: You are a support agent for an Indian food delivery app. Keep replies warm and under 80 words.
assistant: Understood. Please share the complaint.
user: Complaint: My biryani arrived cold after 70 minutes
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production team registers a code_review prompt with the title Review code. It has one required argument for the code and an optional focus argument that defaults to correctness. Most people paste their code and press enter. Senior reviewers type security or performance in the focus box when they need it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that registers a well designed prompt and then lists and fetches it through an in-process client. This is the same flow a host such as Claude Desktop runs over stdio or HTTP.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("review-server")


@mcp.prompt(title="Review code")
def code_review(code: str, focus: str = "correctness") -> str:
    """Ask the model for a structured review of a code snippet."""
    return (
        f"Review this code. Focus on {focus}.\n"
        "List problems first and then suggest fixes.\n\n"
        f"{code}"
    )


async def main():
    async with Client(mcp) as client:
        listed = await client.list_prompts()
        for p in listed.prompts:
            args = [(a.name, a.required) for a in p.arguments]
            print(p.name, "|", p.title, "|", args)

        result = await client.get_prompt("code_review", {"code": "def add(a, b): return a + b"})
        message = result.messages[0]
        print(message.role)
        print(message.content.text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
code_review | Review code | [('code', True), ('focus', False)]
user
Review this code. Focus on correctness.
List problems first and then suggest fixes.

def add(a, b): return a + b
```

### 7.2 Code explanation

- MCPServer is the high level server class in version 2 of the Python SDK. In version 1 the same class was called FastMCP and lived in mcp.server.fastmcp.
- code is the one required argument so the user is asked only for what is truly needed.
- focus has the default correctness so most users can skip it. prompts/list reports it as required False.
- title="Review code" is the label people see in the menu while code_review stays the stable name.
- The docstring becomes the prompt description so write it for a human reader.
- Client(mcp) connects in process which is handy for tests. A real host would connect over stdio or Streamable HTTP.

### 7.3 Best coding practices

- Use clear human friendly names and add a title because a user not an AI model selects this prompt.
- Minimize required arguments and give every optional one a sensible default.
- Keep parameters as str since argument values arrive as strings.
- Write the docstring as one plain sentence that tells the user what the prompt produces.
- Test each prompt with prompts/get in a small script or MCP Inspector before shipping it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK where MCPServer.prompt() is the decorator used in this lesson. Older code uses FastMCP from mcp.server.fastmcp which is the version 1 name.
- The official TypeScript SDK where McpServer.registerPrompt() takes a name and a config with title, description and an argument schema.
- The low level Server class in the Python SDK where you write the prompts/list and prompts/get handlers yourself.

### 8.2 Frameworks

Host applications show registered prompts as selectable options. Claude Code lists MCP prompts as slash commands in the form /mcp__server__prompt. VS Code with GitHub Copilot also surfaces MCP prompts through the slash command menu in chat.

### 8.3 Tools

MCP Inspector confirms newly registered prompts appear correctly during discovery with their expected arguments.

### 8.4 When to use each

Use the decorator on MCPServer for almost every server. Reach for the low level Server only when you need to build the prompt list dynamically from a database or control the raw protocol responses.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Decorator-based registration makes adding a prompt quick and straightforward.
- Sensible defaults reduce friction for the human user triggering the prompt.

### 9.2 Drawbacks

- A poorly named prompt confuses users trying to select it.
- Too many required arguments discourage adoption of an otherwise valuable prompt.

### 9.3 Trade-offs

Decorator-based registration trades some low-level control for significant simplicity and speed of development.

### 9.4 Common mistakes

- Using a developer-facing technical name instead of a clear human-friendly one.
- Requiring too many arguments without sensible defaults discouraging adoption.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses clear human-friendly naming and minimal required arguments for every registered prompt.

### 10.2 Optimization techniques

Review a registered prompt's argument list through MCP Inspector refining naming or defaults based on ease of use.

### 10.3 Performance recommendations

Keep prompt generation logic fast since it happens before the actual AI model request even begins.

---

## 11. Real Company Usage

### 11.1 Claude Code

Claude Code reads prompts/list from every connected MCP server and shows each prompt as a slash command. The prompt name becomes part of the command so a clear name directly improves what users see.

### 11.2 Visual Studio Code

VS Code supports MCP prompts in Copilot Chat. A user types a slash and picks a server prompt. VS Code then asks for each argument before it sends prompts/get.

### 11.3 MCP reference servers

The Everything reference server in the modelcontextprotocol/servers repository registers sample prompts. They include a simple prompt with no arguments and prompts that take arguments. Client developers use it to test prompt support.

### 11.4 Production architecture

A typical production server registers prompts with human-friendly names and minimal required arguments refined based on real user adoption.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server registering a prompt with a clear name minimal required arguments and sensible defaults.

### 12.2 Step-by-step implementation

1. Register a prompt with a clear human-friendly name.
2. Give it one required argument and one optional argument with a default.
3. Test triggering it through MCP Inspector with only the required argument.
4. Confirm the generated message reflects the correct default behavior.

### 12.3 Production-ready approach

A production-ready approach reviews every registered prompt's naming and argument design for ease of use by a real non-technical user.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a prompt requiring an argument that most users do not actually have a sensible value for discouraging its use.

### 13.2 Debugging techniques

When a registered prompt sees low adoption review its arguments for anything that could be made optional with a sensible default.

### 13.3 Monitoring

Track how often each registered prompt gets triggered useful for identifying which are genuinely valuable versus rarely used.

### 13.4 Logging

Log the full set of registered prompts at server startup making it easy to confirm what was actually registered.

### 13.5 Security

Apply the prompt security practices covered in Module 8 during registration especially delimiting user-provided argument values.

### 13.6 Cost optimization

Well-registered easy to use prompts reduce wasted back-and-forth compared to a user manually writing an equivalent request from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt registration uses the prompt decorator to add a function as a discoverable prompt.
- Registered prompts can return a single string or multiple role-based messages.
- Clear human-friendly naming and minimal required arguments drive real user adoption.

### 14.2 Important points to remember

- Prompt naming needs to prioritize human clarity unlike tool naming which targets the AI model.
- Review registered prompts' argument design through MCP Inspector before deploying.
- The next lesson covers graceful shutdown cleaning up properly closing out this module.

### 14.3 Quick revision

Prompt registration uses the prompt decorator to turn a clearly named minimally parameterized function into a discoverable user-triggerable prompt. The next lesson covers graceful shutdown cleaning up properly closing out this module.

