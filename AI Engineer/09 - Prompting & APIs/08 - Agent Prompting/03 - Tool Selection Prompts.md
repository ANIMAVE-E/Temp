# Tool Selection Prompts

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tool-selection-prompts

The previous lesson covered reflection prompts checking progress mid-task. This lesson covers tool selection prompts addressing a related but distinct question: when an agent has several tools available how does it reliably choose the right one for a given step?

![A step needing real-world action given the model choosing the right tool from several options resulting in the correct tool called for the specific need](../images/tool-selection-prompts/1785884362454-468306036.png)

*This is exactly what tool selection prompts solve: helping a model choose the right tool from several options for the specific need at hand.*

---

## 1. Introduction

### 1.1 What is it?

Tool selection prompts are the instructions and tool descriptions that help a model pick the right tool from several options for a given step. With modern function calling APIs the model makes this choice itself. So the tool names and descriptions and parameter schemas you send are the selection prompt.

A tool here is a function your code exposes to the model such as order_lookup or web_search. The model does not run it. It returns the tool name and arguments and your code runs the function.

### 1.2 Why does it exist?

Real agents often get five to fifty tools. Many of them sound similar. "Search orders" and "search help articles" and "search the web" all contain the word search. If the descriptions do not say clearly when each tool applies the model guesses. A wrong guess wastes a call or returns wrong data or in the worst case triggers an action the user never asked for.

### 1.3 Why should you learn it?

Most agent failures in production are not reasoning failures. They are wrong tool choices and wrong arguments. Writing tool descriptions well is one of the highest value skills for an agent builder because the model reads them on every single request.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled tradesperson with a full toolbox picks the specific tool suited to each task not the same wrench for every job. Tool selection prompts help a model make that same deliberate situation-appropriate choice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support agent had order_lookup and kb_search tools. Users asking "Can I return order OD8812?" often got a generic returns policy from kb_search because the word return matched that description. The team rewrote the descriptions to say when to use each tool and when not to. They also added an instruction to check the order first when an id is given. The agent then looked up the order date and gave an answer specific to that order.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Function calling and tool calling in Module 4 showed how a model returns a structured tool call. This lesson is about the earlier decision of which tool to call. It also covers how to write the tool list so that decision is reliable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool selection | Choosing the most appropriate tool from several available options |
| Tool description | Text explaining what a tool does and when to use it and when not to |
| Parameter schema | The JSON Schema for a tool's arguments with its own field descriptions |
| tool_choice | An API setting that lets the model decide or forces a specific tool or no tool |
| Tool ambiguity | A situation where multiple tools could plausibly apply to a step |
| Tool shortlisting | Filtering a large tool set down to the few relevant tools before the model chooses |

### 3.2 Fundamental principles

Fixed tool use always calls the same tool regardless of fit. Tool selection prompting lets the model choose the right tool for each situation. The model can only be as precise as the descriptions it reads. Treat each description like documentation for a new teammate. Say what the tool does and what input it needs and when to use it. Also say when not to use it and which other tool to use instead.

![Fixed tool use always calling the same tool regardless of fit compared with tool selection prompting choosing the right tool for each situation](../images/tool-selection-prompts/1785884364631-750496043.png)

*This comparison shows exactly why deliberate tool selection matters once an agent has more than one tool available to it.*

### 3.3 Important components

- Clear tool names that describe the action such as order_lookup rather than tool1.
- Descriptions that state when to use the tool and when not to.
- Parameter schemas with descriptions and examples for each field.
- System instructions with ordering rules such as "check the order before quoting a policy".
- The tool_choice setting when you need to force or forbid tool use.
- Handling for ambiguous cases such as asking the user a clarifying question.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Describe each available tool clearly.
> - Ask the model to choose the best fit for this step.
> - The model reasons about which tool matches the need.
> - The correct tool is selected and called.

### 4.2 Internal processing

With native function calling the API puts your tool definitions into the model's context in a format the model was trained on. The model then generates either a normal reply or a structured tool call with a name and JSON arguments. The choice is just generation shaped by the words in your descriptions and by the user message. It is not a separate classifier.

This explains two practical rules. Every tool definition costs input tokens on every call. And similar descriptions lead to confused choices. OpenAI's function calling guide suggests keeping the number of functions small and gives fewer than 20 at a time as a rough guide for good accuracy. Anthropic's tool use docs stress detailed descriptions of several sentences for each tool.

