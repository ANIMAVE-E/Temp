# Microsoft Agent Framework

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-microsoft-agent-framework

Microsoft Agent Framework is Microsoft's open source framework for agents in Python and .NET. Microsoft built it as the next step after its earlier Semantic Kernel and AutoGen projects. It has two halves. Agents use a chat client and tools and sessions to hold a conversation. Workflows connect executors with edges to run fixed multi step processes. A useful built in feature lets any tool demand human approval before it runs.

![A trucker message reaches the yard_agent. The get_status tool runs freely. The release_container tool needs approval. When approved the container is released with a gate pass and when rejected the trucker is told to see customs](../images/aad-microsoft-agent-framework/overview.png)

*Questions run freely. The risky release waits for a supervisor's answer.*

This lesson covers the agent half and the workflow half of Microsoft Agent Framework. You will learn chat clients and tools and sessions and the approval flow. You will also learn how executors and edges form a workflow. At the end you will run a container yard agent in Python with a scripted chat client so no API key is needed. The class names here match the 1.x releases of the Python package and the code was checked with version 1.26. Earlier previews used names such as ChatAgent and AgentThread.

---

## 1. Understanding Microsoft Agent Framework

These words make up the framework's core.

- **Agent:** Holds a chat client and instructions and tools. Its run method answers one message.
- **Chat client:** The connection to a model provider. Clients exist for OpenAI and Azure OpenAI and others.
- **Tool:** A Python function marked with `@tool`. Its type hints and docstring become the schema.
- **approval_mode:** A tool setting. always_require makes every call wait for a person.
- **AgentSession:** Holds the conversation so later runs continue it.
- **Workflow:** A fixed graph of executors joined by edges and built with WorkflowBuilder.
- **Executor:** One step in a workflow. It receives a message and sends a message or yields an output.

> 💡 **Think of It Like This**
> 
> Think of the gate office at a container freight station in Thoothukudi. A clerk answers truckers' questions all day. Where is my container and has customs cleared it.
> 
> The gate itself opens only with the supervisor's signature. The release paperwork also always moves in the same order. Documents are checked and then customs and then the gate pass is printed.
> 
> **The clerk is the agent and the questions are free tools. A supervisor's signature plays approval_mode. Fixed paperwork order is a workflow and each desk is an executor.**

---

## 2. A Real Story: The Container That Left Too Early

Thoothukudi port handles container traffic for much of southern Tamil Nadu. Freight stations near the port hold containers until customs clears them.

### 2.1 The Setup

A container freight station in Thoothukudi gave truckers an agent on WhatsApp. It could check a container's position and customs status. It could also release a container and print a gate pass. Release was just another tool.

### 2.2 What Went Wrong

A trucker asked the agent to release MSKU 2290 and said it was urgent. The model called the release tool. The container was under a customs hold for an invoice mismatch. It left the yard before anyone noticed. The station faced a penalty and an inquiry. The steps of a release had also run in whatever order the model chose.

![Comparison of two yard agents. Release as a normal tool let the model release a container under customs hold which brought a penalty and an inquiry and ran release steps in any order. With approval and a workflow on Microsoft Agent Framework release always needs a supervisor and the run pauses with an approval request and a rejection tells the trucker why while release steps run in fixed order](../images/aad-microsoft-agent-framework/yard-compare.png)

*Status questions stayed fast. Only the risky action needs a person now.*

### 2.3 Approval and a Workflow

Developer Selvi Raj rebuilt the agent on Microsoft Agent Framework.

> 💡 **Step by Step**
> 
> - get_status stays a normal tool so status questions are answered at once.
> - release_container is marked so that every call waits for approval.
> - When the model calls it the run returns an approval request instead of running the tool.
> - The supervisor sees the container and says yes or no.
> - For TGHU 4417 the answer is yes and a gate pass is issued.
> - For MSKU 2290 the answer is no. The tool result says the call was rejected and the trucker is sent to the customs desk.
> - The release steps themselves run as a fixed workflow of three executors.

---

## 3. Agents and Chat Clients

An agent in this framework is built from a model client plus tools.

