# Tool Registry Architecture

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-registry-architecture-m26

Inside one agent a tool registry is just a list of functions the model may call. Across a whole organisation the problem is bigger. Dozens of agents need the same tools such as create a shipment or look up a customer or issue a refund. If each team writes its own copy the copies drift apart. When the outside service changes some copies are fixed and others fail. **An enterprise tool registry** is a shared catalogue where each tool is published once by an owning team. Every version has an input schema and a risk level and an owner. Agents search the catalogue and bind to a named version. Calls are validated before they run. Old versions are retired with notice sent to every agent that still uses them.

![A tool owner publishes a version. The registry stores its schema and risk. Agents search and bind to it. Calls are checked against the schema. Old versions are retired with notice](../images/aad-tool-registry-architecture-m26/overview.png)

*Write each tool once and share it.*

This lesson covers what the registry stores and how versions and risk levels work. It also covers retiring old versions without breaking agents. A Python example then runs a shipment tool through two versions for a carpet exporter.

---

## 1. Understanding a Shared Tool Registry

These words describe tools shared across many agents.

- **Tool catalogue:** The shared list of all tools agents may use.
- **Tool owner:** The team responsible for a tool and its changes.
- **Version:** A numbered release of a tool with a fixed input shape.
- **Schema:** The names and types of the inputs a tool accepts.
- **Risk level:** How much harm a wrong call could do such as low or high.
- **Deprecation:** Marking a version as old with a date after which it stops.

> 💡 **Think of It Like This**
> 
> Think of a carpet export house in Bhadohi with one standard form book for shipping. The shipping desk owns the forms. When the port asks for a new code they print form version two and send a note to every section still using version one.
> 
> Sections cannot print their own forms. A refund form is kept in a locked drawer and needs the manager's stamp.
> 
> **The form book is the tool catalogue. Its keeper the shipping desk is the tool owner. A locked drawer marks a high risk tool.**

---

## 2. A Real Story: Cartons at the Port

Bhadohi is a district in eastern Uttar Pradesh between Varanasi and Prayagraj. It is known across the world as the carpet city of India.

### 2.1 The Setup

A carpet exporter in Bhadohi had three agents. One handled bulk orders and one the export desk and one sample orders. Each team wrote its own create shipment tool for the courier service. Owner Mohd Shahid Ansari wanted orders shipped the same day they were packed. Developer Priyanka Maurya built the bulk order agent.

### 2.2 What Went Wrong

The courier service started asking for a goods code on every export shipment. This is the HS code from the Harmonized System that customs use worldwide. Hand knotted carpets fall under heading 5701. Priyanka updated her copy. The export desk copy was missed because its developer was on leave.

For four days export shipments were rejected without anyone noticing. Forty cartons sat at the port and two buyers in Europe sent penalty notices.

![There were three copies of create shipment. The courier API added a new field. One copy was never updated. Carpet cartons were stuck at the port](../images/aad-tool-registry-architecture-m26/copies.png)

*Copies drift when the world changes.*

### 2.3 One Catalogue

Priyanka moved shared tools into a registry.

> 💡 **Step by Step**
> 
> - The logistics team became owner of create shipment.
> - Version two added the goods code to its schema.
> - Agents bound to a named version instead of copying code.
> - Every call was checked against the schema before it ran.
> - Refunds were marked high risk and held for approval.
> - Version one was marked deprecated and its users were told.

---

## 3. What the Registry Stores

Each published version is a full record and not just a function name.

![A tool version holds a name and version and an input schema and an owner and risk level and the agents that use it](../images/aad-tool-registry-architecture-m26/entry.png)

*Enough to call it safely and change it safely.*

| Field | Example |
|---|---|
| name and version | create_shipment v2 |
| schema | order_id text and weight_kg number and hs_code text |
| owner | logistics team |
| risk | medium |
| consumers | bulk-orders |
| deprecated | no |

The schema in a real registry is written in JSON Schema and not in Python types. JSON Schema is the same format that OpenAI function calling and Anthropic tool use and MCP tool definitions use for tool inputs. So one stored schema can be handed to any model as a tool definition and also used by a validator such as the jsonschema package or a Pydantic model before the call runs.

