# Tool Use

*AI Engineer › Prompting & APIs › Anthropic APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tool-use

The previous lesson covered streaming receiving a response as it is generated. This lesson covers tool use letting Claude request that a real action be taken rather than only describing one in text.

![A user question needing an external action Claude deciding to call a defined tool and the tool result returned to Claude to finish the answer](../images/tool-use/1785912245081-662874440.png)

*This is exactly what tool use provides: letting Claude request a real action and use its result to finish an answer.*

---

## 1. Introduction

### 1.1 What is it?

Tool use lets you describe a set of tools to Claude. A tool is a function in your own code such as get_order_status or search_flights. Claude cannot run that function itself. Instead it replies with a structured request that says which tool to run and with what inputs. Your application runs the function and sends the result back. Claude then uses that result to write its final answer.

### 1.2 Why does it exist?

A language model only knows what was in its training data and what is in the current prompt. It cannot see today's order status or your database. It also makes mistakes in long arithmetic. Tool use exists so the model can ask your code to do these things and then reason over a real answer instead of a guess.

### 1.3 Why should you learn it?

Almost every serious Claude application uses tool use. Support bots look up orders. Coding assistants read files and run tests. Agents chain many tool calls to finish a task. The earlier lessons on function calling explained the idea in general. This lesson shows the exact message shapes that the Anthropic Messages API uses so you can build a working tool loop yourself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An assistant who says "let me check the calendar" and then actually looks it up rather than guessing is doing what tool use lets Claude do: requesting a real action instead of guessing an answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a support assistant needed Claude to check real order status rather than guessing. Defining an order-lookup tool and letting Claude call it through tool use solved this reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Messages API covered earlier in this module structures conversation. Tool use extends that conversation with the ability for Claude to request a real action mid-conversation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool definition | A name plus description plus input_schema (a JSON Schema object) passed in the tools parameter |
| tool_use block | A content block in Claude's reply with an id and name and input that asks your code to run a tool |
| stop_reason tool_use | The value of response.stop_reason when Claude has stopped to wait for tool results |
| tool_result block | A content block you send back in a user message with the matching tool_use_id and the output |
| tool_choice | Controls whether Claude may call tools: auto (default) or any or a specific tool or none |
| is_error | A flag on tool_result that tells Claude the tool failed so it can retry or explain |

### 3.2 Fundamental principles

A text only reply can only describe what Claude would do. With tool use Claude actually requests a real action. The key principle is that Claude never executes your client tools. It only decides when a tool is needed and fills in the inputs. Your code stays in control of what really runs. That is also why you must validate every input before acting on it.

![Text-only reply having Claude only describe what it would do compared with tool use letting Claude actually request a real action be taken](../images/tool-use/1785912247066-255903525.png)

*This comparison shows exactly what makes tool use powerful: it moves Claude from describing an action to genuinely requesting one.*

### 3.3 Important components

- A tool definition: the name and a clear description and an input_schema that lists properties and required fields.
- A tool_use block: Claude's structured request with a unique id such as toolu_01A... and an input dictionary that follows your schema.
- A tool_result block: your reply placed inside the next user message. Its tool_use_id must match the id of the request.
- The conversation history: the assistant message that holds the tool_use block must be sent back unchanged before your tool_result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define available tools with a name and input schema.
> - Send the tools and message list to Claude.
> - Claude decides whether a tool call is needed.
> - The application runs the requested tool and returns the result.
> - Claude uses the result to produce a final answer.

### 4.2 Internal processing

Under the hood the tool definitions are added to the prompt that Claude sees. When Claude decides a tool is needed it emits a tool_use block and the API ends the response with stop_reason set to tool_use. Nothing else happens on Anthropic's side. Your code reads the block and runs the function. Then it appends two messages to the history. The first is the assistant message exactly as returned. The second is a user message whose content is a list of tool_result blocks. You call the API again with the longer history. Claude may ask for more tools or may finish with stop_reason end_turn.

Claude can also request several tools in one reply. For example it can ask for the status of two orders at once. In that case return one tool_result for each tool_use block and put all of them in the same user message.

![Defining available tools sending tools and message list to Claude Claude deciding whether a tool call is needed application running the tool and returning the result Claude using the result to produce a final answer](../images/tool-use/1785912248634-567989048.png)

