# Implementing the Agent Loop

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-implementing-the-agent-loop

The loop is the heart of every agent. On paper it looks simple. Call the model and run the tools it asks for and repeat. In practice most agent bugs hide in the details of this loop. What happens when the model asks for two tools at once? What if a tool fails? What if the reply is cut off halfway? This lesson builds the loop carefully and handles each of these cases.

![The agent loop sends the history to the model and checks the stop reason. Tool use runs every tool call and adds all results in one message before looping back. End turn returns the answer and max tokens handles a cut off reply](../images/aad-implementing-the-agent-loop/overview.png)

*After each model call the stop reason picks one of three paths.*

By the end you will have a loop that never sends a broken history to the model and never crashes on a half finished reply.

---

## 1. Understanding the Agent Loop

The loop has one job. It keeps the conversation with the model going until the model is done or a limit is hit.

### 1.1 What One Turn of the Loop Does

Each turn sends the full history to the model and saves the reply in the history. Then it looks at the stop reason. If the model wants tools the loop runs them and adds the results. Then the next turn begins.

### 1.2 Stop Reasons

Every model reply comes with a stop reason that says why the model stopped writing. The loop decides its next move from this one field.

| Stop Reason | What It Means | What the Loop Does |
|---|---|---|
| end_turn | The model finished its reply | Return the text as the answer |
| tool_use | The model wants one or more tools | Run them all and loop again |
| max_tokens | The reply hit the length limit | Mark it as cut off or ask for more |
| Anything else | Something unexpected | Stop safely and report it |

Real APIs have a few more values. The Anthropic Messages API can also return `stop_sequence` when a custom stop string appears and `refusal` when the model declines for safety reasons. The OpenAI Chat Completions API names the same idea `finish_reason` and uses `stop` and `tool_calls` and `length`. The names differ but the loop logic is the same. That is why the last row of the table matters. Any value your code does not expect should stop the loop safely instead of being treated as a normal answer.

> 💡 **Think of It Like This**
> 
> Think of a busy tiffin restaurant in Coimbatore. A waiter takes an order from table 4 for two idlis and a filter coffee. He writes both items on one ticket and passes it to the kitchen.
> 
> The kitchen sends out the idlis and the coffee each marked with the ticket number. The waiter must carry both to table 4 together. If he brings only the coffee the table cannot finish the order and calls him back.
> 
> **The ticket is the model's reply with two tool calls. The dishes are the tool results. The loop is the waiter who must deliver every result with the right ticket number before the next order.**

---

## 2. A Real Story: The Dealer Who Asked Two Things

Some bugs only appear when users ask in a slightly different way than the developer tested.

### 2.1 The Setup

Karthik works at Kovai Pumps in Coimbatore which sells water pumps through dealers across Tamil Nadu and Kerala. He builds a WhatsApp agent that answers dealer questions about stock and prices. In testing he asks one thing at a time and everything works.

### 2.2 What Went Wrong

Experienced dealers type both questions in one line. Need 10 KP-50 pumps. What is the stock and the dealer price? The model sensibly requests both tools in a single reply. Karthik's loop runs only the first tool call and sends back one result. The model API rejects the next request because one tool call has no result. The dealer sees something went wrong.

### 2.3 The Fixed Loop

Karthik changes the loop to run every tool call in the reply and send all the results together in one message. Each result carries the ID of the call it answers.

![Dealer support agent that asks for check_stock and get_price in one reply and then writes the stock and dealer price reply once both results are back](../images/aad-implementing-the-agent-loop/dealer-run.png)

*Two tool calls in one reply. Both results go back together in the next message.*

> 💡 **Step by Step**
> 
> - The dealer's question goes into the history as the first user message.
> - The model replies with a short text and two tool use blocks with IDs toolu_01 and toolu_02.
> - The loop saves that whole reply in the history exactly as it came.
> - It runs `check_stock` and `get_price` and builds two tool result blocks with matching IDs.
> - Both results go into one user message which is added to the history.
> - On the next call the model sees both answers and replies with stock and price together.

---

## 3. The Message History in Detail

The model API is strict about the shape of the history. Getting this shape right removes a whole class of bugs.

![Four messages in order. A user question then an assistant reply with text and two tool use blocks then a user message with two tool result blocks then the final assistant text](../images/aad-implementing-the-agent-loop/history.png)

*User and assistant messages take turns. Tool results travel inside a user message.*

Four rules keep this history valid.

- **Keep the assistant reply whole:** Save the text and every tool use block exactly as the model sent them.
- **Answer every call in the next message:** All tool results for one reply go into a single user message right after it.
- **Match the IDs:** Each tool result quotes the ID of the call it answers so the order does not matter to the model.
- **Mark failures:** A failed tool still gets a result. Set the error flag so the model knows it did not work.

