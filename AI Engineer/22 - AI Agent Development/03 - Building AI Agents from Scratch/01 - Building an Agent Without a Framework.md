# Building an Agent Without a Framework

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-an-agent-without-a-framework

Many teams start their first agent by installing a big framework. That feels quick but it hides the most important part. At its heart an agent is a small program. It sends messages to a model and runs the tools the model asks for and repeats until it has an answer. In this lesson you will build that small program yourself with plain Python and no framework at all.

![A loop with a step limit in the middle that talks to the model client and the tool registry and the message history before it returns the final answer](../images/aad-building-an-agent-without-a-framework/overview.png)

*A bare agent has only four parts. The loop in the middle ties them together.*

Once you see how few parts there are every framework becomes easier to understand. You will know what it does for you and what it hides from you.

---

## 1. Understanding a Bare Agent

Before writing code it helps to know what a framework adds and what an agent truly needs.

- **What a framework gives you:** Ready made pieces such as a loop and memory classes and tool wrappers and tracing. They save typing but they also decide how your prompts and messages look.
- **What an agent really needs:** A way to call the model and a list of tools and a history of messages and a loop with a limit. Everything else is extra.
- **Why build one yourself first:** When a reply goes wrong you can print every message and see exactly what the model saw. That skill stays useful even after you move to a framework.

> 💡 **Think of It Like This**
> 
> Think of a two wheeler mechanic in Lucknow training a new apprentice. He does not start with the latest bike covered in plastic panels and sensors. He opens an old simple motorcycle and points to the engine and the carburettor and the spark plug and the chain.
> 
> Once the apprentice understands those parts he can work on any bike. The fancy panels only cover the same basic parts.
> 
> **The simple motorcycle is the bare agent you build in this lesson. The fancy bike is a framework. The engine parts inside are the same in both.**

---

## 2. A Real Story: The Bakery Order Helper

Small businesses often need only a simple agent. This story shows how a framework can make a simple job harder than it needs to be.

### 2.1 The First Attempt

Farhan builds software for Chowk Bakery in Lucknow which takes cake and sweet orders on WhatsApp. Customers keep asking where their order is. Farhan installs a popular agent framework and follows a tutorial. The helper works but it pulls in more than thirty packages and the prompt sent to the model is built deep inside the library.

### 2.2 What Went Wrong

One evening the helper starts replying with the wrong delivery time. Farhan cannot find the exact text the model received. A library update the week before had changed how tool results were formatted. Finding that took him two days of reading library code.

### 2.3 The Rewrite

Farhan rewrites the helper in about a hundred lines of plain Python. Now he can print every message that goes to the model and every reply that comes back. The same bug would take him a few minutes to find.

![Comparison of the bakery helper built with a big framework that hid the prompt and broke after an update and the plain Python version where every message can be printed](../images/aad-building-an-agent-without-a-framework/framework-compare.png)

*Same model and same tools. Only the amount of hidden code changed.*

---

## 3. The Four Parts of a Bare Agent

Every agent you build in this course has these four parts. Frameworks give them different names but they are always there.

- **Model client:** Sends the messages and the tool list to the model and returns either text or tool calls.
- **Tool registry:** A dictionary that maps each tool name to a Python function and to a description the model can read.
- **Message history:** A list of every message so far in the format the model API expects.
- **The loop:** Calls the model and runs any tools it asks for and adds the results to the history. It stops when there is an answer or the step limit is reached.

| Part | Where It Lives in Farhan's Code |
|---|---|
| Model client | ClaudeModel and ScriptedModel |
| Tool registry | TOOLS and TOOL_SPECS |
| Message history | The messages list |
| The loop | run_agent |

> **Golden Rule**
> 
> Keep the model behind one small method. The loop should not care whether a reply came from Claude or from a test script.

---

## 4. One Request From Start to Finish

Let us follow one customer question through the four parts. Watch how the message history grows at every step.

### 4.1 The Message Trail

![Sequence of a customer question going to the loop and the model asking for get_order and the loop running it and sending the result back so the model can write the final reply](../images/aad-building-an-agent-without-a-framework/message-trail.png)

*Two model calls and one tool call. The loop is the only part that talks to everyone.*

> 💡 **Step by Step**
> 
> - The loop puts the customer's question into the history as the first user message.
> - It sends the history and the tool list to the model. The model replies with a tool call for `get_order` and an ID such as call_1.
> - The loop saves that reply in the history and runs `get_order` with the order ID.
> - It adds the tool result to the history as a user message that quotes the same call ID.
> - It calls the model again. Now the model has the order facts and writes a short reply with no tool call.
> - A reply with no tool call means the job is done so the loop returns it to the customer.

### 4.2 Why Tool Calls Carry IDs

A model can ask for more than one tool in a single reply. Each call has its own ID and each result must quote the ID of the call it answers. That is how the model knows which result belongs to which request.

---

## 5. Talking to the Model API Directly

