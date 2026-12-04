# Google Agent Development Kit

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-google-agent-development-kit

Google's Agent Development Kit or ADK is an open source framework for building agents. It has versions for Python and Java and Go and TypeScript. This lesson uses the Python version. Like the OpenAI Agents SDK it is built around agents with instructions and tools. Its strength is a strong idea of sessions. Every conversation has a session that stores its events and a state dictionary that tools and instructions can read and write. Callbacks let your code step in before or after any model call or tool call. ADK is tuned for Gemini models but it can also call other models through wrappers such as LiteLlm.

![A customer message goes to the Runner which runs the sweet_shop LlmAgent. The agent calls the add_to_cart tool. The Runner reads and writes a session with state and events and the tool writes the cart into the session state through tool_context](../images/aad-google-agent-development-kit/overview.png)

*The Runner keeps every turn in a session. Tools write into the session state.*

This lesson covers the core of ADK. You will learn agents and the runner and sessions and state. You will also see callbacks and the workflow agents that chain other agents. At the end you will run a sweet shop agent in Python that keeps its cart in session state and uses a callback to send large orders to a person. A scripted model class stands in for Gemini so no API key is needed.

---

## 1. Understanding Google ADK

These words make up the core of ADK.

- **LlmAgent:** An agent with a model and instructions and tools. Often written simply as Agent.
- **Runner:** Runs an agent for one user message and yields events as it goes.
- **Session service:** The store for sessions. InMemorySessionService is for tests and database backed services are for production.
- **Session state:** A dictionary kept with each session. Instructions can read it and tools can write it.
- **ToolContext:** An extra argument a tool can request. It gives the tool access to the session state and more.
- **Callback:** A function that runs before or after a model call or a tool call and can change or skip it.
- **output_key:** A state key where the agent's final reply is saved automatically.

> 💡 **Think of It Like This**
> 
> Think of the billing counter at a famous halwa shop in Tirunelveli. Each customer gets a bill that the clerk updates with every item. The running total is written at the bottom.
> 
> A card on the counter says that orders above 20 kg must go to the bulk desk. When a customer asks for 25 kg the clerk reads the card and calls the bulk desk instead of writing it on the bill.
> 
> **The bill is the session and its running total is session state. A card on the counter works like a callback that runs before a tool. Handing over the receipt is like output_key saving the reply.**

---

## 2. A Real Story: The Wedding Order the Kitchen Could Not Make

Tirunelveli is famous across Tamil Nadu for its wheat halwa. During the wedding season orders pour in from nearby towns.

### 2.1 The Setup

A well known halwa shop in Tirunelveli started taking orders through a WhatsApp agent. The kitchen can make at most 20 kg for a single order without planning by the bulk desk. That limit was written in the agent's prompt.

### 2.2 What Went Wrong

Murugan from Palayamkottai ordered 2 kg and then asked for 25 kg for his daughter's wedding. The model agreed and promised Saturday delivery. Five more customers got the same promise that week. Because the kitchen could not make all of it the shop had to call six families to change their orders. The cart was also kept only in the chat text so long chats sometimes lost items.

![A shop chat. Murugan orders 2 kg of wheat halwa and the cart total is Rs 960. He then asks for 25 kg for a wedding and the agent confirms delivery on Saturday. An alert says the kitchen can make at most 20 kg for one order without the bulk desk](../images/aad-google-agent-development-kit/halwa-chat.png)

*The limit lived only in the prompt. Nothing in the code stopped the large order.*

### 2.3 Rebuilding on ADK

Developer Lakshmi Narayanan rebuilt the agent with Google ADK.

> 💡 **Step by Step**
> 
> - Each new session starts with the buyer's name in its state.
> - The agent's instruction reads the name from state with a placeholder in curly braces.
> - add_to_cart takes a ToolContext and writes the cart into session state.
> - A callback that runs before every tool checks the weight. Above 20 kg it skips the tool and returns an error.
> - The model sees the error and tells Murugan that the bulk desk will call him.
> - output_key saves every final reply into state for the shop's dashboard.

---

## 3. Agents and the Runner

A small set of classes covers most ADK agents.

| Piece | What It Does | In the Code |
|---|---|---|
| LlmAgent | Holds the model and instruction and tools and callbacks | sweet_shop |
| Function tool | Any Python function with type hints and a docstring | add_to_cart |
| Runner | Runs the agent for one message and yields events | runner.run_async |
| InMemorySessionService | Creates and stores sessions | service.create_session |
| Event | One step such as a tool call or a reply | Printed as each arrives |

ADK turns plain functions into tools automatically. A parameter named tool_context of type ToolContext is not shown to the model. ADK fills it in when the tool runs.

