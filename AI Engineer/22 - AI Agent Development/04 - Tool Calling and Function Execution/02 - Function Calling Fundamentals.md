# Function Calling Fundamentals

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-function-calling-fundamentals

Function calling is the feature that lets a model ask for a tool in a clean and reliable way. Instead of writing a sentence about the tool the model returns a structured block with the tool name and a JSON object of inputs. Your code reads that block and runs the function. Every modern model API offers this feature and every serious agent depends on it.

![Five steps of function calling. Send tools and messages. The model returns tool_use with JSON. Your code runs the function. Send back tool_result. The model writes the answer](../images/aad-function-calling-fundamentals/overview.png)

*Five steps in every function call. The model asks and your code acts.*

This lesson walks through those five steps and shows how to force a tool when you need structured data.

---

## 1. Understanding Function Calling

Function calling is a contract between your code and the model.

### 1.1 What the Model Receives

Along with the messages you send a list of tools. Each tool has a name and a description and an input schema. The model reads these the way a person reads a menu. It now knows which tools exist and what each one needs.

### 1.2 What the Model Sends Back

When the model wants a tool its reply contains a special block of type tool_use. The block has an ID and the tool name and an input object that follows the schema. The stop reason is tool_use. Your code runs the function and replies with a tool_result block that carries the same ID so the model knows which request the result belongs to. Your code never has to guess what the model meant.

This lesson uses the Anthropic names. OpenAI follows the same five steps with different field names. The idea transfers directly.

| Step | Anthropic Messages API | OpenAI Responses API |
|---|---|---|
| Tool list in the request | tools with input_schema | tools with type function and parameters |
| Model asks for a tool | content block of type tool_use with id and name and input | output item of type function_call with call_id and name and arguments |
| Shape of the inputs | input is already a JSON object | arguments is a JSON string that you parse with json.loads |
| Sending the result back | tool_result block with tool_use_id | function_call_output item with call_id |

> 💡 **Think of It Like This**
> 
> Think of a busy seafood restaurant in Kochi. In the old days a waiter shouted orders across the room. Sometimes the cook heard karimeen when the guest asked for prawns. Sometimes a joke at a table was taken as an order.
> 
> Then the restaurant started using printed order slips with fixed boxes. Table number. Dish. Quantity. A slip is either filled in or it is not. Nobody cooks from a joke any more.
> 
> **Shouted orders are tool calls written in plain text. The printed slip with fixed boxes is a structured tool use block with a JSON input.**

---

## 2. A Real Story: The Spice Orders From Text

Early agent builders often pulled tool calls from the model's text with patterns. This story shows why that breaks.

### 2.1 The Setup

Divya works for a spice exporter in Kochi. Buyers in Europe and the Gulf email orders for cardamom and pepper and clove. Her first agent asked the model to write a line such as CALL create_order(cardamom, 50kg) and a regular expression picked it up.

### 2.2 What Went Wrong

The model did not always follow the exact format. Sometimes it wrote I will call create_order for 50 kg of cardamom and the order was missed. Two word spices such as black pepper broke the pattern. Worst of all a note that said do not CALL create_order until the buyer confirms was read as a real order.

### 2.3 Native Function Calling

Divya switched to the API's built in function calling. Orders now arrive as tool use blocks with clean JSON. A reply without one means no order. For emails she forces a record_order tool so the model must return the order in a fixed shape.

![Comparison of parsing CALL lines from text which missed orders and broke on black pepper and placed an order from a do not note against native function calling where every order arrives as clean JSON](../images/aad-function-calling-fundamentals/calling-compare.png)

*The model already knew how to ask. Reading its structured request removed the guesswork.*

> 💡 **Step by Step**
> 
> - Divya's code sends the buyer's message along with the create_order tool and its schema.
> - The model replies with a create_order request whose input is spice black pepper and kg 120.
> - Her code reads the input directly as a Python dictionary. No pattern matching is needed.
> - It places the order and sends back a tool result with the order number.
> - When a message says to wait for the buyer the model replies with text only.
> - Without a tool request nothing is ordered.

---

## 3. Controlling Tool Use With tool_choice

By default the model decides whether to use a tool. The tool_choice setting lets your code change that.

![Four tool_choice options. auto lets the model decide. any means it must use some tool. A tool by name means it must use that tool. none means no tools at all](../images/aad-function-calling-fundamentals/tool-choice.png)

*Four settings. Forcing a named tool is the most powerful and is shown in red.*

