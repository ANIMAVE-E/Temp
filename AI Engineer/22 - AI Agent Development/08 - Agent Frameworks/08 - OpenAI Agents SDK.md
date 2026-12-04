# OpenAI Agents SDK

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-openai-agents-sdk

Not every agent needs a graph. Many need an agent with instructions and some tools and a way to pass a conversation to a more suitable agent. The OpenAI Agents SDK is a light framework built around exactly that. It gives you agents and a runner that loops for you. Tools come from plain Python functions. Handoffs move a conversation between agents and guardrails check input and output. It is small enough to learn in an afternoon and it can work with models from other providers too.

![A farmer message first passes an input guardrail. Any message with an ID number is blocked. A clean message goes to the triage agent which hands off to the Sales agent with its get_price tool or to the Complaints agent](../images/aad-openai-agents-sdk/overview.png)

*The guardrail checks the message first. Triage then hands the farmer to the agent that fits.*

This lesson covers the main pieces of this SDK. You will learn agents and the runner and function tools and handoffs. You will also learn guardrails and one default setting you should change for sensitive data. At the end you will run a three agent shop helper in Python with a scripted model so no API key is needed.

---

## 1. Understanding the OpenAI Agents SDK

These words make up the SDK's small vocabulary.

- **Agent:** A name and instructions and tools and optional handoffs and guardrails and a model.
- **Runner:** Runs the loop. It calls the model and runs tools and follows handoffs until there is a final answer.
- **Function tool:** A Python function marked with `@function_tool`. Its signature and docstring become the tool schema.
- **Handoff:** A way for one agent to pass the conversation to another. The model sees it as a tool named like transfer_to_sales.
- **Guardrail:** A check on input or output. If its tripwire is triggered the run stops with an exception.
- **Session:** Stored conversation history so later runs remember earlier turns.
- **max_turns:** The most model turns a run may take. The default is 10.

> 💡 **Think of It Like This**
> 
> Think of a busy bank branch in Nizamabad. A guard at the door checks every visitor before they come in. The enquiry counter listens to each customer and sends them to the loans desk or the complaints desk. Each desk has its own forms and its own officer.
> 
> The enquiry clerk does not try to sanction loans. The loans officer does not handle complaints. Each one is good at a small job.
> 
> **The guard is an input guardrail. The enquiry counter is the triage agent. Sending a customer to a desk is a handoff. The forms at each desk are that agent's tools.**

---

## 2. A Real Story: One Agent With Thirty Tools

Nizamabad district grows paddy and turmeric and maize. Farm input shops there sell seed and fertiliser and handle complaints about damaged bags.

### 2.1 The Setup

A chain of farm input shops in Nizamabad ran one WhatsApp agent for everything. It had thirty tools and a prompt that grew to four pages. Prices and stock and complaints and loyalty points all went through the same agent.

### 2.2 What Went Wrong

A farmer wrote that two urea bags came torn. The agent replied with the price of urea. The team could not tell which part of the long prompt had misled it. Farmers also often typed their Aadhaar numbers to register for offers. Those numbers went straight to the model provider and into the logs.

![Comparison of two designs. One agent with thirty tools answered a torn bag complaint with a price list and its prompt grew to four pages and Aadhaar numbers reached the model. Small agents with handoffs route each farmer to Sales or Complaints with short prompts and a guardrail blocks ID numbers before any model call](../images/aad-openai-agents-sdk/shop-compare.png)

*The rules did not change. Splitting them across small agents made each one easy to get right.*

### 2.3 Small Agents With Handoffs

Developer Swathi Goud rebuilt the helper on this SDK.

> 💡 **Step by Step**
> 
> - A triage agent reads each message and has two handoffs. Sales and Complaints.
> - Sales has a short prompt and one tool get_price.
> - Complaints has a short prompt about replacements and delivery.
> - An input guardrail on triage looks for twelve digit ID numbers.
> - The guardrail is set to run before the model so blocked input never reaches it.
> - A price question goes through triage to Sales and the tool in three model calls.
> - A torn bag message goes to Complaints. One with an Aadhaar number is blocked with zero model calls.

---

## 3. The Core Pieces

A working agent needs only a few lines once you know these pieces.

| Piece | How You Write It | In the Code |
|---|---|---|
| Agent | Agent with name and instructions and tools | Sales and Complaints and Triage |
| Function tool | `@function_tool` on a typed function with a docstring | get_price |
| Handoff | handoffs list on an agent | Triage hands off to Sales and Complaints |
| Input guardrail | `@input_guardrail` on a check function | no_id_numbers |
| Runner | Runner.run with an agent and the input | ask runs Triage with max_turns 6 |
| Result | final_output and new_items and last_agent | Shows the steps and who answered |

Tool schemas come from type hints and docstrings. A clear docstring is the description the model reads when it decides whether to call the tool. **Tool Descriptions and Selection** covered why that matters.