*This flow is exactly the practical process behind letting Claude take a real action mid-conversation.*

### 4.3 Data flow

Data moves in a fixed loop. Your tool definitions go out with each request. A tool_use block comes back with JSON input. Your function turns that input into output. The output goes back as a tool_result string or a list of content blocks. Claude reads it as part of the conversation and writes the answer the user sees.

![Tool use components including tool definition name description and input schema tool call Claude request to run a specific tool and tool result the output sent back to Claude](../images/tool-use/1785912250257-506652751.png)

*Recognizing these components together is exactly what a developer needs to correctly implement tool use with Claude.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing Claude to take a real action defines tools and sends them alongside the message list. Claude requests a specific tool call when needed and the application executes the tool and returns the result for Claude to finish.

![An application needing Claude to take a real action tools defined and sent alongside the message list Claude requesting a specific tool call when needed application executing the tool and returning the result for Claude to finish](../images/tool-use/1785912251855-74244739.png)

*This end-to-end view is exactly how tool use fits into a real application needing Claude to take genuine actions.*

### 5.2 Component interaction

- The previous lesson on streaming applies here too. When streaming you receive the tool input as input_json_delta events and must join them before parsing.
- Tool calls and tool results travel inside the same messages list you learned in the Messages API lesson. There is no separate endpoint.
- The next lesson covers system prompts. A system prompt is a good place to tell Claude when to prefer one tool over another.

### 5.3 Scalability considerations

Every tool definition costs input tokens on every request. A long list of tools also makes the choice harder. Keep the tool set focused on what the current task needs. For very large tool sets load only the relevant tools for each request or group related actions behind one well described tool.

### 5.4 Where it fits in production

Production applications use tool use to look up live data such as order or account status. They use it for exact calculations and for actions in other systems such as creating a ticket or sending an email. Write actions like refunds or deletions should go through an extra check such as a confirmation step or an approval rule in your code.

---

## 6. Examples

### 6.1 Beginner example

Define an EMI calculator tool and ask a loan question. Claude will not do the maths itself. It replies with a tool_use block that holds the inputs it extracted from the question.

```python
import anthropic

client = anthropic.Anthropic()

calculator_tool = {
    "name": "calculate_emi",
    "description": "Calculate the monthly EMI for a loan given principal in rupees, yearly interest rate in percent and tenure in months.",
    "input_schema": {
        "type": "object",
        "properties": {
            "principal": {"type": "number"},
            "annual_rate": {"type": "number"},
            "months": {"type": "integer"},
        },
        "required": ["principal", "annual_rate", "months"],
    },
}

response = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=512,
    tools=[calculator_tool],
    messages=[{"role": "user", "content": "What is the EMI on a 5 lakh loan at 10.5% for 36 months?"}],
)

print(response.stop_reason)
for block in response.content:
    if block.type == "tool_use":
        print(block.id, block.name, block.input)

```

This needs an API key so the output depends on the model. A typical run prints tool_use followed by an id and calculate_emi and an input such as principal 500000 and annual_rate 10.5 and months 36. Your code then runs the real formula. The part below runs offline and builds the tool_result you would send back.

```python
import json


def calculate_emi(principal: float, annual_rate: float, months: int) -> float:
    r = annual_rate / 12 / 100
    return round(principal * r * (1 + r) ** months / ((1 + r) ** months - 1), 2)


tool_input = {"principal": 500000, "annual_rate": 10.5, "months": 36}
emi = calculate_emi(**tool_input)

tool_result = {
    "type": "tool_result",
    "tool_use_id": "toolu_01A09q90qw90lq917835lq9",
    "content": json.dumps({"emi": emi}),
}
print(tool_result)

```

Running it prints:

```text
{'type': 'tool_result', 'tool_use_id': 'toolu_01A09q90qw90lq917835lq9', 'content': '{"emi": 16251.22}'}
```

### 6.2 Intermediate example

Define an order lookup tool and write the full loop. The loop keeps calling the API while stop_reason is tool_use. It runs each requested tool and sends the results back. It stops when Claude gives a normal answer. Section 7 shows this complete loop.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A travel assistant defines a flight-search tool. When a customer asks about available flights Claude calls the tool receives real results and summarizes them clearly for the customer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete tool loop with the official anthropic Python SDK. It needs the ANTHROPIC_API_KEY environment variable. The order data is a dictionary so you can try it without a real database.