Many organisations now publish shared tools as MCP servers. The registry then stores which MCP server offers each tool and which version of it. An agent built with any framework connects to that server and lists the tools it is allowed to see. The MCP project runs a public registry of MCP servers and companies often run a private one in the same style for internal tools.

> **Golden Rule**
> 
> Track which agents use each version. Without that list every change becomes a guess about who will be hurt.

---

## 4. Versions and Risk

Versions let tools change without surprise. Risk levels decide how calls are handled.

| Risk | Example Tool | Handling |
|---|---|---|
| Low | Look up order status | Runs directly |
| Medium | Create a shipment | Runs with schema checks and logs |
| High | Refund a buyer | Held for human approval |

- **New field needed:** Publish a new version and keep the old one for some weeks.
- **Bug fix with same shape:** Update in place under the same version.
- **Removing a version:** Deprecate first and remove after a set date.

---

## 5. Retiring Versions Safely

Retirement is a process with steps.

- **Announce:** Mark the version deprecated with an end date.
- **Notify consumers:** Send a message to the owner of every bound agent.
- **Warn on calls:** Old version calls still work but carry a warning.
- **Hide from search:** New agents cannot pick the old version.
- **Remove on the date:** Only when no agent still uses it.

---

## 6. A Tool Registry in Python

This example publishes two versions of create shipment and a high risk refund tool. Three agents bind to versions. Five calls show a good call and a wrong type and a missing field and a held refund and an unknown tool. Version one is then deprecated. The registry names the agents to notify and hides the old version from search.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
from dataclasses import dataclass


@dataclass
class ToolVersion:
    name: str
    version: int
    owner: str
    risk: str
    schema: dict
    deprecated: bool = False


class ToolRegistry:
    def __init__(self):
        self.tools = {}
        self.consumers = {}

    def publish(self, tool):
        self.tools[(tool.name, tool.version)] = tool
        print(f"  published {tool.name} v{tool.version} owner {tool.owner} risk {tool.risk}")

    def bind(self, agent, name, version):
        self.consumers.setdefault((name, version), set()).add(agent)

    def search(self, word):
        return sorted({f"{n} v{v}" for (n, v), t in self.tools.items() if word in n and not t.deprecated})

    def deprecate(self, name, version):
        self.tools[(name, version)].deprecated = True
        users = sorted(self.consumers.get((name, version), []))
        print(f"  {name} v{version} deprecated  notify: {', '.join(users) or 'nobody'}")

    def call(self, agent, name, version, args, approved=False):
        tool = self.tools.get((name, version))
        if tool is None:
            return "error: unknown tool or version"
        for field, kind in tool.schema.items():
            if field not in args:
                return f"error: missing {field}"
            if type(args[field]) is not kind:
                return f"error: {field} must be {kind.__name__}"
        extra = set(args) - set(tool.schema)
        if extra:
            return f"error: unexpected {', '.join(sorted(extra))}"
        if tool.risk == "high" and not approved:
            return "held: high risk tool needs approval"
        note = "  (warning: deprecated version)" if tool.deprecated else ""
        return f"ok via {name} v{version}{note}"