| Setting | What It Means | Good For | OpenAI Name |
|---|---|---|---|
| auto | The model decides whether to call a tool | Normal agent turns | auto |
| any | The model must call one of the tools | Steps where an action is required | required |
| tool by name | The model must call this exact tool | Pulling structured data out of text | named function |
| none | The model must reply in text only | A final summary with no actions | none |

> **Check Your Model**
> 
> Not every model accepts a forced tool. The newest Claude models such as Claude Opus 5.5 and Claude Sonnet 5.5 return an error for `any` and for a named tool. On those models leave tool_choice on auto and name the tool in your instruction and set `strict: true` on the tool so its input always matches the schema. For pure extraction you can also use the structured output setting which returns JSON in your schema without any tool. Always check your provider's docs for the model you use.

> **Golden Rule**
> 
> Use auto for normal turns. Force a tool only when your code truly needs it because a forced tool will be called even when it does not fit.

---

## 4. Forcing a Tool for Structured Data

Function calling is also the most reliable way to get structured data out of messy text. You define a tool whose input schema is exactly the shape you want. Then you force the model to call it.

- **Define the shape as a tool:** record_order has buyer and spice and kg and port with clear types.
- **Force that tool:** Set tool_choice to that tool by name so the model must fill it in. On models that reject forced tools use auto with a clear instruction and strict mode instead.
- **Read the input as your data:** The tool use input is the structured record. You may never run a real function at all.
- **Still check it:** The schema guides the model but your code should still validate the values. The code below checks the spice and the weight before trusting the order.

---

## 5. Compare Both Approaches in Python

Here is Divya's code. It runs four model replies through the old text parser and the same four through the structured reader. It then builds a forced extraction request for a buyer's email.

### 5.1 The Full Code

```python
import json
import re

PATTERN = re.compile(r"CALL create_order\((\w+), (\d+)kg\)")

TEXT_REPLIES = [
    "CALL create_order(cardamom, 50kg)",
    "Sure. I will call create_order for 50 kg of cardamom.",
    "CALL create_order(black pepper, 120kg)",
    "Note: do not CALL create_order(cardamom, 50kg) until the buyer confirms the price.",
]

STRUCTURED_REPLIES = [
    {"stop_reason": "tool_use", "content": [{"type": "tool_use", "id": "toolu_01", "name": "create_order", "input": {"spice": "cardamom", "kg": 50}}]},
    {"stop_reason": "tool_use", "content": [{"type": "text", "text": "I will place it now."}, {"type": "tool_use", "id": "toolu_02", "name": "create_order", "input": {"spice": "cardamom", "kg": 50}}]},
    {"stop_reason": "tool_use", "content": [{"type": "tool_use", "id": "toolu_03", "name": "create_order", "input": {"spice": "black pepper", "kg": 120}}]},
    {"stop_reason": "end_turn", "content": [{"type": "text", "text": "I will wait until the buyer confirms the price."}]},
]

RECORD_ORDER = {
    "name": "record_order",
    "description": "Record the order found in a buyer's email.",
    "input_schema": {
        "type": "object",
        "properties": {
            "buyer": {"type": "string"},
            "spice": {"type": "string", "enum": ["cardamom", "black pepper", "clove", "nutmeg"]},
            "kg": {"type": "integer"},
            "port": {"type": "string"},
        },
        "required": ["buyer", "spice", "kg", "port"],
        "additionalProperties": False,
    },
}


def parse_text(reply):
    match = PATTERN.search(reply)
    return {"spice": match.group(1), "kg": int(match.group(2))} if match else None


def parse_structured(reply):
    calls = [block for block in reply["content"] if block["type"] == "tool_use"]
    return [(call["name"], call["input"]) for call in calls]


def extraction_request(email):
    return {
        "model": "claude-haiku-4-5",
        "max_tokens": 400,
        "tools": [RECORD_ORDER],
        "tool_choice": {"type": "tool", "name": "record_order"},
        "messages": [{"role": "user", "content": f"Extract the order from this email.\n\n{email}"}],
    }


if __name__ == "__main__":
    print("Parsing tool calls out of plain text:")
    for reply in TEXT_REPLIES:
        print(f"  {reply[:58]:58} -> {parse_text(reply)}")

    print()
    print("Reading structured tool_use blocks:")
    for reply in STRUCTURED_REPLIES:
        print(f"  stop_reason {reply['stop_reason']:9} -> {parse_structured(reply) or 'no tool call'}")

    print()
    email = "Hello team. Please ship 80 kg of clove to Rotterdam port for Van Dijk Foods. Regards Pieter"
    request = extraction_request(email)
    print("Forced extraction request:")
    print("  tool_choice:", json.dumps(request["tool_choice"]))
    scripted_reply = {"stop_reason": "tool_use", "content": [{"type": "tool_use", "id": "toolu_09", "name": "record_order",
                      "input": {"buyer": "Van Dijk Foods", "spice": "clove", "kg": 80, "port": "Rotterdam"}}]}
    name, order = parse_structured(scripted_reply)[0]
    print("  structured order:", order)
    problems = []
    if order["spice"] not in RECORD_ORDER["input_schema"]["properties"]["spice"]["enum"]:
        problems.append("unknown spice")
    if order["kg"] <= 0:
        problems.append("kg must be positive")
    print("  checks:", problems or "passed")
```

