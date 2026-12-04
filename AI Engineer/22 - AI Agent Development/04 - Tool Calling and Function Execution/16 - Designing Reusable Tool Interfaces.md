# Designing Reusable Tool Interfaces

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-reusable-tool-interfaces

Once a team builds more than one agent the same tools start to appear again and again. A booking lookup is needed by the booking agent and the support agent and the finance agent. Different model providers also expect tool specs in slightly different shapes. If every team writes its own version the tools drift apart and every fix has to be made many times. Reusable tool interfaces let one well designed tool serve every agent and every provider.

![One tool definition with a name and description and schema is exported to three formats. Claude uses input_schema. OpenAI uses function and parameters. MCP uses inputSchema](../images/aad-designing-reusable-tool-interfaces/overview.png)

*Write the tool once. Export it to whichever format each model or partner needs.*

This final lesson of the module brings together everything about tools into a design that lasts.

---

## 1. Understanding Reusable Tool Interfaces

A tool interface is everything a caller sees. The name and description and inputs and the shape of the result.

### 1.1 What Makes a Tool Reusable

A reusable tool does one clear job and follows the same conventions as every other tool. Its definition lives in one place. Any agent can use it and any provider format can be produced from it.

### 1.2 Formats Differ Only on the Outside

Claude expects input_schema. OpenAI's Chat Completions API wraps the tool in a function object with parameters. The Model Context Protocol called MCP uses inputSchema. Inside all three the JSON schema is the same. So the definition can be shared and only a thin export step changes.

Two details are worth knowing. OpenAI's newer Responses API uses a flatter shape where name and description and parameters sit at the top level next to type function with no inner function object. And when you turn on OpenAI's strict mode every property must be listed in required and additionalProperties must be false. An optional input is then written as a type that also allows null. A good export step handles these rules so the shared definition does not have to.

There is also a way to skip most exports. If a tool is served from an MCP server any agent framework or model client that speaks MCP can discover and call it. Many teams now put shared tools behind one MCP server and only write provider exports for agents that call the model API directly.

> 💡 **Think of It Like This**
> 
> Think of the electric plugs on appliances sold in Puducherry. Every fan and mixer and charger uses the same standard plug so it works in any socket in the house.
> 
> When a visitor from France brings a laptop with a different plug they do not rebuild the laptop. They use a small travel adapter. The laptop stays the same.
> 
> **The standard plug is the shared tool convention. The appliance is the tool definition. The travel adapter is the export step that turns one definition into the format a provider needs.**

---

## 2. A Real Story: Three Copies of One Tool

Agencies that build agents for several clients feel tool duplication first.

### 2.1 The Setup

Arul leads a software team in Puducherry that builds agents for cafés and boutique hotels. There is a booking agent and a support agent and a finance agent. Most clients use Claude. One client uses an OpenAI model and a travel partner connects through MCP.

### 2.2 What Went Wrong

Each agent team wrote its own booking lookup. One was called fetchReservation and took an input named id. One was booking_lookup with reservationId. One was get_booking with booking_id. Tool specs were copied by hand into the three provider formats. When a reason field was added to cancel_booking it reached the Claude version but not the OpenAI one. That client's cancellations failed for a week.

### 2.3 One Definition per Tool

Arul replaced the copies with a single shared definition for each tool. Every tool now follows shared naming rules. The Claude and OpenAI and MCP specs are all exported from the same definition. A lint check runs before any tool ships.

![Comparison of every team writing its own tools with different names and inputs and hand copied specs against one definition per tool with shared conventions exported to Claude and OpenAI and MCP formats](../images/aad-designing-reusable-tool-interfaces/reuse-compare.png)

*The work each tool did was unchanged. Shared design made it reusable.*

> 💡 **Step by Step**
> 
> - The team writes one definition for get_booking with a booking_id input and a clear description.
> - The lint check confirms the name is verb_noun and every input is snake_case.
> - It also checks that booking_id is not called reservation_id or bookingID anywhere.
> - The export step builds the Claude spec with input_schema.
> - It builds the OpenAI spec with function and parameters and the MCP spec with inputSchema.
> - When a field is added it appears in all three specs at once.

---

## 3. Conventions Every Tool Follows

Shared conventions let any developer and any model understand a new tool at a glance.

![Four shared conventions. verb_noun names such as get_booking. IDs that end in _id such as booking_id. One envelope for every result. A version on every tool shown in red](../images/aad-designing-reusable-tool-interfaces/conventions.png)

*Four rules for every tool. The version rule protects callers when tools change.*

Each convention removes one kind of confusion.