| Piece | What It Does | In the Code |
|---|---|---|
| Agent | Answers messages using its client and tools | yard_agent |
| Chat client | Talks to the model | Scripted stands in for a real client |
| @tool | Turns a function into a tool | get_status and release_container |
| create_session | Starts a conversation that later runs continue | One session for the trucker |
| run | Answers one message and returns a response | agent.run with the session |

The chat client is the only part tied to a model provider. Swapping providers means swapping the client. In the code a small class built on BaseChatClient plays the model so the example runs offline.

---

## 4. Tool Approval

Approval is set on the tool and not in the prompt. The framework enforces it whatever the model says.

- **Mark the tool:** Use approval_mode always_require on any tool that changes money or goods or access.
- **Read the request:** When such a tool is called the response carries user_input_requests with the function call and its arguments.
- **Answer it:** Turn the request into an approval response with yes or no and send it back in the same session.
- **Handle rejection:** A rejected call returns a tool result saying it was rejected. The model can then explain this to the user.

This is the same idea as LangGraph's interrupt in **Interrupts and Human Approval**. Here it is a property of the tool rather than a call inside a node.

> **Golden Rule**
> 
> Mark every tool that moves money or goods or opens access as needing approval. Decide this when the tool is written.

---

## 5. Workflows

Some processes should never vary. A release must always check documents and then customs and then issue the gate pass. A workflow fixes that order in code.

![A container number enters the check_documents executor which sends to check_customs which sends to issue_gate_pass which yields the workflow output](../images/aad-microsoft-agent-framework/workflow.png)

*Each executor does one step and passes a message to the next.*

| Builder Method | What It Makes |
|---|---|
| add_edge | One executor always sends to the next |
| add_fan_out_edges | One executor sends to several at once |
| add_fan_in_edges | Several executors feed one that waits for all |
| add_switch_case_edge_group | A message goes to one of several executors by a condition |

Executors can be small functions marked with `@executor` or classes. An executor calls send_message to pass work on and yield_output to give the workflow's result. Agents can also be placed inside workflows as steps. Workflows support checkpoints too so long processes can resume.

---

## 6. Build a Yard Agent in Python

This example runs three trucker requests through the agent with one approved and one rejected release. It then runs the fixed release workflow.

### 6.1 The Full Code

Install the framework with `pip install agent-framework` on Python 3.10 or newer. That package pulls in every provider integration. If you only need the core classes used here `pip install agent-framework-core` is a much smaller install.

```python
import asyncio

from typing_extensions import Never
from agent_framework import (Agent, BaseChatClient, ChatResponse, Content, FunctionInvocationLayer, Message, WorkflowBuilder,
                             WorkflowContext, executor, tool)

YARD = {"TGHU 4417": "Row C stack 3. Customs cleared", "MSKU 2290": "Row F stack 1. Customs hold for invoice mismatch"}


@tool
def get_status(container: str) -> str:
    """Return the yard position and customs status of a container."""
    return YARD[container]


@tool(approval_mode="always_require")
def release_container(container: str) -> str:
    """Release a container from the yard to the trucker."""
    return f"{container} released with gate pass GP-{container[-4:]}"


class Scripted(FunctionInvocationLayer, BaseChatClient):
    def _inner_get_response(self, *, messages, stream, options, **kwargs):
        async def respond():
            user = next(c.text for m in reversed(messages) if m.role == "user" for c in m.contents if c.type == "text")
            container = "TGHU 4417" if "4417" in user else "MSKU 2290"
            results = [c for m in messages[-2:] for c in m.contents if c.type == "function_result"]
            if results:
                outcome = str(results[-1].result)
                text = f"{container} was not released. Please see the customs desk (tool said: {outcome})" if "rejected" in outcome else outcome
                return ChatResponse(messages=[Message(role="assistant", contents=[text])])
            name = "release_container" if "release" in user.lower() else "get_status"
            call = Content.from_function_call(call_id=f"c-{container}", name=name, arguments={"container": container})
            return ChatResponse(messages=[Message(role="assistant", contents=[call])])
        return respond()


agent = Agent(client=Scripted(), name="yard_agent", instructions="Help truckers at the freight station", tools=[get_status, release_container])


async def chat(session, text, approve=None):
    print(f"Trucker: {text}")
    reply = await agent.run(text, session=session)
    if reply.user_input_requests:
        request = reply.user_input_requests[0]
        call = request.function_call
        print(f"  approval needed for {call.name} {call.parse_arguments()}")
        print(f"  supervisor says {'yes' if approve else 'no'}")
        reply = await agent.run(Message(role="user", contents=[request.to_function_approval_response(approve)]), session=session)
    print(f"  agent: {reply.text}")
    print()


@executor(id="check_documents")
async def check_documents(container: str, ctx: WorkflowContext[str]) -> None:
    await ctx.send_message(f"{container} bill of lading matched")


@executor(id="check_customs")
async def check_customs(note: str, ctx: WorkflowContext[str]) -> None:
    await ctx.send_message(f"{note} then out of charge order found")


@executor(id="issue_gate_pass")
async def issue_gate_pass(note: str, ctx: WorkflowContext[Never, str]) -> None:
    await ctx.yield_output(f"{note} then gate pass issued")


async def main():
    session = agent.create_session()
    await chat(session, "Where is TGHU 4417?")
    await chat(session, "Please release TGHU 4417", approve=True)
    await chat(session, "Please release MSKU 2290", approve=False)
    workflow = WorkflowBuilder(start_executor=check_documents).add_edge(check_documents, check_customs).add_edge(check_customs, issue_gate_pass).build()
    result = await workflow.run("TGHU 4417")
    print("Fixed release workflow")
    print(f"  {result.get_outputs()[0]}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as `yard_agent.py` and run `python yard_agent.py`.

```text
Trucker: Where is TGHU 4417?
  agent: Row C stack 3. Customs cleared