Farhan's code calls the Anthropic Messages API with a plain HTTP request. No SDK is needed. Other providers use very similar shapes.

### 5.1 What the Request Contains

| Field | What It Holds |
|---|---|
| model | The model name such as claude-sonnet-5-5 |
| max_tokens | The longest reply allowed |
| system | The instructions for the agent |
| tools | Each tool's name and description and input schema |
| messages | The full history so far |

### 5.2 What Comes Back

The reply holds a list of content blocks. A text block carries words for the user. A tool use block carries a tool name and its input and an ID. Current Claude models think before they answer so the list can also hold thinking blocks. Store the whole list in the history exactly as it came back. Do not rebuild it from the text alone. Whenever the reply contains a tool use block the loop must run that tool and call the model again.

### 5.3 Keep the Key Out of the Code

The API key is read from an environment variable called ANTHROPIC_API_KEY. It never appears in the code or the prompt or the logs. When the variable is missing the program uses a scripted stand in so it still runs on any laptop.

---

## 6. Build It in Python

Here is Farhan's full order helper. It runs on Claude when an API key is present. Without a key a scripted stand in plays the model so you can watch the loop work without spending anything.

### 6.1 The Full Code

```python
import json
import os
import urllib.request

SYSTEM = "You are the order helper for Chowk Bakery in Lucknow. Use the tools for order facts. Keep replies short."

ORDERS = {
    "CB-2041": {"item": "chocolate truffle cake 1 kg", "status": "out for delivery", "rider": "Imran", "eta": "6:40 PM"},
    "CB-2042": {"item": "kaju katli gift box of 24", "status": "being packed", "rider": None, "eta": "8:15 PM"},
}


def get_order(order_id):
    order = ORDERS.get(order_id.upper())
    return order if order else {"error": f"No order with ID {order_id}"}


TOOLS = {"get_order": get_order}
TOOL_SPECS = [
    {
        "name": "get_order",
        "description": "Look up a Chowk Bakery order by its ID such as CB-2041. Returns the item and status and rider and expected time.",
        "input_schema": {
            "type": "object",
            "properties": {"order_id": {"type": "string", "description": "Order ID that starts with CB-"}},
            "required": ["order_id"],
        },
    }
]


class ClaudeModel:
    def __init__(self, api_key, model="claude-sonnet-5-5"):
        self.api_key = api_key
        self.model = model

    def reply(self, messages):
        body = {"model": self.model, "max_tokens": 500, "system": SYSTEM, "tools": TOOL_SPECS, "messages": messages}
        request = urllib.request.Request(
            "https://api.anthropic.com/v1/messages",
            data=json.dumps(body).encode(),
            headers={"x-api-key": self.api_key, "anthropic-version": "2023-06-01", "content-type": "application/json"},
        )
        with urllib.request.urlopen(request, timeout=60) as response:
            data = json.loads(response.read())
        text = "".join(block["text"] for block in data["content"] if block["type"] == "text")
        calls = [
            {"id": block["id"], "name": block["name"], "input": block["input"]}
            for block in data["content"]
            if block["type"] == "tool_use"
        ]
        return {"text": text, "tool_calls": calls, "content": data["content"]}


class ScriptedModel:
    def reply(self, messages):
        last = messages[-1]["content"]
        if isinstance(last, list):
            order = json.loads(last[0]["content"])
            if "error" in order:
                return {"text": "I could not find that order. Please check the ID on your receipt.", "tool_calls": []}
            rider = f"{order['rider']} is on the way and" if order["rider"] else "It"
            return {"text": f"Your {order['item']} is {order['status']}. {rider} should reach you by {order['eta']}.", "tool_calls": []}
        order_id = next((w.strip("?.!") for w in last.split() if w.upper().startswith("CB-")), None)
        if order_id is None:
            return {"text": "Please share your order ID. It starts with CB.", "tool_calls": []}
        return {"text": "", "tool_calls": [{"id": "call_1", "name": "get_order", "input": {"order_id": order_id}}]}


def assistant_blocks(reply):
    if "content" in reply:
        return reply["content"]
    blocks = [{"type": "text", "text": reply["text"]}] if reply["text"] else []
    for call in reply["tool_calls"]:
        blocks.append({"type": "tool_use", "id": call["id"], "name": call["name"], "input": call["input"]})
    return blocks


def run_agent(model, question, max_steps=5):
    messages = [{"role": "user", "content": question}]
    for step in range(1, max_steps + 1):
        reply = model.reply(messages)
        if not reply["tool_calls"]:
            return reply["text"]
        messages.append({"role": "assistant", "content": assistant_blocks(reply)})
        results = []
        for call in reply["tool_calls"]:
            tool = TOOLS.get(call["name"])
            output = tool(**call["input"]) if tool else {"error": f"Unknown tool {call['name']}"}
            print(f"  step {step}: {call['name']}({call['input']}) -> {output}")
            results.append({"type": "tool_result", "tool_use_id": call["id"], "content": json.dumps(output)})
        messages.append({"role": "user", "content": results})
    return "Sorry I could not finish this request."


if __name__ == "__main__":
    api_key = os.environ.get("ANTHROPIC_API_KEY")
    model = ClaudeModel(api_key) if api_key else ScriptedModel()
    print("Model:", "Claude" if api_key else "scripted stand in")
    print()
    for question in ["Where is my cake? Order cb-2041", "Is CB-2042 ready?", "Where is my order?"]:
        print("Customer:", question)
        print("Agent:", run_agent(model, question))
        print()
```