> **Golden Rule**
> 
> Every tool call must get a result in the very next message. Run all the calls even when one of them fails and send the failure as a result.

---

## 4. Edge Cases the Loop Must Handle

These cases are rare in testing and common in production. A solid loop handles each one on purpose.

- **Several tool calls in one reply:** Run them all. They can even run at the same time when they do not depend on each other.
- **A tool that throws an error:** Catch it and send an error result. The model can then explain the problem or try another way.
- **An unknown tool name:** Treat it like a failed tool and say which name was not found.
- **A reply cut off by max_tokens:** Do not show half a sentence as if it were complete. Mark it or ask the model to carry on. If the cut happened inside a tool call the arguments are incomplete. Do not run that call. Send the request again with a higher token limit.
- **Text that comes with tool calls:** Keep it in the history. It is the model thinking aloud and is not the final answer.

---

## 5. Build the Loop in Python

Here is Karthik's dealer agent with a scripted API that behaves like the real one. It refuses a history with an unanswered tool call. The program first runs the old loop and then the fixed one.

### 5.1 The Full Code

```python
import json

STOCK = {"KP-50": 42, "KP-75": 0}
PRICES = {"KP-50": 9400, "KP-75": 12800}
DEALER_DISCOUNT = 0.05


def check_stock(model_no):
    if model_no not in STOCK:
        return {"error": f"Unknown pump model {model_no}"}
    return {"model": model_no, "in_stock": STOCK[model_no]}


def get_price(model_no, quantity):
    price = PRICES[model_no]
    unit = round(price * (1 - DEALER_DISCOUNT)) if quantity >= 10 else price
    return {"model": model_no, "unit_price": unit, "total": unit * quantity}


TOOLS = {"check_stock": check_stock, "get_price": get_price}


class ScriptedAPI:
    def create(self, messages):
        self.check_pairs(messages)
        last = messages[-1]["content"]
        if isinstance(last, str):
            if "catalogue" in last.lower():
                partial = "Here is the full catalogue. KP-50 is a half horse power pump for homes. KP-75 is"
                return {"stop_reason": "max_tokens", "content": [{"type": "text", "text": partial}]}
            return {"stop_reason": "tool_use", "content": [
                {"type": "text", "text": "Let me check stock and price together."},
                {"type": "tool_use", "id": "toolu_01", "name": "check_stock", "input": {"model_no": "KP-50"}},
                {"type": "tool_use", "id": "toolu_02", "name": "get_price", "input": {"model_no": "KP-50", "quantity": 10}},
            ]}
        results = {block["tool_use_id"]: json.loads(block["content"]) for block in last}
        stock, price = results["toolu_01"], results["toolu_02"]
        text = (f"{stock['in_stock']} units of KP-50 are in stock. For 10 units the dealer price is "
                f"₹{price['unit_price']} each and ₹{price['total']} in total.")
        return {"stop_reason": "end_turn", "content": [{"type": "text", "text": text}]}

    def check_pairs(self, messages):
        for i in range(len(messages) - 1):
            if messages[i]["role"] != "assistant":
                continue
            asked = [b["id"] for b in messages[i]["content"] if b["type"] == "tool_use"]
            answered = [b.get("tool_use_id") for b in messages[i + 1]["content"]]
            missing = [call_id for call_id in asked if call_id not in answered]
            if missing:
                raise ValueError(f"API error 400: tool_use {missing} has no tool_result in the next message")


def text_of(response):
    return "".join(b["text"] for b in response["content"] if b["type"] == "text")


def run_tool(block):
    try:
        output = TOOLS[block["name"]](**block["input"])
    except Exception as error:
        output = {"error": f"{type(error).__name__}: {error}"}
    return {"type": "tool_result", "tool_use_id": block["id"], "content": json.dumps(output), "is_error": "error" in output}


def naive_loop(api, question, max_steps=5):
    messages = [{"role": "user", "content": question}]
    for _ in range(max_steps):
        response = api.create(messages)
        messages.append({"role": "assistant", "content": response["content"]})
        calls = [b for b in response["content"] if b["type"] == "tool_use"]
        if not calls:
            return text_of(response)
        messages.append({"role": "user", "content": [run_tool(calls[0])]})
    return "Step limit reached."


def agent_loop(api, question, max_steps=5):
    messages = [{"role": "user", "content": question}]
    for step in range(1, max_steps + 1):
        response = api.create(messages)
        messages.append({"role": "assistant", "content": response["content"]})
        reason = response["stop_reason"]
        if reason == "end_turn":
            return text_of(response), messages
        if reason == "max_tokens":
            return text_of(response) + " [cut off at the token limit]", messages
        if reason == "tool_use":
            calls = [b for b in response["content"] if b["type"] == "tool_use"]
            print(f"  step {step}: running {len(calls)} tool calls: {' and '.join(c['name'] for c in calls)}")
            messages.append({"role": "user", "content": [run_tool(call) for call in calls]})
            continue
        return f"Stopped for an unexpected reason: {reason}", messages
    return "Step limit reached.", messages


def describe(message):
    content = message["content"]
    if isinstance(content, str):
        return f"{message['role']:9} text"
    parts = []
    for block in content:
        if block["type"] == "text":
            parts.append("text")
        elif block["type"] == "tool_use":
            parts.append(f"tool_use {block['id']} {block['name']}")
        else:
            parts.append(f"tool_result {block['tool_use_id']}")
    return f"{message['role']:9} " + " + ".join(parts)


if __name__ == "__main__":
    api = ScriptedAPI()
    question = "Need 10 KP-50 pumps. What is the stock and the dealer price?"

    print("Naive loop that runs only the first tool call:")
    try:
        print("Agent:", naive_loop(api, question))
    except ValueError as error:
        print(" ", error)

    print()
    print("Full loop:")
    answer, messages = agent_loop(api, question)
    print("Agent:", answer)
    print("History:")
    for message in messages:
        print(" ", describe(message))

    print()
    print("A reply that hits the token limit:")
    answer, _ = agent_loop(api, "Send me the full catalogue with every detail")
    print("Agent:", answer)
```