![Describing each available tool clearly asking the model to choose the best fit model reasoning about which tool matches the need correct tool selected and called](../images/tool-selection-prompts/1785884366417-79471903.png)

*This flow is exactly the practical process behind reliable tool selection whether the agent has two tools or a dozen.*

### 4.3 Data flow

Data flows from your tool registry into the request as a list of definitions. The model returns a tool call. Your code checks that the name is allowed and that the arguments parse. It then runs the function and sends the result back as a tool output message for the next model turn.

When selecting a tool the model weighs what kind of information or action is needed and which description matches that need best. It also weighs whether several tools are needed one after another.

![Factors a model should weigh when selecting a tool including what kind of information or action is needed that tool description matches best and whether multiple tools might be needed together](../images/tool-selection-prompts/1785884368219-410881607.png)

*Weighing these factors together is exactly what leads to a reliably correct tool selection decision.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent with access to several different tools receives their descriptions in the prompt. The model reasons about the best fit for the current step and the correct tool gets called producing a useful result.

![An agent with access to several different tools tool descriptions provided in the prompt model reasoning about the best fit for the current step correct tool called producing a useful result](../images/tool-selection-prompts/1785884370101-666011553.png)

*This end-to-end view is exactly how tool selection prompting fits into a real agent system with multiple available capabilities.*

### 5.2 Component interaction

- The next lesson covers routing prompts which direct a whole request to the right agent or handler.
- This connects directly to function calling and tool calling in Module 4 which provide the mechanism the chosen tool uses.
- Tools served through MCP servers arrive with their own names and descriptions so the same description rules apply to them.

### 5.3 Scalability considerations

As the number of tools grows two things break. Descriptions start to overlap and the tool list eats context. The usual fix is shortlisting. Retrieve the few tools relevant to this request and send only those. Some APIs now also support loading tool definitions on demand through a tool search step.

### 5.4 Where it fits in production

Production agent systems with several tools rely on well-written tool descriptions and explicit selection reasoning to reliably pick the right one.

---

## 6. Examples

### 6.1 Beginner example

A calculator and a search tool with descriptions that say when not to use each one.

```python
tools = {
    "web_search": "Search the internet for recent news and public facts. Do not use for arithmetic.",
    "calculator": "Evaluate an arithmetic expression exactly. Use for any sum, product or percentage.",
}

tool_list = "\n".join(f"- {name}: {desc}" for name, desc in tools.items())
prompt = (
    f"Available tools:\n{tool_list}\n\n"
    "Step: What is 18 percent GST on 2,450 rupees?\n"
    "Reply with the name of the one tool that fits this step."
)
print(prompt)
```

```text
Available tools:
- web_search: Search the internet for recent news and public facts. Do not use for arithmetic.
- calculator: Evaluate an arithmetic expression exactly. Use for any sum, product or percentage.

Step: What is 18 percent GST on 2,450 rupees?
Reply with the name of the one tool that fits this step.
```

The phrase "Use for any sum, product or percentage" makes calculator the clear choice for a GST question.

### 6.2 Intermediate example

With many tools shortlist first. This simple keyword overlap shows the idea. Production systems usually use embeddings of the tool descriptions instead.

```python
import re

TOOLS = {
    "order_lookup": "find order status delivery tracking by order id",
    "refund_request": "start a refund for a delivered order that is damaged or wrong",
    "kb_search": "search help articles about policies returns warranty",
    "calculator": "arithmetic sum total percentage discount",
    "weather": "current weather forecast for a city",
    "translate": "translate text between languages",
}


STOPWORDS = {"a", "an", "the", "is", "my", "i", "for", "by", "to", "what", "where", "that", "or", "want", "about"}


def words(text):
    return set(re.findall(r"[a-z]+", text.lower())) - STOPWORDS


def shortlist(step, tools, k=3):
    scores = {name: len(words(step) & words(desc)) for name, desc in tools.items()}
    ranked = sorted(scores, key=lambda n: scores[n], reverse=True)
    return [n for n in ranked[:k] if scores[n] > 0]


print(shortlist("Where is my order 8812, what is the delivery status?", TOOLS))
print(shortlist("The phone arrived damaged, I want a refund", TOOLS))
```

```text
['order_lookup', 'refund_request']
['refund_request']
```