### 6.2 What You Will See

Save the file as `bakery_agent.py` and run `python bakery_agent.py` without an API key.

```text
Model: scripted stand in

Customer: Where is my cake? Order cb-2041
  step 1: get_order({'order_id': 'cb-2041'}) -> {'item': 'chocolate truffle cake 1 kg', 'status': 'out for delivery', 'rider': 'Imran', 'eta': '6:40 PM'}
Agent: Your chocolate truffle cake 1 kg is out for delivery. Imran is on the way and should reach you by 6:40 PM.

Customer: Is CB-2042 ready?
  step 1: get_order({'order_id': 'CB-2042'}) -> {'item': 'kaju katli gift box of 24', 'status': 'being packed', 'rider': None, 'eta': '8:15 PM'}
Agent: Your kaju katli gift box of 24 is being packed. It should reach you by 8:15 PM.

Customer: Where is my order?
Agent: Please share your order ID. It starts with CB.
```

### 6.3 How the Code Works

1. **TOOLS and TOOL_SPECS.** The registry. The first maps names to functions and the second describes the tools to the model.
2. **ClaudeModel.** Builds the HTTP request and reads text blocks and tool use blocks from the reply.
3. **ScriptedModel.** Plays the model for testing. It asks for `get_order` when it sees an order ID and writes a reply once a result arrives.
4. **assistant_blocks.** Gives back the content blocks to store in the history. For Claude it returns the reply's blocks exactly as they came back. For the scripted model it builds text and tool use blocks by hand.
5. **run_agent.** The loop. It runs each requested tool and turns an unknown tool name into an error result instead of crashing. It stops when a reply has no tool calls or when five steps are used up.

### 6.4 Try These Changes Yourself

1. Set ANTHROPIC_API_KEY in your terminal and run the file again. The same loop now talks to Claude.
2. Add a second tool called `cancel_order` and describe it in TOOL_SPECS. The loop needs no changes at all.
3. Print the messages list before each model call and watch the history grow.

---

## 7. When a Framework Makes Sense

Building from scratch is the best way to learn. It is not always the best way to ship. Frameworks earn their place once the agent grows.

### 7.1 Plain Code or a Framework

| Situation | Plain Code | Framework |
|---|---|---|
| Learning how agents work | Best choice | Hides too much |
| One agent with a few tools | Simple and clear | Often more than needed |
| Many agents with shared memory and tracing | You rebuild a lot | Saves real time |
| Long tasks that pause and resume | Hard to get right | Built in support |

The rest of this module grows the bare agent into a reusable engine one piece at a time. **Agent Frameworks** later in the course shows how popular frameworks solve the same problems.

---

## 8. Common Mistakes

These mistakes show up when people jump straight to a framework or write their first loop in a hurry.

### 8.1 Mistakes Teams Make

- Using a framework without ever printing the messages it sends to the model.
- Forgetting to add the model's tool call to the history before adding the tool result.
- Writing a loop with no step limit.
- Putting the API key directly in the code.
- Spreading one provider's reply format across the whole program instead of keeping it in the model client.

> **Golden Rule**
> 
> Print the full message history whenever an agent misbehaves. Most agent bugs become obvious once you see exactly what the model was sent.

---

## 9. Interview Questions

Interviewers often ask candidates to describe or write a minimal agent loop. Doing it without a framework is a strong signal.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the minimum parts of an agent? | A model client and a tool registry and a message history and a loop with a step limit. |
| How does the loop know the task is done? | The model replies with plain text and asks for nothing more. A step limit also ends it. |
| Why do tool calls carry IDs? | So each tool result can be matched with the call it answers when there are several calls. |
| Where should the API key live? | In an environment variable or a secret store and never in the code. |
| When would you choose a framework? | When many agents need shared memory and tracing and pause and resume support. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- An agent is a model client and a tool registry and a message history and a loop.
- The loop calls the model and runs requested tools and adds results to the history.
- The task ends with a plain text reply or when the steps run out.
- Each tool result quotes the ID of the call it answers.
- The API key lives in an environment variable.
- Build it by hand first so every framework makes sense later.

### 10.2 What Comes Next

Farhan's loop works but every new agent would copy it again. In the next lesson **Designing an Agent Runtime** you will turn the loop into a runtime that many agents can share.