```python
import json
import anthropic

client = anthropic.Anthropic()
MODEL = "claude-sonnet-4-5"

ORDERS = {
    "ORD-4821": {"status": "shipped", "courier": "Delhivery", "eta": "2026-12-03"},
    "ORD-5170": {"status": "packed", "courier": None, "eta": "2026-12-05"},
}

tools = [
    {
        "name": "get_order_status",
        "description": (
            "Look up the live status of a customer order. "
            "Use this whenever the user asks where an order is or when it will arrive. "
            "Order IDs look like ORD-1234."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "order_id": {"type": "string", "description": "The order ID, for example ORD-4821"}
            },
            "required": ["order_id"],
        },
    }
]


def get_order_status(order_id: str) -> dict:
    order = ORDERS.get(order_id)
    if order is None:
        raise ValueError(f"No order found with ID {order_id}")
    return {"order_id": order_id, **order}


TOOL_FUNCTIONS = {"get_order_status": get_order_status}


def run_tool(name: str, tool_input: dict) -> tuple[str, bool]:
    try:
        result = TOOL_FUNCTIONS[name](**tool_input)
        return json.dumps(result), False
    except Exception as exc:
        return f"Error: {exc}", True


def chat(user_text: str) -> str:
    messages = [{"role": "user", "content": user_text}]
    while True:
        response = client.messages.create(
            model=MODEL,
            max_tokens=1024,
            tools=tools,
            messages=messages,
        )
        if response.stop_reason != "tool_use":
            return "".join(block.text for block in response.content if block.type == "text")

        messages.append({"role": "assistant", "content": response.content})
        tool_results = []
        for block in response.content:
            if block.type == "tool_use":
                output, is_error = run_tool(block.name, block.input)
                tool_results.append(
                    {
                        "type": "tool_result",
                        "tool_use_id": block.id,
                        "content": output,
                        "is_error": is_error,
                    }
                )
        messages.append({"role": "user", "content": tool_results})


if __name__ == "__main__":
    print(chat("Where is my order ORD-4821?"))

```

### 7.2 Code explanation

- tools is a list of plain dictionaries. Each has name and description and input_schema. The required list tells Claude which fields it must fill.
- chat starts with one user message and calls client.messages.create in a loop.
- If stop_reason is not tool_use the loop joins the text blocks and returns the final answer.
- Otherwise the assistant message is appended exactly as returned. Each tool_use block is run through run_tool.
- run_tool catches errors and returns is_error True so Claude can tell the user the order was not found instead of crashing your app.
- All tool_result blocks go back together in one user message. Each one carries the tool_use_id of its request.

### 7.3 Best coding practices

- Write a clear specific tool description. Say what the tool does and when to use it and what the inputs look like. Claude relies on this text to decide.
- Mark required fields in input_schema and validate inputs in your own code anyway.
- Always send back a tool_result for every tool_use block even when the tool fails. Use is_error True for failures.
- Put a limit on the number of loop iterations in production so a confused model cannot call tools forever.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official anthropic SDK for Python and TypeScript. It has typed content blocks such as ToolUseBlock and helpers for streaming tool input.
- Pydantic for building input schemas from Python classes and for validating tool input before you run anything.
- The Model Context Protocol (MCP) SDK. MCP is an open standard from Anthropic for exposing tools from a separate server so many apps can reuse them.

### 8.2 Frameworks

Agent frameworks such as LangChain and LangGraph wrap this same loop. They turn your Python functions into tool definitions and run the call and result cycle for you. Learning the raw loop first makes those frameworks much easier to debug.

### 8.3 Tools

Anthropic also offers server tools that run on Anthropic's side such as web search and code execution. You enable them in the tools list and do not write a tool_result for them yourself. Client tools are the ones you define and run in your own code.

### 8.4 When to use each

Use client tools when Claude needs your private data or needs to act in your systems. Use server tools when a ready made capability such as web search is enough. Use plain text replies with no tools when the answer only needs reasoning over the prompt.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tool use lets Claude take real actions going beyond generating text alone.
- It grounds Claude's answers in real current data rather than guesses.

### 9.2 Drawbacks

- Defining too many or poorly described tools can lead Claude to choose the wrong one.
- Every tool call adds a full API round trip. A task with three tool calls makes four requests in total.
- Tool definitions and tool results add input tokens to every request in the loop.