### 5.2 What You Will See

Save the file as `dealer_loop.py` and run `python dealer_loop.py`.

```text
Naive loop that runs only the first tool call:
  API error 400: tool_use ['toolu_02'] has no tool_result in the next message

Full loop:
  step 1: running 2 tool calls: check_stock and get_price
Agent: 42 units of KP-50 are in stock. For 10 units the dealer price is ₹8930 each and ₹89300 in total.
History:
  user      text
  assistant text + tool_use toolu_01 check_stock + tool_use toolu_02 get_price
  user      tool_result toolu_01 + tool_result toolu_02
  assistant text

A reply that hits the token limit:
Agent: Here is the full catalogue. KP-50 is a half horse power pump for homes. KP-75 is [cut off at the token limit]
```

### 5.3 How the Code Works

1. **ScriptedAPI.** Plays the model API. Its `check_pairs` method rejects any history where a tool call has no matching result just as a real API would.
2. **run_tool.** Runs one tool and always returns a tool result block. Errors are caught and marked with `is_error`.
3. **naive_loop.** The old loop. It runs just one tool call so the second call is left without a result.
4. **agent_loop.** The fixed loop. It checks the stop reason and runs every tool call and sends every result back together.
5. **describe.** Prints each message in the history so you can see the four messages and their blocks.

### 5.4 Try These Changes Yourself

1. Ask about KP-99 which does not exist. The stock tool returns an error and the result is marked with `is_error`.
2. Change the scripted API to ask for three tools at the same time. The fixed loop needs no changes.
3. Change the max_tokens branch so it asks the model to continue and joins the two parts.

---

## 6. Common Mistakes

Loop mistakes are easy to make and hard to spot until a real user hits them.

### 6.1 Mistakes Teams Make

- Running one tool call from a reply and ignoring the rest.
- Sending each tool result in its own message instead of all together.
- Dropping the assistant reply from the history and keeping only the results.
- Letting a tool exception escape the loop instead of sending an error result.
- Showing a half finished reply as if it were complete.

> **Golden Rule**
> 
> Test your loop with a reply that has two tool calls and a tool that fails. If both cases work the loop is in good shape.

---

## 7. Interview Questions

Loop questions are common in agent engineering interviews because they show whether you have built one for real.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the loop look at once the model replies? | The stop reason. It decides whether to return the answer or run tools or handle a cut off reply. |
| What if the model wants two tools in the same reply? | Run both and send both results in one user message with matching IDs. |
| How should a failed tool be reported? | As a normal tool result marked as an error so the model can react. |
| What does max_tokens as a stop reason mean? | The reply was cut off at the length limit and is not complete. |
| Why keep the assistant text that comes with tool calls? | It is part of the reply and the history must stay exactly as the model sent it. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Check the stop reason after each model call.
- Run every tool call in a reply and not just the first.
- Send all results in one user message with matching IDs.
- Failed tools still get a result marked as an error.
- Mark replies that stop at the token limit.
- Keep the assistant reply in the history exactly as it came.

### 8.2 What Comes Next

The loop runs tools but it never checks whether an action really worked. In the next lesson **Observe Decide Act and Evaluate** you will add a step that checks each result against the goal.