---

## 4. Sessions and State

Sessions are where ADK shines. Each session keeps every event of the conversation and a state dictionary.

- **Create with initial state:** The shop starts each session with the customer's name.
- **Read state in instructions:** A placeholder such as customer_name in curly braces is filled from state.
- **Write state from tools:** tool_context.state works like a dictionary and changes are saved with the session.
- **Save replies with output_key:** The final reply lands in state under that key.
- **Use a real store in production:** In memory sessions vanish on restart. ADK also has DatabaseSessionService for SQL databases and VertexAiSessionService for Google Cloud.

> **Golden Rule**
> 
> Keep facts the agent acts on in session state and not only in chat text. State survives long chats and code can read it directly.

---

## 5. Callbacks

Callbacks let your code check or change the agent's next action. They are ADK's main way to enforce rules.

![The model asks for add_to_cart with 25 kg. A callback checks whether it is above 20 kg. If not the tool runs and the cart is updated. If so the tool is skipped and an error is returned to the model](../images/aad-google-agent-development-kit/callback.png)

*A callback that returns a value skips the tool. The model then sees that value as the result.*

| Callback | Runs | Common Use |
|---|---|---|
| before_model_callback | Before each model call | Block or rewrite risky input |
| after_model_callback | After each model call | Check or clean the reply |
| before_tool_callback | Before each tool call | Enforce limits and permissions |
| after_tool_callback | After each tool call | Mask data in tool results |

Returning None from a callback lets the call go ahead. Returning a value replaces the call with that value.

> **Golden Rule**
> 
> Enforce business limits in callbacks or tools. A limit written only in the instruction is a request to the model and not a rule.

---

## 6. Workflow Agents and Sub Agents

ADK can also combine agents. Some combinations are fixed in code and some are chosen by the model.

| Kind | How It Runs | Good For |
|---|---|---|
| SequentialAgent | Runs its sub agents one after another | Fixed pipelines such as draft then check |
| ParallelAgent | Runs its sub agents at the same time | Independent lookups |
| LoopAgent | Repeats its sub agents until a stop condition or a limit | Refine until good enough |
| sub_agents on an LlmAgent | The model can transfer to a sub agent | Routing like a handoff |

Workflow agents share the same session state. One agent can write a value with output_key and the next can read it in its instruction.

---

## 7. Build a Sweet Shop Agent in Python

This example builds the Tirunelveli shop agent with ADK. A scripted model class stands in for Gemini so the code runs offline.

### 7.1 The Full Code

Install ADK with `pip install google-adk` on Python 3.10 or newer. The code was checked with google-adk 2.x.

```python
import asyncio
import logging

from google.adk.agents import LlmAgent
from google.adk.models.base_llm import BaseLlm
from google.adk.models.llm_response import LlmResponse
from google.adk.runners import Runner
from google.adk.sessions import InMemorySessionService
from google.adk.tools import ToolContext
from google.genai import types

logging.disable(logging.WARNING)
PRICE_PER_KG = {"wheat halwa": 480, "kaju katli": 1100}
BULK_LIMIT_KG = 20


def add_to_cart(item: str, kg: float, tool_context: ToolContext) -> dict:
    """Add sweets to the customer's cart and return the cart total."""
    cart = tool_context.state.get("cart", [])
    cart = cart + [{"item": item, "kg": kg, "amount": PRICE_PER_KG[item] * kg}]
    tool_context.state["cart"] = cart
    return {"cart_total": sum(line["amount"] for line in cart)}


def bulk_guard(tool, args, tool_context):
    if args.get("kg", 0) > BULK_LIMIT_KG:
        return {"error": f"orders above {BULK_LIMIT_KG} kg go to the bulk desk"}
    return None


class Scripted(BaseLlm):
    model: str = "scripted"

    async def generate_content_async(self, llm_request, stream=False):
        system = llm_request.config.system_instruction or ""
        name = system.split("Customer name: ")[1].split(".")[0]
        last = llm_request.contents[-1].parts[-1]
        user = next(p.text for c in reversed(llm_request.contents) if c.role == "user" for p in c.parts if p.text)
        if last.function_response is None:
            kg = 25.0 if "25" in user else 2.0
            part = types.Part(function_call=types.FunctionCall(name="add_to_cart", args={"item": "wheat halwa", "kg": kg}))
        else:
            result = last.function_response.response
            if "error" in result:
                part = types.Part(text=f"Sorry {name}. {result['error'].capitalize()}. The bulk desk will call you today")
            else:
                part = types.Part(text=f"{name} your cart total is Rs {result['cart_total']:,.0f}")
        yield LlmResponse(content=types.Content(role="model", parts=[part]))


agent = LlmAgent(
    name="sweet_shop",
    model=Scripted(),
    instruction="You take sweet orders. Customer name: {customer_name}. Use add_to_cart for every order.",
    tools=[add_to_cart],
    before_tool_callback=bulk_guard,
    output_key="last_reply",
)


async def main():
    service = InMemorySessionService()
    runner = Runner(agent=agent, app_name="sweets", session_service=service)
    session = await service.create_session(app_name="sweets", user_id="c-118", state={"customer_name": "Murugan"})
    for text in ["Send 2 kg wheat halwa to Palayamkottai", "Also 25 kg wheat halwa for my daughter's wedding"]:
        print(f"Customer: {text}")
        msg = types.Content(role="user", parts=[types.Part(text=text)])
        async for event in runner.run_async(user_id="c-118", session_id=session.id, new_message=msg):
            for part in event.content.parts if event.content else []:
                if part.function_call:
                    print(f"  tool call add_to_cart {dict(part.function_call.args)}")
                elif part.function_response:
                    print(f"  tool result {part.function_response.response}")
                elif part.text:
                    print(f"  reply {part.text}")
    saved = await service.get_session(app_name="sweets", user_id="c-118", session_id=session.id)
    print()
    print(f"Session state cart: {saved.state['cart']}")
    print(f"Session state last_reply: {saved.state['last_reply']}")
    print(f"Events stored in the session: {len(saved.events)}")


asyncio.run(main())
```