### 9.3 Trade-offs

Tool use trades some added latency and complexity for genuinely grounded action-capable responses.

### 9.4 Common mistakes

- Writing a vague tool description making it hard for Claude to decide when to use the tool.
- Not validating tool inputs before running the actual tool logic.
- Dropping the assistant message with the tool_use block from history. The API then rejects the tool_result because it has no matching request.
- Using a wrong or made up tool_use_id in the tool_result.
- Sending tool results as separate user messages instead of one user message with several tool_result blocks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes clear specific tool descriptions and keeps the available tool set focused on what is actually needed.

### 10.2 Optimization techniques

Group closely related tool functionality into a single well described tool rather than many overlapping narrow tools. Use tool_choice with type any when the user's request always needs some tool. Use type tool with a name when you want Claude to fill one schema every time. This is a simple way to get structured JSON output.

### 10.3 Performance recommendations

Return concise structured tool results avoiding unnecessary data that would only add to Claude's next processing step.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's own products are built on tool use. Claude Code works by calling tools that read files and edit them and run shell commands. The web search feature in Claude apps is exposed to developers as a server tool in the Messages API.

### 11.2 Model Context Protocol

Anthropic released the Model Context Protocol in November 2024 as an open standard for sharing tools. Many companies now publish MCP servers for their products. An MCP client turns those server tools into normal tool definitions for Claude.

### 11.3 Customer support

Support assistants commonly expose tools such as order lookup and ticket creation and refund requests. Read tools run directly while write tools usually need a human or rule based approval.

### 11.4 Internal knowledge assistants

Teams build assistants that search internal documents or query a database through a read only tool. Claude then answers with the retrieved facts instead of guessing.

### 11.5 Coding assistants

Coding assistants give the model tools to search code and run tests and open pull requests. Each action goes through the same tool_use and tool_result loop shown in this lesson.

### 11.6 Production architecture

A typical production architecture defines a focused tool set. It runs tool calls in a sandbox or behind permission checks. It logs every call and returns small validated results for Claude to finish the answer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small support bot with two tools: get_order_status and cancel_order. Run it in a terminal loop where you type questions and the bot answers using the tools.

### 12.2 Step-by-step implementation

1. Write both tool definitions with clear descriptions and required fields.
2. Write the Python functions behind them using a dictionary as a fake database.
3. Reuse the loop from section 7 and add a maximum of five iterations.
4. Make cancel_order refuse orders that are already shipped and return is_error True with a clear message.
5. Test with a question that needs two orders at once and confirm both tool_result blocks go back in one user message.

### 12.3 Production-ready approach

A production-ready approach validates tool inputs handles tool execution errors gracefully and keeps the tool set focused and well-described.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is Claude calling the wrong tool because two tool descriptions overlap too closely in purpose. Another is an API error that says a tool_use id has no matching tool_result. That happens when the assistant message is not appended or when one of several parallel calls is skipped.

### 13.2 Debugging techniques

When Claude calls an unexpected tool review the tool descriptions for overlap or ambiguity that could confuse the choice.

### 13.3 Monitoring

Monitor which tools are called most often and how frequently tool execution fails especially after adding a new tool.

### 13.4 Logging

Log every tool call and its result supporting debugging of unexpected final answers.

### 13.5 Security

Validate and sanitize tool inputs before executing real actions since a tool call is still effectively user-influenced input.

### 13.6 Cost optimization

Keep tool results concise since a larger tool result adds to the context Claude must process on its next turn.

---

## 14. Summary

### 14.1 Key takeaways

- Tool use lets Claude request a real action instead of only describing it in text. Your code always runs the tool.
- A response with stop_reason tool_use contains tool_use blocks. You answer with tool_result blocks that carry the same ids.
- The loop repeats until Claude returns a normal answer.
- Clear focused tool descriptions are essential for reliable tool selection.

### 14.2 Important points to remember

- Write specific non-overlapping tool descriptions.
- Validate tool inputs before executing real tool logic.
- The next lesson covers system prompts setting overall instructions for Claude.

### 14.3 Quick revision

Define tools with a name and description and input_schema. Call the API. When stop_reason is tool_use run each requested tool and send the results back in one user message with matching tool_use_id values. Repeat until Claude answers. The next lesson covers system prompts which set overall instructions for Claude.

