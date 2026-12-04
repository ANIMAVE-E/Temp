# Prompt Templates

*AI Engineer › MCP › MCP Prompts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/prompt-templates

The previous lesson covered what MCP prompts are and how clients list and request them. This lesson covers prompt templates. It looks at the structure that makes a prompt consistent and reusable.

![A prompt template made up of a fixed structure variable slots and content filled in per invocation](../images/prompt-templates/1785827001653-224554009.png)

*A prompt template is exactly this: a fixed structure with variable slots the subject this lesson explores in full technical depth.*

---

## 1. Introduction

### 1.1 What is it?

A prompt template is a fixed message structure with variable slots. The slots are filled from the prompt's arguments on each request. The wording around them never changes so every request has the same shape.

### 1.2 Why does it exist?

Templates exist to guarantee that a well-designed request pattern stays consistent every time it gets used regardless of who triggers it or what specific values they provide.

### 1.3 Why should you learn it?

Understanding how to structure a template well is essential for building prompts that reliably produce good results from the AI model every single time.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A legal contract template has fixed clauses with blanks for specific names and dates ensuring every contract follows the same reliable structure. A prompt template works the same way keeping structure consistent while allowing specific details to vary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Without a template five different team members might phrase the same kind of request to an AI assistant five different ways getting five different qualities of result. A template ensures consistency regardless of who triggers it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A well-tuned request structure once discovered should not need to be rediscovered by every individual user writing it from scratch each time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fixed structure | The parts of a template that stay the same across every invocation |
| Variable slot | A part of the template filled in from user provided arguments |
| Message role | Who a template message is from. In MCP prompts the role is either user or assistant |
| Content block | What a message carries such as text or an image or an embedded resource |

### 3.2 Fundamental principles

A freeform request gets rewritten differently every time while a template keeps its structure consistent no matter who triggers it or what values they provide.

![A freeform request being rewritten each time compared with a template keeping its structure consistent](../images/prompt-templates/1785827003812-677792242.png)

*This consistency is exactly the core value a well-designed template provides over an equivalent freeform request written from scratch.*

### 3.3 Important components

- Fixed structure which stays the same across every invocation.
- Variable slots which change based on the arguments.
- Message roles which let a template return user messages and assistant messages in a set order.
- Content blocks which let a message carry text or an image or an embedded resource such as a file.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer writes the fixed wording of the template and decides what must stay constant.
> - They pick the parts that need to vary and turn each one into a prompt argument.
> - A user selects the prompt in the host and provides a value for each argument.
> - The client sends prompts/get and the server fills the slots and returns the list of messages.

### 4.2 Internal processing

Each message a template returns has a role. MCP prompts allow only two roles. A user message speaks as the user and an assistant message speaks as the model. There is no system role in MCP prompts. The host owns its own system prompt and a server cannot replace it. So guidelines that a template wants to set are usually placed at the start of the first user message.

### 4.3 Data flow

A template can return several messages. A common shape is a user message with the guidelines followed by a short assistant message that accepts them and then a user message with the actual question. The assistant message is a few shot style example of how the model should behave.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The template lives on the server. Every host that connects gets exactly the same wording because the filling happens in one place. Updating the template on the server updates it for every user at once.

![A host connecting through a client to a server prompt template definition producing consistent structure every time](../images/prompt-templates/1785827008168-644024742.png)

*This end-to-end view is exactly what makes prompt templates reliable building blocks within the broader MCP architecture.*

### 5.2 Component interaction

- The next lesson covers dynamic prompts which generate content at request time rather than from purely fixed wording.
- This connects to tool schemas covered in Module 7 since prompt arguments and tool parameters follow a similar named input design.
- It also connects to prompt composition covered later in this module which examines how templates can build on each other.

### 5.3 Scalability considerations

Shared conventions keep a large prompt library manageable. For example every template starts with the guidelines message and puts user content last inside clear labels. New templates then look familiar to everyone on the team.

### 5.4 Where it fits in production