### 7.2 What You Will See

Save the file as `sweet_shop_adk.py` and run `python sweet_shop_adk.py`.

```text
Customer: Send 2 kg wheat halwa to Palayamkottai
  tool call add_to_cart {'item': 'wheat halwa', 'kg': 2.0}
  tool result {'cart_total': 960.0}
  reply Murugan your cart total is Rs 960
Customer: Also 25 kg wheat halwa for my daughter's wedding
  tool call add_to_cart {'item': 'wheat halwa', 'kg': 25.0}
  tool result {'error': 'orders above 20 kg go to the bulk desk'}
  reply Sorry Murugan. Orders above 20 kg go to the bulk desk. The bulk desk will call you today

Session state cart: [{'item': 'wheat halwa', 'kg': 2.0, 'amount': 960.0}]
Session state last_reply: Sorry Murugan. Orders above 20 kg go to the bulk desk. The bulk desk will call you today
Events stored in the session: 8
```

### 7.3 How the Code Works

1. **add_to_cart.** A tool that reads and writes the cart in session state through tool_context.
2. **bulk_guard.** Runs before each tool call. It returns an error dictionary for orders above 20 kg so the tool never runs.
3. **Scripted.** A subclass of BaseLlm. It reads the filled in instruction and the latest message and answers like a model would.
4. **LlmAgent.** Ties the model and instruction and tool and callback together. output_key saves each reply.
5. **main.** Creates a session with the customer's name and sends two messages through the Runner.

### 7.4 Try These Changes Yourself

1. Raise BULK_LIMIT_KG to 30 and see the wedding order go through.
2. Add an after tool callback that rounds the cart total to the nearest ten rupees.
3. Wrap the agent in a SequentialAgent with a second agent that reads last_reply from state.

---

## 8. Common Mistakes

These habits cause most trouble with ADK.

### 8.1 Mistakes Teams Make

- Keeping carts and forms only in chat text instead of session state.
- Using the in memory session service in production.
- Putting business limits only in the instruction.
- Letting the model see the tool_context parameter by naming it wrongly.
- Writing callbacks that do slow work on every model call.
- Forgetting that workflow agents share one state so keys can clash.

> **Golden Rule**
> 
> Give state keys clear and unique names when several agents share a session. Two agents writing a key called result will overwrite each other.

---

## 9. Interview Questions

These questions check whether you can build agents with Google ADK.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is session state in ADK? | A dictionary stored with each session that instructions read and tools write. |
| How does a tool change state? | It takes a ToolContext argument and writes to tool_context.state. |
| What does output_key do? | Saves the agent's final reply into session state under that key. |
| How do you block a tool call? | Return a value from a before tool callback. The tool is skipped. |
| What are workflow agents? | Sequential and parallel and loop agents that run sub agents in a fixed pattern. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- ADK agents have a model and instruction and tools and callbacks.
- Every conversation is a session with events and state.
- Tools write state through ToolContext and instructions read it with placeholders.
- Callbacks enforce rules before or after model and tool calls.
- Workflow agents chain sub agents in fixed patterns.

### 10.2 What Comes Next

Microsoft also has a framework that joins agents and workflows. The next lesson **Microsoft Agent Framework** covers it.

