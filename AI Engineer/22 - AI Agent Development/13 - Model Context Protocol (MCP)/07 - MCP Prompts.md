# MCP Prompts

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-prompts

Tools serve the model and resources serve the application. **MCP prompts** serve the user. A prompt is a ready made message template stored on a server. The user picks one from a menu or a slash command and fills in a few values. The server returns finished messages for the model. This puts a team's best instructions in one shared place. Everyone gets the same quality and a new person can do good work on the first day.

![Staff pick Quote email. The host asks for grade and tins and the server fills the template. The messages go to the model](../images/aad-mcp-prompts/overview.png)

*The user chooses and the server writes the instruction.*

This lesson covers how prompts work and how to design them. It also covers the care they still need. A Python example then builds two prompts with the official SDK including one with several messages.

---

## 1. Understanding Prompts

These words describe templates offered by a server.

- **Prompt:** A named message template on a server.
- **Argument:** A value the user fills in such as the grade.
- **User controlled:** The user picks it and the model does not.
- **Title:** The friendly name shown in the host's menu.
- **Completion:** Suggestions for an argument while the user types.
- **Prompt messages:** The list of messages a prompt returns for the model.

> 💡 **Think of It Like This**
> 
> Think of a typist outside the district court in Srikakulam. He keeps ready formats for an affidavit and a rent agreement. You pick the format and give your name and date.
> 
> The result comes out right every time because a careful lawyer wrote the format once. You did not need to know the wording.
> 
> **Each format is a prompt and your name and date are its arguments. Picking the format yourself is what user controlled means.**

---

## 2. A Real Story: The Quote With No Validity

Palasa in Srikakulam district is a centre for cashew processing. Exporters there send kernels in tins to buyers overseas.

### 2.1 The Setup

A cashew exporter in Palasa had a writing assistant for quotes and replies. Owner Mohan Rao Dola wanted every email to read well. Developer Sneha Pattnaik gave the staff a chat box. Each person typed their own instruction.

### 2.2 What Went Wrong

Results varied with whoever typed. One staff member forgot to ask for a validity period in a quote to a buyer in Germany. Cashew prices rose sharply a month later. The buyer placed a large order at the old rate and pointed out that the quote had no end date.

Mohan honoured it to keep the buyer and lost about Rs 1.4 lakh.

![Each person writes their own instruction. One quote leaves out the validity. Cashew prices rise and the old rate is held for months](../images/aad-mcp-prompts/no-validity.png)

*One missing line cost more than the assistant had saved.*

### 2.3 Sharing the Best Instruction

Sneha moved the instructions into prompts on an MCP server.

> 💡 **Step by Step**
> 
> - Mohan and his senior staff wrote the best version of each instruction.
> - A Quote email prompt took grade and tins and an optional port.
> - The template always asked for the tin size and a validity of 7 days.
> - A Reply to a complaint prompt took the buyer and the issue.
> - Staff picked from a menu and filled in the values.

---

## 3. How Prompts Work

Prompts follow the same discover and use pattern as everything else in MCP.

- **prompts/list:** Returns each prompt's name and title and description and arguments.
- **Host shows them:** Many hosts offer prompts as a menu or slash commands. Claude Code for example lists each MCP prompt as a slash command named after the server and the prompt.
- **completion/complete:** While the user types an argument the host can ask the server for suggestions such as valid grades.
- **prompts/get:** Sends the chosen prompt and arguments and gets messages back.
- **Host sends them on:** The messages join the conversation for the model.

![Three offerings. Prompts are chosen by the user and resources by the application and tools by the model](../images/aad-mcp-prompts/who-chooses.png)

*A quick way to remember the three.*

---

## 4. Designing Good Prompts

A prompt is a small product. It should be easy to pick and hard to misuse.

- **One task per prompt:** Quote email and complaint reply are separate.
- **Few arguments:** Ask only for what changes each time.
- **Sensible defaults:** Make common values optional such as the usual port.
- **Several messages:** Split context and instructions when that reads better.
- **Clear titles:** People choose from a list so names matter.
- **Keep it on the server:** One change reaches every application.

> **Golden Rule**
> 
> Put a team's best instruction in one shared prompt. It is the easiest way to make everyone's results match.

---

## 5. Prompts Still Need Care

A prompt turns into text the model will follow.

- **Trust the source:** A prompt from an unknown server can carry harmful instructions.
- **Show the result:** Hosts should let users see what will be sent.
- **Check required values:** The host can read which arguments are required and ask before calling.
- **Treat arguments as data:** Text pasted by a user goes into the template and may contain instructions.
- **Version changes:** A changed prompt changes every result so test it first.

---

## 6. Build Prompts in Python