In production templates are the place where a team's tested wording lives. Changing a template is a reviewed code change rather than something each user edits by hand.

---

## 6. Examples

### 6.1 Beginner example

A translate template with one variable slot. The instruction is fixed and only the text changes. Returning a plain string gives a single user message.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Translate Server")


@mcp.prompt()
def translate(text: str) -> str:
    """Translate English text into simple Hindi"""
    return f"Translate the following English text into simple everyday Hindi. Keep technical words in English.\n\nText: {text}"


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.get_prompt("translate", {"text": "Your build failed."})
        message = result.messages[0]
        print(message.role)
        print(message.content.text)


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
user
Translate the following English text into simple everyday Hindi. Keep technical words in English.

Text: Your build failed.
```

### 6.2 Intermediate example

A multi message template that sends fixed guidelines as the first user message then an assistant acknowledgement and then the varying customer question. Section 7 shows this template in full.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce support team keeps its reply rules in one support_reply template. The rules are tone and length and the ban on promising refunds. Agents only paste the customer's question so every drafted reply follows the same rules.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable multi message template written with MCP Python SDK 2.x. It requests the prompt twice with different questions so you can see that only the last message changes.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import AssistantMessage, MCPServer, Message, UserMessage

mcp = MCPServer("Support Server")

GUIDELINES = (
    "You are a support agent for ShopKart. Reply politely in at most four sentences. "
    "Never promise a refund. Ask for the order id if it is missing."
)


@mcp.prompt()
def support_reply(question: str) -> list[Message]:
    """Draft a consistent reply to a customer question"""
    return [
        UserMessage(GUIDELINES),
        AssistantMessage("Understood. Please share the customer's question."),
        UserMessage(f"Customer question: {question}"),
    ]


async def main() -> None:
    async with Client(mcp) as client:
        for question in ["Where is my order?", "Can I change my address?"]:
            result = await client.get_prompt("support_reply", {"question": question})
            for message in result.messages:
                print(f"[{message.role}] {message.content.text}")
            print("---")


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
[user] You are a support agent for ShopKart. Reply politely in at most four sentences. Never promise a refund. Ask for the order id if it is missing.
[assistant] Understood. Please share the customer's question.
[user] Customer question: Where is my order?
---
[user] You are a support agent for ShopKart. Reply politely in at most four sentences. Never promise a refund. Ask for the order id if it is missing.
[assistant] Understood. Please share the customer's question.
[user] Customer question: Can I change my address?
---
```

### 7.2 Code explanation

- GUIDELINES is the fixed structure. It is the same on every request.
- The question argument is the only variable slot so it is the only text that changes.
- UserMessage and AssistantMessage set the role of each message. MCP prompt roles are only user and assistant so a system role would be rejected by the SDK's validation.
- The old version of this code used role="system" with PromptMessage which raises a validation error in the current SDK.

### 7.3 Best coding practices

- Keep the fixed portions of a template fixed and resist making everything a variable.
- Put guidelines first and user supplied text last inside a clear label such as Customer question.
- Use assistant messages sparingly. One short acknowledgement or example is enough to set the pattern.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK whose MCPServer @mcp.prompt() decorator supports both single and multi message templates.
- UserMessage and AssistantMessage helpers in mcp.server.mcpserver plus the PromptMessage type for lower level code.
- The official TypeScript SDK which offers the same through registerPrompt.

### 8.2 Frameworks

Templating ideas from outside MCP carry over directly. LangChain's ChatPromptTemplate and plain Python f strings or Jinja templates all separate fixed wording from variables in the same way.

### 8.3 Tools

MCP Inspector lets you preview the exact messages a template generates before it ever reaches a real AI model.

### 8.4 When to use each

Use a single message template for simple cases. Use a multi message template when fixed guidelines or an example exchange should come before the varying user request.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Templates guarantee consistent structure regardless of who triggers them.
- Multi message templates let fixed guidelines and an example exchange come before the varying user content.

### 9.2 Drawbacks

