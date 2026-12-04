# Tool Access Policies

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-access-policies

An agent with fourteen tools does not need all fourteen in every conversation. A guest tracking a parcel needs one. A verified customer changing an address needs two. A test site should never reach tools that touch real customers. **Tool access policies** decide which tools the model is offered at each moment. The choice depends on the user's role and whether they are verified. It also depends on the environment and the stage of the conversation. Fewer tools mean fewer wrong calls and less damage when the model is fooled. The same policy is checked again when a tool is called so the model cannot reach a tool it was never offered.

![All tools are filtered by role then by verification then by environment then by stage. A short list is offered to the model](../images/aad-tool-access-policies/overview.png)

*Offer only the tools this moment needs.*

This lesson covers what decides the tool list and why short lists help. It also covers the call gate and caps on calls. A Python example then builds tool lists for five courier conversations.

---

## 1. Understanding Tool Access Policies

These words describe deciding which tools an agent may use.

- **Tool access policy:** Rules that decide which tools are offered in a context.
- **Context:** Who the user is and where they are in the conversation and which system is running.
- **Stage:** The step of a flow such as tracking or cancelling.
- **Environment:** Live or test so test runs cannot touch real customers.
- **Call cap:** The most times a tool may be called in one turn.
- **Call gate:** The check that runs again when the model calls a tool.
- **Taint:** A flag set once the agent has read outside content such as a web page or an email that may carry hidden instructions.

> 💡 **Think of It Like This**
> 
> Think of a courier office in Goalpara. A walk in visitor can only ask the counter about a parcel's status. A customer who shows ID can change the delivery address. Only staff can issue refunds and only from the main counter.
> 
> The training room has dummy stamps that cannot send anything real. Each clerk can send only two SMS alerts per customer.
> 
> **What each person may ask is the tool access policy and showing ID is verification. The training room is the test environment. Two alerts per customer is the call cap.**

---

## 2. A Real Story: Fourteen Tools in Every Chat

Goalpara is a town on the south bank of the Brahmaputra in Assam. Local couriers there carry parcels between lower Assam and the rest of the country.

### 2.1 The Setup

A courier company in Goalpara ran a chat agent for tracking and changes. Owner Dhruba Medhi wanted customers to manage parcels without calling. Developer Pinky Choudhury gave the agent all fourteen tools in every chat to keep things simple.

### 2.2 What Went Wrong

Guests who knew a tracking number could ask the agent to change the delivery address. The tool was offered to everyone. Twelve parcels were redirected by people who were not the owners. The model also sometimes called the cancel tool when a customer only asked to track.

The test site used the same tool list as the live site. A test run sent real SMS alerts to 3,000 customers about parcels that did not exist.

![Every tool was offered in every chat. A guest changed the address of a parcel. The test site sent real SMS. 12 parcels were redirected](../images/aad-tool-access-policies/all-tools.png)

*Tools nobody needed were always within reach.*

### 2.3 Offering Only What Is Needed

Pinky wrote a tool access policy.

> 💡 **Step by Step**
> 
> - Each tool listed the roles allowed to use it.
> - Address changes and cancellations needed a verified customer.
> - Cancel and refund tools appeared only in the cancel flow.
> - SMS and refund tools were offered only on the live site.
> - Each tool had a cap on calls per turn.
> - Every call was checked against the same policy before it ran.

---

## 3. What Decides the Tool List

Several facts about the moment shape the list.

| Factor | Example |
|---|---|
| Role | Guests track and staff refund |
| Verification | Address changes need a code check |
| Stage | Cancel tools appear only in the cancel flow |
| Environment | No real SMS from the test site |
| Taint | Fewer tools after reading outside content |
| Budget | Paid tools off when the daily budget is used |

> **Golden Rule**
> 
> Offer the model only the tools this moment needs. A tool that is not offered cannot be called by mistake or by a trick.

---

## 4. Check Again at Call Time

A short tool list helps the model choose. The call gate makes sure the list is respected.

![The model calls a tool. If it is not offered in this context it is refused. If it is offered but over the call cap it is refused. Otherwise it runs](../images/aad-tool-access-policies/call-gate.png)

*The list guides and the gate enforces.*

- **Same policy twice:** Build the list and check calls with the same rules.
- **Never trust the call:** A model can name a tool it was not shown.
- **Caps per turn:** Stop loops and bulk mistakes.
- **Log refusals:** They show confused prompts or attacks.

Most model APIs take the list of tools with every request. That makes the policy easy to apply. Build the list fresh for each turn and send only those tool definitions. Do not register every tool once and then ask the model in the prompt to skip some of them. Some APIs and frameworks also let you limit which tools may be chosen on a turn. Treat those settings as extra help and still keep your own call gate in code.

---

## 5. Benefits of Short Lists

Tool access policies help quality as well as safety.

- **Fewer wrong picks:** Similar tools such as track and cancel are not both shown when only one fits.
- **Smaller blast radius:** A fooled agent can only reach what it was offered.
- **Cheaper prompts:** Fewer tool descriptions mean fewer tokens.
- **Clearer testing:** Each context has a known set of tools to test.

---

## 6. Build Tool Access Policies in Python