---

## 4. Handoffs

A handoff passes the whole conversation to another agent. That agent then carries on as if the user had been talking to it from the start.

- **Handoffs look like tools:** The model sees one tool per handoff named transfer_to followed by the agent name.
- **The new agent takes over:** It answers with its own instructions and tools.
- **You can see who answered:** The result's last_agent names the agent that gave the final answer.
- **Keep triage simple:** A triage agent should only route. It should not answer questions itself.

Handoffs suit conversations where one specialist should own the reply. When a manager agent should stay in charge and only borrow another agent's skill you can turn that agent into a tool instead with as_tool.

---

## 5. Guardrails

Guardrails check what goes into an agent and what comes out. When a guardrail's tripwire is triggered the run stops with an exception that your code catches.

![With run_in_parallel True which is the default the guardrail and the model start together so the model may already have seen the input. With run_in_parallel False the guardrail runs first and the model never sees blocked input](../images/aad-openai-agents-sdk/guardrail-timing.png)

*The default runs the check alongside the model. For sensitive data run it first.*

- **Input guardrails:** Run on the first agent's input. Good for blocking personal data or off topic requests.
- **Output guardrails:** Run on the final answer. Good for catching leaked data or banned promises.
- **Parallel by default:** In the version used here an input guardrail runs alongside the model unless run_in_parallel is False.
- **Cheap checks first:** A regular expression or a small model makes a fast guardrail.

> **Golden Rule**
> 
> When a guardrail exists to keep data away from the model set it to run before the model. A parallel check can only stop the reply and not the exposure.

---

## 6. Sessions and Limits

A few more settings matter in real use.

| Setting | What It Does | Advice |
|---|---|---|
| session | Keeps conversation history across runs such as SQLiteSession | Use one session per chat |
| max_turns | Stops a run after this many model turns. Default 10 | Set it to what the task really needs |
| model | Picks the model for each agent | Use a cheaper model for triage |
| Tracing | Records every step of each run. On by default | Keep it on in production and turn it off in offline tests |

---

## 7. Build a Shop Helper in Python

This example builds the Nizamabad helper with three agents. A small scripted model class stands in for a real model so the code runs offline. Replacing it with a real model name is the only change needed later.

### 7.1 The Full Code

Install the SDK with `pip install openai-agents` on Python 3.10 or newer.

```python
import asyncio
import json
import re

from agents import (Agent, GuardrailFunctionOutput, InputGuardrailTripwireTriggered, Model, ModelResponse, Runner, Usage,
                    function_tool, input_guardrail, set_tracing_disabled)
from openai.types.responses import ResponseFunctionToolCall, ResponseOutputMessage, ResponseOutputText

set_tracing_disabled(True)
PRICES = {"BPT 5204 paddy seed": 1150, "urea 45 kg": 267}


def say(text):
    return [ResponseOutputMessage(id="m", type="message", role="assistant", status="completed", content=[ResponseOutputText(type="output_text", text=text, annotations=[])])]


def call(name, args):
    return [ResponseFunctionToolCall(type="function_call", name=name, arguments=json.dumps(args), call_id=f"c-{name}", id=f"f-{name}")]


def tool_outputs(items, name):
    return [i["output"] for i in items if isinstance(i, dict) and i.get("type") == "function_call_output" and i.get("call_id") == f"c-{name}"]


MODEL_CALLS = []


class Scripted(Model):
    def __init__(self, decide):
        self.decide = decide

    async def get_response(self, system_instructions, input, model_settings, tools, output_schema, handoffs, tracing, *, previous_response_id=None, conversation_id=None, prompt=None):
        MODEL_CALLS.append(1)
        items = input if isinstance(input, list) else [{"role": "user", "content": input}]
        question = next(i["content"] for i in items if isinstance(i, dict) and i.get("role") == "user")
        return ModelResponse(output=self.decide(question, items, [h.tool_name for h in handoffs]), usage=Usage(), response_id=None)

    def stream_response(self, *args, **kwargs):
        raise NotImplementedError


@function_tool
def get_price(item: str) -> str:
    """Return the shop price for a seed or fertiliser item."""
    return f"{item} costs Rs {PRICES[item]}"


@input_guardrail(run_in_parallel=False)
async def no_id_numbers(ctx, agent, user_input):
    found = re.search(r"\b\d{4}\s?\d{4}\s?\d{4}\b", str(user_input))
    return GuardrailFunctionOutput(output_info="aadhaar like number" if found else "clean", tripwire_triggered=bool(found))


def sales_brain(question, items, handoffs):
    done = tool_outputs(items, "get_price")
    if not done:
        return call("get_price", {"item": "BPT 5204 paddy seed"})
    return say(f"{done[-1]} for a 25 kg bag at our Nizamabad shop")


def complaints_brain(question, items, handoffs):
    return say("Sorry about the torn bags. A replacement is booked and our van will reach Armoor tomorrow")


sales = Agent(name="Sales", instructions="Answer price questions with the price tool", tools=[get_price], model=Scripted(sales_brain))
complaints = Agent(name="Complaints", instructions="Handle complaints politely", model=Scripted(complaints_brain))


def triage_brain(question, items, handoffs):
    target = "Complaints" if "torn" in question or "complaint" in question else "Sales"
    return call(next(h for h in handoffs if h.endswith(target.lower())), {})


triage = Agent(name="Triage", instructions="Send each farmer to the right agent", handoffs=[sales, complaints], input_guardrails=[no_id_numbers], model=Scripted(triage_brain))


async def ask(text):
    MODEL_CALLS.clear()
    print(f"Farmer: {text}")
    try:
        result = await Runner.run(triage, text, max_turns=6)
    except InputGuardrailTripwireTriggered:
        print(f"  guardrail tripped and the model was called {len(MODEL_CALLS)} times")
        print("  reply: please do not share Aadhaar numbers in this chat")
        print()
        return
    steps = [type(i).__name__.replace("Item", "") for i in result.new_items]
    print(f"  steps: {' > '.join(steps)}")
    print(f"  answered by {result.last_agent.name} after {len(MODEL_CALLS)} model calls: {result.final_output}")
    print()


async def main():
    await ask("What is the price of BPT 5204 paddy seed?")
    await ask("Two urea bags came torn yesterday")
    await ask("My Aadhaar is 4521 8890 1234 please register me")


asyncio.run(main())
```