This example builds two prompts with the official SDK. One has an optional argument and one returns three messages. The host checks required arguments before it calls.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.prompts.base import AssistantMessage, UserMessage

logging.disable(logging.CRITICAL)
server = MCPServer("cashew-export", version="1.0")


@server.prompt(title="Quote email")
def quote_email(grade: str, tins: int, port: str = "Visakhapatnam") -> list:
    """Draft a quote email for a cashew buyer."""
    return [
        UserMessage(f"Write a short quote email for {tins} tins of {grade} cashew kernels shipped from {port}."),
        UserMessage("State the grade and the tin size of 11.34 kg and the validity of 7 days. Use a formal tone."),
    ]


@server.prompt(title="Reply to a complaint")
def complaint_reply(buyer: str, issue: str) -> list:
    """Draft a polite reply to a buyer complaint."""
    return [
        UserMessage(f"Buyer {buyer} complained about: {issue}."),
        AssistantMessage("I will apologise once and state the next step and the date."),
        UserMessage("Write the reply in under 80 words."),
    ]


async def main():
    async with Client(server) as client:
        for p in (await client.list_prompts()).prompts:
            args = [f"{a.name}{'' if a.required else ' (optional)'}" for a in p.arguments]
            print(f"prompt  {p.name}  title: {p.title}  arguments: {', '.join(args)}")
        print()
        got = await client.get_prompt("quote_email", {"grade": "W240", "tins": "50"})
        for m in got.messages:
            print(f"  {m.role}: {m.content.text}")
        print()
        got = await client.get_prompt("complaint_reply", {"buyer": "Hamburg Foods", "issue": "broken kernels"})
        print(f"  complaint_reply gives {len(got.messages)} messages with roles {[m.role for m in got.messages]}")
        given = {"grade": "W240"}
        prompt = next(p for p in (await client.list_prompts()).prompts if p.name == "quote_email")
        missing = [a.name for a in prompt.arguments if a.required and a.name not in given]
        print(f"  host check before calling: ask the user for {', '.join(missing)}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as cashew_prompts.py and run `python cashew_prompts.py`.

```text
prompt  quote_email  title: Quote email  arguments: grade, tins, port (optional)
prompt  complaint_reply  title: Reply to a complaint  arguments: buyer, issue

  user: Write a short quote email for 50 tins of W240 cashew kernels shipped from Visakhapatnam.
  user: State the grade and the tin size of 11.34 kg and the validity of 7 days. Use a formal tone.

  complaint_reply gives 3 messages with roles ['user', 'assistant', 'user']
  host check before calling: ask the user for tins
```

### 6.3 How the Code Works

1. **@server.prompt.** Turns a function into a prompt. Its arguments come from the function's parameters.
2. **The default on port.** Makes that argument optional.
3. **UserMessage and AssistantMessage.** Build a list of messages with roles.
4. **get_prompt.** Sends the arguments and returns the finished messages. Prompt arguments always travel as strings in the protocol which is why tins is sent as "50". The SDK converts it to the int the function expects.
5. **The host check.** Reads the required arguments and asks the user for what is missing.

Look at the first prompt's messages. The template added the tin size and the validity even though the user gave only the grade and the tins. The port also filled itself in. The last line shows the host asking for tins before calling.

### 6.4 Try These Changes Yourself

1. Add an argument for the currency with a default of USD.
2. Add a prompt for a shipment delay notice.
3. Change the validity to 5 days and see every quote change at once.

---

## 7. Common Mistakes

Prompt mistakes usually come from treating them as tools.

### 7.1 Mistakes Teams Make

- Expecting the model to pick prompts by itself.
- Asking for too many arguments.
- Keeping team instructions in private notes.
- Changing a shared prompt with no testing.
- Using prompts from unknown servers without reading them.
- Letting required arguments go unchecked.

> **Golden Rule**
> 
> Read prompts from outside servers before offering them to your team. A prompt is an instruction someone else wrote.

---

## 8. Interview Questions

These questions check whether you understand MCP prompts.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an MCP prompt? | A named message template on a server. |
| Who chooses a prompt? | The user. |
| What does prompts/get return? | Finished messages for the model. |
| How does a host usually show prompts? | As a menu or slash commands. |
| Why keep prompts on the server? | One change reaches every application. |
| What risk do prompts carry? | They are instructions that may come from an untrusted server. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Prompts are templates the user chooses.
- Arguments fill in what changes.
- Servers return finished messages.
- Shared prompts raise everyone's quality.
- Read prompts from outside before trusting them.

### 9.2 What Comes Next

You have seen all three offerings. The next lesson **MCP Transport Mechanisms** covers how messages travel.