This example gives five courier tools their rules for roles and verification and environment and stage and call caps. It builds the tool list for five conversations from a guest up to staff on the test site. Then it tests the call gate. A guest chat tries to change an address and staff send three SMS in one turn. Staff on the test site try a refund.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
TOOLS = {
    "track_parcel":    {"roles": {"guest", "customer", "staff"}, "verified": False, "env": "any", "max_per_turn": 3},
    "change_address":  {"roles": {"customer", "staff"}, "verified": True, "env": "any", "max_per_turn": 1},
    "cancel_shipment": {"roles": {"customer", "staff"}, "verified": True, "env": "any", "max_per_turn": 1, "stage": "cancel"},
    "send_sms":        {"roles": {"staff"}, "verified": True, "env": "live", "max_per_turn": 2},
    "refund":          {"roles": {"staff"}, "verified": True, "env": "live", "max_per_turn": 1, "stage": "cancel"},
}


def tools_for(ctx):
    offered = []
    for name, rule in TOOLS.items():
        if ctx["role"] not in rule["roles"]:
            continue
        if rule["verified"] and not ctx["verified"]:
            continue
        if rule["env"] == "live" and ctx["env"] != "live":
            continue
        if "stage" in rule and rule["stage"] != ctx["stage"]:
            continue
        offered.append(name)
    return offered


def call(ctx, name, counts):
    if name not in tools_for(ctx):
        return f"{name} refused: not offered in this context"
    counts[name] = counts.get(name, 0) + 1
    if counts[name] > TOOLS[name]["max_per_turn"]:
        return f"{name} refused: more than {TOOLS[name]['max_per_turn']} calls this turn"
    return f"{name} ran"


def main():
    contexts = [
        ("guest asks where the parcel is", {"role": "guest", "verified": False, "env": "live", "stage": "track"}),
        ("customer after OTP wants a new address", {"role": "customer", "verified": True, "env": "live", "stage": "track"}),
        ("customer in the cancel flow", {"role": "customer", "verified": True, "env": "live", "stage": "cancel"}),
        ("staff in the cancel flow", {"role": "staff", "verified": True, "env": "live", "stage": "cancel"}),
        ("staff on the test site", {"role": "staff", "verified": True, "env": "test", "stage": "cancel"}),
    ]
    for label, ctx in contexts:
        print(f"{label:<40} offered {tools_for(ctx)}")
    print()
    guest = contexts[0][1]
    print("model in the guest chat tries change_address ->", call(guest, "change_address", {}))
    staff, counts = contexts[3][1], {}
    for i in range(3):
        print(f"staff turn send_sms call {i + 1} ->", call(staff, "send_sms", counts))
    test = contexts[4][1]
    print("staff on the test site tries refund ->", call(test, "refund", {}))
    print(f"tools offered to the guest {len(tools_for(guest))} of {len(TOOLS)}")


main()
```

### 6.2 What You Will See

Save the file as tool_policies.py and run `python tool_policies.py`.

```text
guest asks where the parcel is           offered ['track_parcel']
customer after OTP wants a new address   offered ['track_parcel', 'change_address']
customer in the cancel flow              offered ['track_parcel', 'change_address', 'cancel_shipment']
staff in the cancel flow                 offered ['track_parcel', 'change_address', 'cancel_shipment', 'send_sms', 'refund']
staff on the test site                   offered ['track_parcel', 'change_address', 'cancel_shipment']

model in the guest chat tries change_address -> change_address refused: not offered in this context
staff turn send_sms call 1 -> send_sms ran
staff turn send_sms call 2 -> send_sms ran
staff turn send_sms call 3 -> send_sms refused: more than 2 calls this turn
staff on the test site tries refund -> refund refused: not offered in this context
tools offered to the guest 1 of 5
```

### 6.3 How the Code Works

1. **TOOLS.** Each tool with its allowed roles and whether it needs verification and its environment and stage and cap.
2. **tools_for.** Filters tools by role then verification then environment then stage.
3. **call.** Refuses tools not offered in the context and calls over the cap.
4. **main.** Prints tool lists for five contexts and runs four call tests.

Look at the lists. The guest was offered one tool of five. Cancel appeared only in the cancel flow. On the test site staff lost SMS and refund. The call tests show the gate refusing the guest address change and the third SMS and the test site refund.

### 6.4 Try These Changes Yourself

1. Add a tainted flag that removes send_sms after outside content.
2. Give track_parcel a cap of one and call it twice.
3. Add a delivery agent role that can mark parcels delivered.

---

## 7. Common Mistakes

These mistakes put every tool in every hand.

### 7.1 Mistakes Teams Make

- Offering every tool in every conversation.
- Relying on the prompt to say which tools to avoid.
- Test sites that reach live tools.
- No stage rules so risky tools appear too early.
- Trusting that the model calls only offered tools.
- No caps per turn.

> **Golden Rule**
> 
> Check every tool call against the policy. This includes calls to tools the model was never offered because models sometimes name tools they were never shown.

---

## 8. Interview Questions

These questions check whether you can design tool access policies.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a tool access policy? | Rules that decide which tools are offered in a context. |
| What factors shape the list? | Role and verification and stage and environment. |
| Why offer fewer tools? | Fewer wrong calls and less damage if fooled. |
| Why check again at call time? | The model may name a tool it was not offered. |
| What is a call cap? | The most calls to a tool in one turn. |
| How do test sites stay safe? | They are never offered tools that touch real customers. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Build the tool list from the context.
- Use role and verification and stage and environment.
- Check every call against the same policy.
- Cap calls per turn.
- Keep test sites away from live tools.

### 9.2 What Comes Next

Some actions are riskier than others. The next lesson **Risk-Based Action Classification** covers sorting actions by how much harm they can cause.