Trucker: Please release TGHU 4417
  approval needed for release_container {'container': 'TGHU 4417'}
  supervisor says yes
  agent: TGHU 4417 released with gate pass GP-4417

Trucker: Please release MSKU 2290
  approval needed for release_container {'container': 'MSKU 2290'}
  supervisor says no
  agent: MSKU 2290 was not released. Please see the customs desk (tool said: Error: Tool call invocation was rejected by user.)

Fixed release workflow
  TGHU 4417 bill of lading matched then out of charge order found then gate pass issued
```

### 6.3 How the Code Works

1. **get_status and release_container.** Two tools. The second has approval_mode always_require.
2. **Scripted.** A chat client built on FunctionInvocationLayer and BaseChatClient. It asks for a tool and then turns the tool result into a reply.
3. **chat.** Runs one message. If the response has user_input_requests it builds the supervisor's yes or no and runs again in the same session.
4. **check_documents and check_customs and issue_gate_pass.** Three executors joined by edges with WorkflowBuilder.
5. **workflow.run.** Runs the release steps in fixed order and returns the yielded output.

### 6.4 Try These Changes Yourself

1. Remove approval_mode from release_container and see MSKU 2290 released without a question.
2. Add an executor that checks a demurrage charge between customs and the gate pass.
3. Mark get_status as needing approval and notice how annoying that would be for truckers.

---

## 7. Common Mistakes

These mistakes are common with any agent framework and easy to make here.

### 7.1 Mistakes Teams Make

- Leaving risky tools without approval and trusting the prompt.
- Requiring approval on harmless tools so supervisors stop reading requests.
- Ignoring rejected calls so the user never learns why nothing happened.
- Letting an agent decide the order of steps that must always be the same.
- Starting a new session for every message and losing the conversation.
- Copying code from early previews whose class names have since changed.

> **Golden Rule**
> 
> Use agents where the next step depends on the conversation. Use workflows where the steps must always run in the same order.

---

## 8. Interview Questions

These questions check whether you can use Microsoft Agent Framework well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the two halves of the framework? | Agents for conversations with tools and workflows for fixed multi step processes. |
| How do you force approval for a tool? | Set approval_mode to always_require on the tool. |
| How is an approval answered? | Turn the request into an approval response and send it back in the same session. |
| What does an executor do? | Receives a message and either sends one on or yields the workflow's output. |
| When should you use a workflow instead of an agent? | When the steps must always run in the same order. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agents combine a model client with tools and sessions.
- approval_mode makes a tool wait for a person every time.
- Rejected calls come back as tool results the agent can explain.
- Workflows join executors with edges for fixed processes.
- Check the version you use because names changed from early previews.

### 9.2 What Comes Next

Some frameworks describe agents as a team with roles. The next lesson **CrewAI Fundamentals** shows how that works.