Only the relevant tools go to the model so it chooses among two options instead of six.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent has an order lookup tool and a refund tool and a knowledge base search tool. Each description states when to use it and when not to. The refund tool also requires an order id in its schema. The agent stops calling kb_search for order specific questions. It also cannot attempt a refund without first having an order id.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a tool selection setup using the OpenAI Responses API format. The model call itself is not made so the file runs without a key. The model's tool call is simulated with the SDK's own ResponseFunctionToolCall type and dispatched to local functions.

```python
import json
from openai.types.responses import ResponseFunctionToolCall

TOOLS = [
    {
        "type": "function",
        "name": "order_lookup",
        "description": "Get the status and delivery date of ONE existing order. "
                       "Use when the user gives or refers to an order id. "
                       "Do not use for policy questions.",
        "parameters": {
            "type": "object",
            "properties": {"order_id": {"type": "string", "description": "Order id such as 'OD8812'"}},
            "required": ["order_id"],
            "additionalProperties": False,
        },
        "strict": True,
    },
    {
        "type": "function",
        "name": "kb_search",
        "description": "Search help centre articles about general policies such as returns, "
                       "warranty and shipping charges. Do not use to look up a specific order.",
        "parameters": {
            "type": "object",
            "properties": {"query": {"type": "string"}},
            "required": ["query"],
            "additionalProperties": False,
        },
        "strict": True,
    },
]

INSTRUCTIONS = (
    "You are a support agent. Pick a tool only when you need data you do not have. "
    "If the user mentions an order id, check that order before quoting any policy."
)


def build_request(user_message):
    return {
        "model": "gpt-5-mini",
        "instructions": INSTRUCTIONS,
        "input": user_message,
        "tools": TOOLS,
        "tool_choice": "auto",
    }


def order_lookup(order_id):
    return {"order_id": order_id, "status": "out for delivery", "eta": "today 7 PM"}


def kb_search(query):
    return {"article": "Returns are accepted within 7 days of delivery."}


ALLOWED = {"order_lookup": order_lookup, "kb_search": kb_search}


def run_tool_call(call):
    if call.name not in ALLOWED:
        return {"error": f"unknown tool {call.name}"}
    args = json.loads(call.arguments)
    return ALLOWED[call.name](**args)


if __name__ == "__main__":
    request = build_request("Where is my order OD8812?")
    print("tools offered:", [t["name"] for t in request["tools"]])

    simulated = ResponseFunctionToolCall.model_validate({
        "type": "function_call",
        "call_id": "call_1",
        "name": "order_lookup",
        "arguments": '{"order_id": "OD8812"}',
    })
    print("model chose:", simulated.name, simulated.arguments)
    print("tool result:", run_tool_call(simulated))
```

Running it prints:

```text
tools offered: ['order_lookup', 'kb_search']
model chose: order_lookup {"order_id": "OD8812"}
tool result: {'order_id': 'OD8812', 'status': 'out for delivery', 'eta': 'today 7 PM'}
```

### 7.2 Code explanation

- Each entry in TOOLS has a name and a description that says when to use the tool and when not to. Its parameters are a strict JSON Schema.
- INSTRUCTIONS adds an ordering rule that descriptions alone cannot express.
- build_request returns the keyword arguments you would pass to client.responses.create. tool_choice "auto" lets the model decide. "required" forces some tool call and a specific function can also be forced.
- run_tool_call refuses any tool name that is not in ALLOWED and parses the JSON arguments before calling the function.
- The simulated call shows the shape a real response item has. It has a name and an arguments string and a call_id that you return with the tool output.

### 7.3 Best coding practices

- Write clear distinct tool descriptions with a when to use line and a when not to use line.
- Describe every parameter and give an example value.
- Keep the tool list short per request and shortlist when you have many tools.
- Never run a tool name that is not in your allow list.
- Build a test set of user messages with the expected tool and run it whenever descriptions change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI and Anthropic and Google Gemini SDKs all accept tool definitions with a name and description and JSON Schema parameters along with a tool_choice style setting.
- LangChain's @tool decorator builds the name and description and schema from a Python function and its docstring.
- The MCP Python SDK exposes server functions as tools with descriptions that any MCP client can offer to a model.

### 8.2 Frameworks

Agent frameworks such as LangGraph and the OpenAI Agents SDK and CrewAI pass your tool definitions to the model and run the selected tool for you. The quality of selection still depends on the descriptions you write.