- An overly rigid template can feel limiting for genuinely unique one-off requests.
- Poorly chosen fixed content can bake in assumptions that do not hold for every use case.

### 9.3 Trade-offs

Templates trade some per-request flexibility for significant reliable consistency across every use.

### 9.4 Common mistakes

- Making every part of a template variable which loses the consistency templates are meant to provide.
- Trying to return a system role message. MCP prompts only allow user and assistant roles.
- Placing user supplied text before the guidelines so it reads like part of the instructions.

---

## 10. Best Practices

### 10.1 Industry standards

Keep a template's fixed structure fixed and vary only what truly needs to change per invocation. Treat template wording like code and review changes to it.

### 10.2 Optimization techniques

Put consistent guidelines in the first user message and the specific varying request in a later user message with a clear label.

### 10.3 Performance recommendations

Keep template filling simple and fast since it happens before the model request begins. A fixed template is just string formatting and costs almost nothing.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's MCP specification defines prompt messages with only user and assistant roles. Hosts such as Claude Desktop and Claude Code keep their own system prompt and add the returned prompt messages to the conversation.

### 11.2 LangChain

LangChain's ChatPromptTemplate is a widely used template class outside MCP. It separates fixed messages from variables in the same way an MCP prompt template does.

### 11.3 Official reference servers

The everything reference server in the MCP GitHub organisation includes simple and complex sample prompts. The complex one takes arguments and returns several messages which is a good model to copy.

### 11.4 Support teams

Support teams commonly keep reply rules in one shared template so every drafted reply follows the same tone and policy. This is a general pattern rather than a claim about one company.

### 11.5 Engineering teams

Engineering teams often template code review and incident summary requests. The checklist lives in the fixed part and the diff or log goes in the variable slot.

### 11.6 GitHub

GitHub Copilot in Visual Studio Code supports reusable prompt files and also MCP prompts. Both are ways to save tested wording and reuse it across a team.

### 11.7 Production architecture

A typical production prompt library keeps each template in version control with clearly separated fixed and variable content and a test that renders it with sample arguments.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi message prompt template that puts fixed guidelines in the first user message and the varying request in the last user message.

### 12.2 Step-by-step implementation

1. Write the fixed guidelines as a constant string.
2. Define a prompt with one argument that returns a guidelines message then an assistant acknowledgement then the user's request.
3. Request the prompt through MCP Inspector or a small client with two different inputs.
4. Confirm the first two messages stay identical while only the last one changes.

### 12.3 Production-ready approach

A production-ready approach keeps fixed content in one constant and documents which parts of a template vary. A small test renders every template so a broken one is caught before release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using a role the protocol does not allow such as system which the SDK rejects. Another is an f string that leaves a slot unfilled so the model sees a literal placeholder like {question}.

### 13.2 Debugging techniques

When a template produces odd results request it with prompts/get and read the exact messages. Check which parts are fixed and which came from arguments.

### 13.3 Monitoring

Track which templates get used most often useful for prioritizing which ones deserve the most careful structural refinement.

### 13.4 Logging

Log the full generated message structure for every template invocation making structural issues easy to spot.

### 13.5 Security

Values in variable slots come from users and go straight into the model's context. Keep them after the guidelines inside clear labels and limit their length so pasted text cannot easily override the instructions.

### 13.6 Cost optimization

A consistent well-tuned template reduces wasted back-and-forth compared to inconsistent freeform requests.

---

## 14. Summary

### 14.1 Key takeaways

- A prompt template has a fixed structure with variable slots filled in per invocation.
- MCP prompt messages have only two roles user and assistant. There is no system role.
- Templates give consistent results regardless of who triggers them.

### 14.2 Important points to remember

- Keep fixed content fixed and vary only what needs to change per invocation.
- Put guidelines in the first user message and user content last.
- The next lesson covers dynamic prompts which generate content at request time.

### 14.3 Quick revision

A prompt template has a fixed structure with variable slots. It returns user and assistant messages in a set order so every request has the same shape. The next lesson covers dynamic prompts which generate content at request time.