### 7.2 What You Will See

Save the file as `shop_agents.py` and run `python shop_agents.py`.

```text
Farmer: What is the price of BPT 5204 paddy seed?
  steps: HandoffCall > HandoffOutput > ToolCall > ToolCallOutput > MessageOutput
  answered by Sales after 3 model calls: BPT 5204 paddy seed costs Rs 1150 for a 25 kg bag at our Nizamabad shop

Farmer: Two urea bags came torn yesterday
  steps: HandoffCall > HandoffOutput > MessageOutput
  answered by Complaints after 2 model calls: Sorry about the torn bags. A replacement is booked and our van will reach Armoor tomorrow

Farmer: My Aadhaar is 4521 8890 1234 please register me
  guardrail tripped and the model was called 0 times
  reply: please do not share Aadhaar numbers in this chat
```

### 7.3 How the Code Works

1. **Scripted.** A subclass of the SDK's Model. Its get_response returns tool calls or messages from a small decide function.
2. **get_price.** A function tool. The SDK builds its schema from the type hints and the docstring.
3. **no_id_numbers.** An input guardrail with run_in_parallel set to False so it runs before any model call.
4. **triage_brain.** Picks the handoff tool for Sales or Complaints from the handoff names it is given.
5. **Runner.run.** Runs Triage and follows the handoff and the tool call to a final answer.
6. **MODEL_CALLS.** Counts model calls so you can see the guardrail stop the third message before any.

### 7.4 Try These Changes Yourself

1. Change run_in_parallel to True. The regex check is so fast that it still trips before the model starts so the count stays 0. Now add `await asyncio.sleep(0.5)` at the top of no_id_numbers to stand in for a slower check such as a small model. The model is now called once before the tripwire stops the run and it has already seen the Aadhaar number.
2. Add a Stock agent and a handoff to it from Triage.
3. Pass a SQLiteSession to Runner.run and ask a follow up question in a second run.

---

## 8. Common Mistakes

The SDK is simple but a few habits cause trouble.

### 8.1 Mistakes Teams Make

- Giving one agent every tool instead of splitting the work.
- Letting the triage agent answer questions as well as route them.
- Leaving sensitive data guardrails on parallel mode.
- Writing tool functions with vague docstrings.
- Forgetting to catch guardrail exceptions so the user sees an error.
- Keeping the default max_turns without thinking about the task.

> **Golden Rule**
> 
> Give every function tool a precise docstring. It is the only description of the tool the model will read.

---

## 9. Interview Questions

These questions check whether you can use this SDK well.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the Runner do? | Loops between the model and tools and handoffs until there is a final answer. |
| How does the model see a handoff? | As a tool named transfer_to followed by the target agent's name. |
| What happens when a guardrail trips? | The run stops with a tripwire exception that your code catches. |
| Why set run_in_parallel to False for some guardrails? | So the model never sees input that must be blocked. |
| How is a tool schema built? | From the function's type hints and docstring. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Agents have instructions and tools and handoffs and guardrails.
- The Runner loops for you and stops at max_turns.
- Handoffs pass the conversation to a specialist agent.
- Guardrails stop a run when a tripwire triggers.
- Run data protection guardrails before the model.

### 10.2 What Comes Next

Google has its own agent framework with sessions and state built in. The next lesson **Google Agent Development Kit** covers it.