### 8.3 Tools

Tool shortlisting can be done with an embedding index over tool descriptions. Tracing tools such as LangSmith or Langfuse show which tool was picked for each request so you can find confusions.

### 8.4 When to use each

Use explicit tool selection prompting whenever an agent has more than one tool available for potentially overlapping situations.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clear tool selection prompting reduces the risk of an agent calling the wrong tool for a given need.
- Requiring explanation makes tool selection decisions reviewable and easier to debug.

### 9.2 Drawbacks

- Overlapping or unclear tool descriptions can still lead to ambiguous or incorrect selection.
- As the number of tools grows describing all of them adds meaningful prompt length.

### 9.3 Trade-offs

Explicit tool selection prompting trades some added prompt length for meaningfully more reliable correct tool use.

### 9.4 Common mistakes

- Writing vague or overlapping tool descriptions that make selection genuinely ambiguous.
- Not asking for reasoning alongside the selection making incorrect choices hard to debug.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes clear distinct tool descriptions and tests selection reliability against a range of realistic sometimes ambiguous scenarios.

### 10.2 Optimization techniques

Filter which tools get presented based on context where possible reducing selection complexity when many tools are available.

### 10.3 Performance recommendations

Track tool selection accuracy over time using misselections as a signal for refining tool descriptions.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's function calling guide advises clear and detailed function names and descriptions. It also advises keeping the number of functions small for better accuracy and offers a tool_choice setting to force or forbid tool use.

### 11.2 Anthropic

Anthropic's tool use documentation recommends detailed descriptions explaining what a tool does and when it should be used. Its engineering post on writing tools for agents recommends clear namespacing and evaluation driven improvement of tool descriptions.

### 11.3 Google

The Gemini API supports function declarations with descriptions and a function calling mode setting that can allow or force or disable function calls.

### 11.4 Model Context Protocol

MCP servers publish each tool with a name and description and input schema. Clients such as Claude Desktop and IDE agents pass these to the model so tool selection depends directly on those descriptions.

### 11.5 Research

Benchmarks such as the Berkeley Function Calling Leaderboard measure how accurately models choose and call functions. They are useful for comparing models on tool selection.

### 11.6 Production architecture

A typical production agent architecture keeps a tool registry with tested descriptions. It shortlists tools per request and checks every chosen tool against an allow list. It also tracks selection accuracy on a fixed test set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool selection tool that presents several described tools and tests selection accuracy against a set of varied steps.

### 12.2 Step-by-step implementation

1. Define three or four tools with clear descriptions.
2. Write several test steps some clearly matching one tool others more ambiguous.
3. Build a selection prompt for each test step.
4. Review selection accuracy and refine descriptions as needed.

### 12.3 Production-ready approach

A production-ready approach writes clear distinct tool descriptions requires selection reasoning and tracks selection accuracy over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model selecting a plausible but wrong tool because two descriptions overlap. Another is a correct tool with wrong arguments because a parameter had no description. A third is a tool the model was never meant to see because the list was not filtered by user permissions.

### 13.2 Debugging techniques

When a selection error occurs review whether the involved tools' descriptions are distinct enough to avoid ambiguity.

### 13.3 Monitoring

Monitor tool selection accuracy over time watching for patterns in which tools get confused with each other most often.

### 13.4 Logging

Log the selected tool and the model's stated reasoning for every step making selection errors easy to review and diagnose.

### 13.5 Security

Restrict which tools are even available for selection based on context or user permissions adding a real security boundary beyond prompt-level selection alone.

### 13.6 Cost optimization

Correct tool selection avoids the wasted cost of an incorrect tool call followed by a retry with the right one.

---

## 14. Summary

### 14.1 Key takeaways

- Tool selection prompts help a model reliably choose the right tool from several available options.
- Clear distinct tool descriptions and explicit selection reasoning are essential for reliability.
- As agents gain access to more tools reliable selection becomes increasingly important.

### 14.2 Important points to remember

- Write clear distinct tool descriptions to avoid ambiguity.
- Require selection reasoning to make decisions reviewable.
- The next lesson covers routing prompts directing a request to the right agent or handler.

### 14.3 Quick revision

Tool selection prompts help a model reliably choose the right tool from several options using clear descriptions and explicit reasoning. The next lesson covers routing prompts directing a request to the right agent or handler.