### 5.2 What You Will See

Save the file as `spice_calls.py` and run `python spice_calls.py`.

```text
Parsing tool calls out of plain text:
  CALL create_order(cardamom, 50kg)                          -> {'spice': 'cardamom', 'kg': 50}
  Sure. I will call create_order for 50 kg of cardamom.      -> None
  CALL create_order(black pepper, 120kg)                     -> None
  Note: do not CALL create_order(cardamom, 50kg) until the b -> {'spice': 'cardamom', 'kg': 50}

Reading structured tool_use blocks:
  stop_reason tool_use  -> [('create_order', {'spice': 'cardamom', 'kg': 50})]
  stop_reason tool_use  -> [('create_order', {'spice': 'cardamom', 'kg': 50})]
  stop_reason tool_use  -> [('create_order', {'spice': 'black pepper', 'kg': 120})]
  stop_reason end_turn  -> no tool call

Forced extraction request:
  tool_choice: {"type": "tool", "name": "record_order"}
  structured order: {'buyer': 'Van Dijk Foods', 'spice': 'clove', 'kg': 80, 'port': 'Rotterdam'}
  checks: passed
```

### 5.3 How the Code Works

1. **parse_text.** The old way. A regular expression looks for a CALL line and misses or misreads three of the four replies.
2. **parse_structured.** The new way. It reads tool use blocks and returns the tool name and input as they are.
3. **The fourth reply.** In the structured version it has no tool use block so nothing is ordered.
4. **RECORD_ORDER.** A tool whose schema is the order shape including an enum of allowed spices.
5. **extraction_request.** Builds a request that forces record_order through tool_choice. It uses Claude Haiku 4.5 which accepts a forced tool. `additionalProperties` set to False stops the model from adding fields you did not ask for.
6. **The checks.** The last lines validate the extracted order against the enum and a simple business rule before it is used.

### 5.4 Try These Changes Yourself

1. Add a fifth text reply that writes the order in capital letters and see the regex miss it.
2. Change the scripted reply to a spice outside the enum such as saffron or to a kg of 0 and watch the checks catch it.
3. Change tool_choice to auto and think about when the model might skip the tool.

---

## 6. Common Mistakes

Function calling is simple once understood. These mistakes come from old habits.

### 6.1 Mistakes Teams Make

- Asking the model to write tool calls as text and parsing them with patterns.
- Assuming the model runs the function itself.
- Forcing a tool on every turn so the model can never just reply.
- Trusting the tool input without checking it against the schema and business rules.
- Ignoring the stop reason and treating every reply as final text.

> **Golden Rule**
> 
> Never parse tool calls out of free text. Use the API's function calling so every request arrives as structured JSON.

---

## 7. Interview Questions

Function calling is the base of every agent interview question about tools.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the model return when it wants a tool? | A tool_use block carrying an ID and the tool name and a JSON input. |
| Who runs the function? | Your code. The model only asks for it. |
| What does tool_choice control? | Whether the model may or must call a tool and which one. |
| How can function calling extract structured data? | Define a tool with the wanted shape and force the model to call it. |
| Why not parse tool calls from text? | Wording varies and patterns break or misfire on harmless sentences. |
| How does the model match a result to its request? | The tool result carries the same ID as the tool use block. In OpenAI it is the call_id. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Function calling has five steps from sending tools to the final answer.
- The model returns a tool use block with JSON input.
- Your code runs the function and sends back a tool result.
- tool_choice can be auto or any or a named tool or none.
- Forcing a named tool is a reliable way to extract structured data.
- Always read tool requests from structured blocks.

### 8.2 What Comes Next

Function calling is only as good as the schema you give the model. In the next lesson **Defining Tool Schemas** you will write schemas that guide the model to send correct inputs.