| Convention | Weak Example | Strong Example |
|---|---|---|
| Names are verb then noun | fetchReservation | get_booking |
| Inputs use snake_case | reservationId | booking_id |
| One name per idea | guest_phone and phone | phone everywhere |
| IDs say what they identify | id | booking_id |
| One result envelope | Each tool its own reply | ok with data or error |

---

## 4. Sizing and Changing Tools

Reusable tools are neither too broad nor too tiny and they change carefully.

- **Not too broad:** A tool called manage_booking that does everything is hard to describe and easy to misuse.
- **Not too tiny:** A tool that sets only the guest's first name forces the model to make many small calls.
- **Add fields as optional:** A new optional input does not break callers that do not send it.
- **New version for breaking changes:** If an input is renamed or removed publish version 2 and keep version 1 until every agent has moved.
- **Ship with examples:** One sample call and one sample result in the docs save hours for the next team.

> **Golden Rule**
> 
> Never change a shared tool's inputs in place. Add optional fields or publish a new version so no agent breaks without warning.

---

## 5. Build a Reusable Tool Definition in Python

Here is the definition code Arul's team uses. It exports one definition to three provider formats and runs a lint check on an old and a new set of tools.

### 5.1 The Full Code

```python
import json
import re

SAME_MEANING = {"reservation_id": "booking_id", "reservationid": "booking_id", "guest_phone": "phone", "bookingid": "booking_id"}


class ToolDefinition:
    def __init__(self, name, description, params, required, version=1):
        self.name = name
        self.description = description
        self.params = params
        self.required = required
        self.version = version

    def schema(self):
        return {"type": "object", "properties": self.params, "required": self.required, "additionalProperties": False}

    def for_claude(self):
        return {"name": self.name, "description": self.description, "input_schema": self.schema()}

    def for_openai(self):
        return {"type": "function", "function": {"name": self.name, "description": self.description, "parameters": self.schema()}}

    def for_mcp(self):
        return {"name": self.name, "description": self.description, "inputSchema": self.schema()}


def shape(value):
    if isinstance(value, dict):
        if "properties" in value:
            return "<schema>"
        return {key: "..." if key == "description" else shape(item) for key, item in value.items()}
    return value


def lint(tools):
    problems = []
    for tool in tools:
        if not re.fullmatch(r"[a-z]+(_[a-z]+)+", tool.name):
            problems.append(f"{tool.name}: name should be verb_noun in lower case")
        for param in tool.params:
            if not re.fullmatch(r"[a-z]+(_[a-z]+)*", param):
                problems.append(f"{tool.name}.{param}: use snake_case")
            if param.lower() in SAME_MEANING:
                problems.append(f"{tool.name}.{param}: call it {SAME_MEANING[param.lower()]} like the other tools")
            if param == "id":
                problems.append(f"{tool.name}.id: say which ID such as booking_id")
    return problems


TEXT = {"type": "string"}

OLD_TOOLS = [
    ToolDefinition("fetchReservation", "Gets a reservation.", {"id": TEXT}, ["id"]),
    ToolDefinition("booking_lookup", "Booking lookup.", {"reservationId": TEXT}, ["reservationId"]),
    ToolDefinition("sendReceipt", "Sends receipt.", {"bookingID": TEXT, "guest_phone": TEXT}, ["bookingID", "guest_phone"]),
]

NEW_TOOLS = [
    ToolDefinition("get_booking", "Look up one booking by booking_id such as PB-2207. Returns guest and dates and status.",
                   {"booking_id": TEXT}, ["booking_id"]),
    ToolDefinition("cancel_booking", "Cancel a booking that has not started. Returns the refund amount in rupees.",
                   {"booking_id": TEXT, "reason": TEXT}, ["booking_id", "reason"]),
    ToolDefinition("send_receipt", "Send the receipt for a booking to a phone on WhatsApp. Returns a message ID.",
                   {"booking_id": TEXT, "phone": TEXT}, ["booking_id", "phone"]),
]

if __name__ == "__main__":
    for label, tools in [("Old tools", OLD_TOOLS), ("New tools", NEW_TOOLS)]:
        problems = lint(tools)
        print(f"{label}: {len(problems)} problems")
        for problem in problems:
            print(f"  {problem}")
        print()
    get_booking = NEW_TOOLS[0]
    print("One definition exported three ways:")
    for label, spec in [("Claude", get_booking.for_claude()), ("OpenAI", get_booking.for_openai()), ("MCP", get_booking.for_mcp())]:
        print(f"  {label:6} {json.dumps(shape(spec))}")
```

### 5.2 What You Will See

Save the file as `tool_interfaces.py` and run `python tool_interfaces.py`.