def main():
    reg = ToolRegistry()
    print("Publishing")
    reg.publish(ToolVersion("create_shipment", 1, "logistics team", "medium",
                            {"order_id": str, "weight_kg": int}))
    reg.publish(ToolVersion("create_shipment", 2, "logistics team", "medium",
                            {"order_id": str, "weight_kg": int, "hs_code": str}))
    reg.publish(ToolVersion("refund_buyer", 1, "finance team", "high",
                            {"order_id": str, "amount": int}))
    reg.bind("export-desk", "create_shipment", 1)
    reg.bind("sample-orders", "create_shipment", 1)
    reg.bind("bulk-orders", "create_shipment", 2)
    print()
    print("Search for ship:", reg.search("ship"))
    print()
    print("Calls")
    calls = [
        ("bulk-orders", "create_shipment", 2, {"order_id": "BH-77", "weight_kg": 140, "hs_code": "5701"}),
        ("bulk-orders", "create_shipment", 2, {"order_id": "BH-78", "weight_kg": "140 kg", "hs_code": "5701"}),
        ("export-desk", "create_shipment", 2, {"order_id": "BH-79", "weight_kg": 90}),
        ("export-desk", "refund_buyer", 1, {"order_id": "BH-60", "amount": 18000}),
        ("export-desk", "send_fax", 1, {}),
    ]
    for agent, name, version, args in calls:
        print(f"  {agent:<13} {name} v{version}: {reg.call(agent, name, version, args)}")
    print()
    print("Retiring an old version")
    reg.deprecate("create_shipment", 1)
    print("  sample-orders call:", reg.call("sample-orders", "create_shipment", 1, {"order_id": "BH-80", "weight_kg": 12}))
    print("  search for ship now:", reg.search("ship"))


main()
```

### 6.2 What You Will See

Save the file as tool_registry.py and run `python tool_registry.py`.

```text
Publishing
  published create_shipment v1 owner logistics team risk medium
  published create_shipment v2 owner logistics team risk medium
  published refund_buyer v1 owner finance team risk high

Search for ship: ['create_shipment v1', 'create_shipment v2']

Calls
  bulk-orders   create_shipment v2: ok via create_shipment v2
  bulk-orders   create_shipment v2: error: weight_kg must be int
  export-desk   create_shipment v2: error: missing hs_code
  export-desk   refund_buyer v1: held: high risk tool needs approval
  export-desk   send_fax v1: error: unknown tool or version

Retiring an old version
  create_shipment v1 deprecated  notify: export-desk, sample-orders
  sample-orders call: ok via create_shipment v1  (warning: deprecated version)
  search for ship now: ['create_shipment v2']
```

### 6.3 How the Code Works

1. **ToolVersion.** Holds name and version and owner and risk and schema.
2. **bind.** Records which agent uses which version.
3. **call.** Checks fields and exact types and extra fields and risk before running. It uses an exact type match because Python treats True as an int and a weight of True must not pass.
4. **deprecate.** Marks a version old and lists the agents to tell.
5. **search.** Returns only versions that are not deprecated.

Look at the calls. The export desk tried version two without the goods code and was stopped before anything reached the courier. The refund was held because it is high risk. When version one was deprecated the registry named the export desk and sample orders agents. Their calls still worked with a warning while search showed only version two.

### 6.4 Try These Changes Yourself

1. Add an end date and refuse deprecated calls after it.
2. Let approved refunds run and log who approved them.
3. Add a low risk order status tool and bind two agents to it.

---

## 7. Common Mistakes

These mistakes bring back the copy problem the registry was meant to solve.

### 7.1 Mistakes Teams Make

- Letting teams copy tool code instead of binding to the registry.
- Changing a tool's inputs without a new version.
- No owner for a shared tool.
- Every tool treated as the same risk.
- Removing old versions without telling users.
- No schema check before calls reach the outside service.

> **Golden Rule**
> 
> Publish a new version when the inputs change. Changing inputs in place breaks every agent that still sends the old shape.

---

## 8. Interview Questions

These questions check whether you can design a tool catalogue for many teams.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why share one tool catalogue? | So each tool is written once and changes reach every agent. |
| What does each version store? | Schema and owner and risk and its consumers. |
| When is a new version needed? | When the inputs or outputs change shape. |
| How are high risk tools handled? | Calls are held for approval. |
| How is a version retired? | Deprecate and notify and warn and then remove. |
| Why check calls against the schema? | To stop bad inputs before they reach real systems. |
| What format is used for tool schemas? | JSON Schema which model APIs and MCP already use for tool inputs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One owner and one copy per tool.
- Versions with schemas.
- Risk levels that change handling.
- Know every consumer.
- Retire versions with notice.

### 9.2 What Comes Next

Model calls need a shared door too. The next lesson **Model Gateway** covers routing every model call through one service.

