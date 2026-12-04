# MCP vs A2A

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-vs-a2a

MCP and A2A look alike at first. Both are open protocols. Both use JSON-RPC 2.0 messages that can travel over HTTP and both let a client discover what the other side offers. So teams often pick one and use it for everything. That causes trouble. **MCP** connects an agent to tools and data. A tool does one job and returns. **A2A** connects an agent to another agent. That agent can plan and ask questions and keep working for hours. Most real systems need both.

![A front desk agent uses MCP to call a rate tool that gives one reply for one call. The same agent uses A2A to give a loan assessor agent a task that can ask questions and wait](../images/aad-mcp-vs-a2a/overview.png)

*A tool answers once. An agent works on a task.*

This lesson compares the two protocols and shows how they fit together. It also gives simple questions for choosing between them. A Python example then uses both in one program with the official SDKs.

---

## 1. Understanding the Difference

These words separate the job of each protocol.

- **Tool:** A function with a fixed input and output that does one job.
- **Agent:** A program that plans and decides and may talk back.
- **Tool call:** One request and one reply with no memory between calls.
- **Task:** Work with an ID that moves through states over time.
- **Input required:** A task state where the agent waits for more details.
- **Layered design:** A2A between agents and MCP inside each agent.

> 💡 **Think of It Like This**
> 
> Think of a doctor at the district hospital in Gonda. She checks blood pressure with a machine. She presses a button and reads a number. The machine never asks her anything.
> 
> For a heart problem she refers the patient to a specialist. The specialist takes a history and asks questions and orders tests. Days later a report comes back.
> 
> **The machine is an MCP tool and the specialist is an A2A agent. A referral letter is the task and the report is the artifact.**

---

## 2. A Real Story: The Assessor That Could Not Ask

Gonda in eastern Uttar Pradesh grows paddy and sugarcane. Before each kharif season farmers queue at cooperative banks for crop loans.

### 2.1 The Setup

A cooperative bank branch in Gonda gave its front desk an assistant. A vendor supplied a crop loan assessor agent that checked land records and crop history. Branch manager Vinod Pandey wanted the assistant to use it. Developer Shalini Verma wrapped the whole assessor as one MCP tool because her team already knew MCP.

### 2.2 What Went Wrong

The assessor often needed the khatauni land record number. As a tool it had no way to ask for it. It simply replied that it could not assess the loan. Some checks also took minutes and the tool call timed out.

In two weeks the assistant told 23 farmers that no loan was possible. Several borrowed from a moneylender at a much higher rate.

![The assessor agent was wrapped as a tool. It needed the land record but could not ask a question so 23 farmers were told no loan was possible](../images/aad-mcp-vs-a2a/wrong-wrap.png)

*A tool cannot ask a question. An agent often needs to.*

### 2.3 Using Each for Its Job

Shalini split the work between the two protocols.

> 💡 **Step by Step**
> 
> - The interest rate lookup stayed an MCP tool.
> - The assessor became an A2A agent with its own card.
> - When it needed the khatauni it set its task to input required and asked.
> - The front desk passed the question to the farmer and sent the answer on the same task.
> - Long checks now reported progress instead of timing out.

---

## 3. Side by Side

The two protocols solve different problems even though their messages look alike.

| Aspect | MCP | A2A |
|---|---|---|
| Connects | An agent to tools and data | An agent to another agent |
| The other side | Does one job and returns | Plans and may ask questions |
| Unit of work | A tool call | A task with states |
| Discovery | Listing tools on a server | An agent card at a known address |
| Long work | Not its main purpose | Streaming and push updates |
| Inside view | Tool inputs are fully described | The agent's insides stay hidden |
| Usual owner | Your team or a tool vendor | Another team or company |

One detail keeps this table honest. Newer MCP versions let a server ask the user for a missing value during a tool call. This is called **elicitation**. MCP also has progress updates for slow calls. But elicitation is a quick form for the human at the screen. It is not a shared task that two programs keep coming back to. A2A builds the whole exchange around a task that can pause with input required and resume later with its own ID. So when the other side really needs to hold a conversation of its own A2A is still the better fit.

---

## 4. How They Work Together

The two protocols sit at different levels of one system.

![The front desk agent calls a rate tool server over MCP and gives a task to the loan assessor agent over A2A. The loan assessor agent in turn calls a land records server over MCP](../images/aad-mcp-vs-a2a/layers.png)

*A2A links the agents. MCP links each agent to its own tools.*

- **Between agents:** Use A2A so each agent stays a closed box.
- **Inside each agent:** Use MCP to reach that agent's tools and data.
- **Hidden tools:** The front desk never sees the land records server that the assessor uses.
- **One choice per link:** Decide for each connection on its own.

> **Golden Rule**
> 
> Use MCP when the other side is a tool. Use A2A when the other side is an agent that can think and ask questions.

---

## 5. Choosing Between Them

A few questions settle most cases.

| Question | If Yes |
|---|---|
| Might it need to ask a follow up question? | A2A |
| Can it run for minutes or hours? | A2A |
| Is it run by another team that keeps its methods private? | A2A |
| Is it a lookup or one action with clear inputs? | MCP |
| Should your own model decide when to call it? | MCP |
| Does it live in the same program as the caller? | A plain function |

---

## 6. Use Both in Python

This example uses the official MCP and A2A SDKs together. An MCP tool returns a loan rate in one call. An A2A agent assesses a loan. It first asks for the land record and then finishes on the same task once the answer arrives.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0" "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette

from a2a.client import ClientConfig, ClientFactory
from a2a.helpers import get_artifact_text, get_message_text, new_task_from_user_message, new_text_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill, Role, SendMessageRequest, TaskState
from mcp import Client
from mcp.server.mcpserver import MCPServer

logging.disable(logging.CRITICAL)
URL = "http://loan-desk.example"

tools = MCPServer("bank-tools", version="1.0")


@tools.tool()
def loan_rate(crop: str) -> str:
    """Interest rate for a crop loan."""
    return f"7 percent a year for {crop} up to Rs 3 lakh"


card = AgentCard(
    name="crop-loan-assessor", description="Assesses crop loans and asks for missing papers.", version="1.0",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(), default_input_modes=["text/plain"], default_output_modes=["text/plain"],
    skills=[AgentSkill(id="assess_loan", name="Assess a crop loan", description="Checks land and crop for a loan",
                       tags=["loan"])],
)


class LoanAssessor(AgentExecutor):
    async def execute(self, context, event_queue):
        task = context.current_task
        if task is None:
            task = new_task_from_user_message(context.message)
            await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        if "khatauni" not in context.get_user_input().lower():
            ask = updater.new_agent_message([new_text_part("Please share the khatauni land record number")])
            await updater.requires_input(ask)
            return
        result = "Eligible for Rs 1.5 lakh on 2.1 acres of paddy"
        await updater.add_artifact([new_text_part(result)], name="assessment")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


handler = DefaultRequestHandlerV2(agent_executor=LoanAssessor(), task_store=InMemoryTaskStore(), agent_card=card)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


async def send(client, text, task=None):
    message = new_text_message(text, role=Role.ROLE_USER, task_id=task.id if task else None,
                               context_id=task.context_id if task else None)
    print(f"  sent: {text}")
    async for reply in client.send_message(SendMessageRequest(message=message)):
        return reply.task


async def main():
    print("MCP tool call")
    async with Client(tools) as mcp_client:
        result = await mcp_client.call_tool("loan_rate", {"crop": "paddy"})
        print(f"  loan_rate(crop='paddy') -> {result.content[0].text}")
    print()
    print("A2A task")
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL) as http:
        client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
        task = await send(client, "Assess a crop loan of Rs 1.5 lakh for farmer G-77")
        print(f"  state {TaskState.Name(task.status.state)}  agent asks: {get_message_text(task.status.message)}")
        first_id = task.id
        task = await send(client, "Khatauni 0412", task)
        print(f"  state {TaskState.Name(task.status.state)}  {get_artifact_text(task.artifacts[0])}")
        print(f"  both turns used the same task: {task.id == first_id}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as loan_desk.py and run `python loan_desk.py`.

```text
MCP tool call
  loan_rate(crop='paddy') -> 7 percent a year for paddy up to Rs 3 lakh

A2A task
  sent: Assess a crop loan of Rs 1.5 lakh for farmer G-77
  state TASK_STATE_INPUT_REQUIRED  agent asks: Please share the khatauni land record number
  sent: Khatauni 0412
  state TASK_STATE_COMPLETED  Eligible for Rs 1.5 lakh on 2.1 acres of paddy
  both turns used the same task: True
```

### 6.3 How the Code Works

1. **loan_rate.** An MCP tool. One call gives one reply.
2. **LoanAssessor.** An A2A agent. With no land record it calls requires_input and returns.
3. **new_agent_message.** Builds the question the agent sends back with the task.
4. **send with a task.** Puts the task ID and context ID on the follow up so it continues the same task.
5. **current_task.** Lets the agent see the task it paused earlier.

Look at the A2A block. The first reply was not a failure. Its state was input required and it carried a question. The follow up went to the same task and finished it with an artifact.

### 6.4 Try These Changes Yourself

1. Add a second MCP tool for the land record and call it from inside LoanAssessor.
2. Make the assessor refuse loans above Rs 3 lakh and print the final state.
3. Send the follow up without the task ID and see a new task start instead.

---

## 7. Common Mistakes

These mistakes come from using one protocol for every job.

### 7.1 Mistakes Teams Make

- Wrapping a whole agent as one tool.
- Putting a simple lookup behind A2A tasks.
- Expecting to call a remote agent's own MCP tools directly.
- Choosing a protocol only because the team already knows it.
- Treating an input required state as a failure.
- Using either protocol where a plain function call is enough.

> **Golden Rule**
> 
> Never treat a paused task as a failed one. Read the state and answer the question it carries.

---

## 8. Interview Questions

These questions check whether you can tell the two apart.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does MCP connect? | An agent to tools and data. |
| What does A2A connect? | Agents to other agents. |
| What is the unit of work in A2A? | A task with an ID and states. |
| Can one system use both? | Yes. Agents talk over A2A and each reaches its tools over MCP. |
| Why not wrap an agent as a tool? | A tool cannot ask questions or report progress. |
| When is a plain function enough? | When the code lives in the same program. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- MCP reaches tools and A2A reaches agents.
- A tool answers once while an agent works on a task.
- A2A tasks can pause and ask for more input.
- Real systems link agents with A2A and give each one tools through MCP.
- Choose for each link on its own merits.

### 9.2 What Comes Next

Next we open up A2A itself. The lesson **A2A Architecture** shows its layers and messages.