```text
Old tools: 8 problems
  fetchReservation: name should be verb_noun in lower case
  fetchReservation.id: say which ID such as booking_id
  booking_lookup.reservationId: use snake_case
  booking_lookup.reservationId: call it booking_id like the other tools
  sendReceipt: name should be verb_noun in lower case
  sendReceipt.bookingID: use snake_case
  sendReceipt.bookingID: call it booking_id like the other tools
  sendReceipt.guest_phone: call it phone like the other tools

New tools: 0 problems

One definition exported three ways:
  Claude {"name": "get_booking", "description": "...", "input_schema": "<schema>"}
  OpenAI {"type": "function", "function": {"name": "get_booking", "description": "...", "parameters": "<schema>"}}
  MCP    {"name": "get_booking", "description": "...", "inputSchema": "<schema>"}
```

### 5.3 How the Code Works

1. **ToolDefinition.** Holds the name and description and inputs and version in one place.
2. **for_claude and for_openai and for_mcp.** Wrap the same schema in each provider's outer shape.
3. **lint.** Checks names and input styles and flags inputs that use another name for an existing idea.
4. **SAME_MEANING.** Lists names such as reservation_id that should be booking_id.
5. **shape.** Prints only the outer structure of each export so the differences are easy to see.

### 5.4 Try These Changes Yourself

1. Add an optional reason input to get_booking and check that all three exports include it.
2. Add a tool named manage_booking and decide whether it should be split.
3. Add a version field to each export and bump it when an input is renamed.
4. Add a for_openai_responses method that returns the flat Responses API shape with name and parameters at the top level.

---

## 6. Common Mistakes

Tool reuse fails slowly. Each copy looks fine until the copies disagree.

### 6.1 Mistakes Teams Make

- Letting each agent team write its own version of a shared tool.
- Copying specs by hand into each provider's format.
- Using different names for the same idea across tools.
- Renaming inputs in place and breaking other agents.
- Building one giant tool that does every booking task.

> **Golden Rule**
> 
> Keep a single definition for each tool and generate every provider format from it. Hand copied specs always drift.

---

## 7. Interview Questions

These questions test whether you can build a tool platform and not just a tool.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What makes a tool reusable? | One clear job and shared conventions and one definition that any agent can use. |
| How do provider tool formats differ? | Mostly in the outer wrapper. The JSON schema inside is the same though strict modes can add rules such as every field being required. |
| Why share naming conventions? | So any developer or model understands a new tool at once. |
| How should a shared tool change? | Add optional fields or publish a new version and keep the old one for a while. |
| Why lint tool definitions? | To catch naming drift and duplicate ideas before tools ship. |
| How does MCP help tool reuse? | A tool served from one MCP server can be discovered and called by any MCP client so it does not need a separate copy per agent. |

---

## 8. Quick Revision

You have finished **Tool Calling and Function Execution**. Here is this lesson in short followed by all of its lessons on one page.

### 8.1 Points to Remember From This Lesson

- Write each tool once and export it to every provider format.
- Follow shared naming and input conventions.
- Use one name for one idea across every tool.
- Keep tools neither too broad nor too tiny.
- Change tools with optional fields or new versions.
- Lint tool definitions before they ship.

### 8.2 Tool Calling and Function Execution on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Agent Tools | Read and compute and write and send tools give a model facts and actions |
| Function Calling Fundamentals | The model returns tool_use blocks and your code runs them |
| Defining Tool Schemas | Types and enums and patterns and ranges guide and check inputs |
| Tool Descriptions and Selection | Say what a tool does and when to use it and what it is not for |
| Tool Input Validation | Check meaning and business rules and safety beyond the schema |
| Structured Tool Outputs | One envelope with ok and data or error for every tool |
| Tool Registry Architecture | One registry builds schemas from functions and refuses duplicates |
| Dynamic Tool Selection | Send a short list of tools that fit each request |
| Sequential Tool Execution | Chain tools by field name and stop at the first failure |
| Parallel Tool Execution | Run independent calls together with limits and timeouts |
| Tool Result Processing | Normalise and label and clean results before the model reads them |
| Tool Execution Errors | Map raw errors to a code and safe message and hint |
| Retries and Timeouts | Short timeouts and backoff with jitter and a circuit breaker |
| Idempotency in Tool Execution | Prefer set over add and protect other writes with keys |
| Tool Permissions and Access Control | Identity from the session and scope and ownership checks |
| Designing Reusable Tool Interfaces | One definition with shared conventions for every agent |

### 8.3 What Comes Next

Next comes **Agent Planning and Task Decomposition**. It starts with **Introduction to Agent Planning** where agents learn to break big goals into steps that use these tools.

