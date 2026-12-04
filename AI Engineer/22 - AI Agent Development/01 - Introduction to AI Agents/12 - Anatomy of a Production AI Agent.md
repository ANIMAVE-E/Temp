# Anatomy of a Production AI Agent

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-anatomy-of-a-production-ai-agent

Remember Rohan and his late dinner from the lesson **What Is an AI Agent**? You built an agent for him in about sixty lines of Python. It worked on your laptop. Now imagine the same agent answering fifty thousand customers a day. It must know who each customer is and survive slow services and stay within a budget. When something goes wrong you must be able to explain exactly why. This lesson shows everything that sits around the agent loop when it goes to production.

![Six layers of a production agent from channel and API to login and permissions to the runtime with its budgets to model and tools and memory to guardrails and approvals to logs traces and evaluation](../images/aad-anatomy-of-a-production-ai-agent/overview.png)

*The six layers of a production agent. The loop you already know lives in the middle. Five more layers surround it.*

This final lesson brings together everything you learned in the earlier lessons into one complete design.

---

## 1. Understanding Production Agents

A demo proves that an idea can work. A production system has to work every time for every user. That difference shapes the whole design.

### 1.1 What Changes in Production

Four things change. Real users arrive so the agent must know who each one is. Real services are used so the agent must handle slow and failing calls. Real money is spent so every chat needs a budget. Real problems happen so every step must be recorded.

### 1.2 The Six Layers

| Layer | Job | Lesson Where You First Met It |
|---|---|---|
| Channel and API | Receives messages from the app or website | This lesson |
| Login and permissions | Knows the user and limits what the agent may touch | Agent Autonomy and Decision-Making |
| Agent runtime and budgets | Runs the loop with step and cost and time limits | What Is an AI Agent? and Components of an AI Agent |
| Model and tools and memory | Thinks and acts and remembers | Components of an AI Agent |
| Guardrails and approvals | Blocks unsafe actions and asks humans when needed | The chatbots lesson and the autonomy lesson |
| Logs and traces and evaluation | Records every step and measures quality | Limitations and Challenges of AI Agents |

> 💡 **Think of It Like This**
> 
> Think of your mother cooking dal for the family. She tastes it and adjusts the salt and serves it hot. The recipe lives in her head and it works perfectly for six people.
> 
> Now think of a caterer making dal for a wedding of two thousand guests. The recipe is the same. But now there are written quantities and a head cook who checks every pot and a budget for every ingredient and a food safety check before serving. There is also a register of what went out and when.
> 
> **The recipe is the agent loop. The caterer's system is everything production adds around it.**

### 1.3 What You Will Learn in This Lesson

- What each of the six production layers does
- How one customer request travels through all of them
- A checklist to decide whether an agent is ready to launch
- How to write a small production style runtime in Python

---

## 2. The Story: Rohan's Agent Grows Up

The food delivery company in Bengaluru from our running example liked the demo agent. Now they want to launch it for every customer. Here is what a team in their place typically runs into next.

### 2.1 The First Load Test

Before launch the team runs a test with thousands of fake chats. Four problems appear within the first hour.

- The orders service is slow at peak time and the agent gives up on the first timeout.
- A test user types another customer's order number and the agent shows that order.
- One confused chat loops 30 times and costs forty rupees on its own.
- A wrong coupon is issued and nobody can tell which step caused it.

### 2.2 What They Built Around the Loop

Each problem is fixed by adding a layer. The loop itself barely changes.

![Comparison of the demo agent on a laptop with no login or limits and the production agent behind an API with login and ownership checks and retries and budgets and traces](../images/aad-anatomy-of-a-production-ai-agent/demo-vs-production.png)

*The same loop at the heart of both. Production adds the layers that make it safe and reliable.*

| Problem in the Load Test | Layer That Fixed It |
|---|---|
| Gave up on the first timeout | Tool registry with timeouts and retries |
| Showed another customer's order | Login and permissions with an ownership check in the tool |
| One chat looped 30 times | Runtime with a step and cost budget |
| Nobody could explain a wrong coupon | Traces for every step |

---

## 3. Layer by Layer

Here is the full picture. After it we walk through each layer and its job.

![Full production architecture with the customer app and API and login feeding the agent runtime which talks to a model gateway and a session store and passes guardrails before the tool registry or a human review queue and writes traces and costs](../images/aad-anatomy-of-a-production-ai-agent/architecture.png)

*The complete production design. Every box has one clear job.*

### 3.1 Channel and API

Customers reach the agent through an app or a website or WhatsApp. All of these send messages to one API. The API checks the request format and applies rate limits so one user cannot flood the system. **Agent Backend Engineering** covers agent APIs and streaming replies.

### 3.2 Login and Permissions

The API attaches the logged in user to every request. That identity travels with every tool call. Each tool checks that the user is allowed to see or change the data. The agent can never show Rohan someone else's order because the tool refuses it.

### 3.3 Agent Runtime and Budgets

The runtime runs the familiar loop. In production it also counts steps and money and time for every chat. When any budget runs out it stops politely and hands the chat to a person instead of looping forever.

### 3.4 Model and Tools and Memory

Model calls go through a **model gateway**. It can switch to a backup model when the main one is slow. Tools are listed in a **tool registry** that adds timeouts and retries to every call. The conversation and tool results are kept in a **session store** so a chat can continue even if a server restarts.

### 3.5 Guardrails and Approvals

Before any write action the runtime runs the guardrails you met earlier in the course. A coupon within the limit goes ahead. A larger one goes to a human review queue. Inputs and outputs are checked too as you saw in **Limitations and Challenges of AI Agents**.

### 3.6 Logs and Traces and Evaluation

Every step is recorded with a trace ID that ties all the steps of one chat together. Many teams send these traces in the OpenTelemetry format so any tracing tool can show the whole chat as one timeline. The team also tracks cost per chat and task completion and escalation rates. Before every change a test set of real chats is run to make sure nothing got worse.

---

## 4. One Request From Start to Finish

Seeing a single request travel through the layers makes the design concrete. Read the diagram from top to bottom.

![Sequence of one request where the customer asks about order OD1042 and the runtime calls the model and retries a timed out tool and passes a guardrail before issuing a coupon and replying](../images/aad-anatomy-of-a-production-ai-agent/request-journey.png)

*One chat moving through the system. Notice the retry after the timeout and the guardrail before the coupon.*

> 💡 **Step by Step**
> 
> - Rohan asks about order OD1042. The API checks his login and passes the request on with his user ID.
> - The runtime sends the goal and memory to the model. The model asks for `get_order_status`.
> - The orders service times out. The tool registry retries and the second attempt works.
> - The model sees the order is 40 minutes late and asks for a ₹90 coupon.
> - The guardrail confirms ₹90 is within the limit so `issue_coupon` runs.
> - The model writes the reply. The runtime sends it and saves the full trace with the cost.

---

## 5. Production Readiness Checklist

Before any agent goes live run through these questions. A missing answer usually means a missing layer.

### 5.1 The Checklist

| Area | Question to Ask | Ready When |
|---|---|---|
| Identity | Does every tool know who the user is? | Tools check ownership on every call |
| Budgets | What stops a chat from looping forever? | Step and cost and time limits are enforced in code |
| Failures | What happens when a service is slow? | Tools have timeouts and retries and a polite fallback |
| Risky actions | Which actions need a human? | Approval rules exist for every write tool |
| Tracing | Can you explain any single chat later? | Every step is logged with a trace ID |
| Quality | How do you know a change did not break anything? | A test set runs before every release |
| Cost | What does one chat cost on average? | Cost per chat is tracked on a dashboard |

> **Golden Rule**
> 
> Never launch an agent you cannot explain. If you cannot trace why it did something you cannot fix it when it goes wrong.

---

## 6. A Production Style Runtime in Python

This program is still small but it has the key production layers. It checks login and enforces budgets and retries a failing tool and sends large coupons for approval and traces every step. The orders tool is set to fail once so you can watch the retry.

### 6.1 The Full Code

```python
BUDGET = {"max_steps": 6, "max_cost": 2.00}
COST_PER_MODEL_CALL = 0.30
COUPON_AUTO_LIMIT = 200

USERS = {"token-rohan": {"user_id": "U-42", "name": "Rohan"}}
ORDERS = {"OD1042": {"user_id": "U-42", "minutes_late": 40, "amount": 450}}
FAILURES_LEFT = {"get_order_status": 1}


class ToolError(Exception):
    pass


def get_order_status(order_id, user_id):
    if FAILURES_LEFT.get("get_order_status", 0) > 0:
        FAILURES_LEFT["get_order_status"] -= 1
        raise ToolError("timeout from the orders service")
    order = ORDERS[order_id]
    if order["user_id"] != user_id:
        raise PermissionError("this order belongs to another user")
    return {"order_id": order_id, "minutes_late": order["minutes_late"], "amount": order["amount"]}


def issue_coupon(order_id, amount):
    return {"code": f"SORRY{amount}", "amount": amount}


TOOLS = {"get_order_status": get_order_status, "issue_coupon": issue_coupon}


class Trace:
    def __init__(self, trace_id):
        self.trace_id = trace_id
        self.events = []
        self.cost = 0.0

    def log(self, kind, detail):
        self.events.append(f"[{self.trace_id}] {kind}: {detail}")


def call_tool(trace, name, args, retries=2):
    for attempt in range(1, retries + 2):
        try:
            result = TOOLS[name](**args)
            trace.log("tool", f"{name} worked on attempt {attempt}")
            return result
        except ToolError as error:
            trace.log("retry", f"{name} failed on attempt {attempt} with {error}")
    raise ToolError(f"{name} kept failing")


def model_decide(memory):
    if "order" not in memory:
        return {"tool": "get_order_status", "args": {"order_id": memory["order_id"], "user_id": memory["user_id"]}}
    order = memory["order"]
    if order["minutes_late"] >= 30 and "coupon" not in memory:
        amount = order["amount"] * 20 // 100
        return {"tool": "issue_coupon", "args": {"order_id": order["order_id"], "amount": amount},
                "needs_approval": amount > COUPON_AUTO_LIMIT}
    reply = f"Your order is running {order['minutes_late']} minutes late."
    if "coupon" in memory:
        reply += f" Coupon {memory['coupon']['code']} worth ₹{memory['coupon']['amount']} is now in your account."
    return {"reply": reply}


def handle_chat(token, order_id, trace_id="trace-0001"):
    trace = Trace(trace_id)
    sorry = "Sorry this needs a teammate. Someone will reply soon."
    user = USERS.get(token)
    if user is None:
        trace.log("auth", "rejected an unknown login token")
        return "Please log in again.", trace
    trace.log("auth", f"logged in as {user['user_id']}")
    memory = {"order_id": order_id, "user_id": user["user_id"]}
    for step in range(1, BUDGET["max_steps"] + 1):
        trace.cost += COST_PER_MODEL_CALL
        if trace.cost > BUDGET["max_cost"]:
            trace.log("budget", "cost limit reached")
            return sorry, trace
        decision = model_decide(memory)
        if "reply" in decision:
            trace.log("reply", f"sent after {step} model calls costing ₹{trace.cost:.2f}")
            return decision["reply"], trace
        if decision.get("needs_approval"):
            trace.log("approval", "coupon above the auto limit sent to a human")
            return "Your case has gone to our team for a coupon review.", trace
        key = "order" if decision["tool"] == "get_order_status" else "coupon"
        try:
            memory[key] = call_tool(trace, decision["tool"], decision["args"])
        except (ToolError, PermissionError) as error:
            trace.log("error", str(error))
            return sorry, trace
    trace.log("budget", "step limit reached")
    return sorry, trace


if __name__ == "__main__":
    reply, trace = handle_chat("token-rohan", "OD1042")
    print("Reply:", reply)
    print("Trace:")
    for event in trace.events:
        print(" ", event)
```

### 6.2 What You Will See

Save the file as `production_agent.py` and run `python production_agent.py`. The cost per model call is an example value.

```text
Reply: Your order is running 40 minutes late. Coupon SORRY90 worth ₹90 is now in your account.
Trace:
  [trace-0001] auth: logged in as U-42
  [trace-0001] retry: get_order_status failed on attempt 1 with timeout from the orders service
  [trace-0001] tool: get_order_status worked on attempt 2
  [trace-0001] tool: issue_coupon worked on attempt 1
  [trace-0001] reply: sent after 3 model calls costing ₹0.90
```

### 6.3 How the Code Works

1. **Login.** `handle_chat` looks up the token first. An unknown token gets a polite request to log in again.
2. **Ownership.** `get_order_status` raises a permission error when the order belongs to another user.
3. **Retries.** `call_tool` tries a tool up to three times and logs every failure.
4. **Budgets.** Every model call adds to the cost. The loop stops at six steps or at ₹2 whichever comes first. With ₹0.30 per call the step limit is reached first. A real runtime would also add a time limit. It is left out here to keep the code short.
5. **Approvals.** A coupon above ₹200 is not issued. The chat goes to a human instead.
6. **Tracing.** The `Trace` class stamps every event with the same trace ID so the whole chat can be read later.

### 6.4 Try These Changes Yourself

1. Call `handle_chat` with the token bad. The reply should ask the user to log in again.
2. Change the order amount to 1500. The coupon becomes ₹300 which is above the limit so the chat should go for approval.
3. Set the failures for `get_order_status` to 5. All retries should fail and the customer should get the polite fallback.
4. Change the order's user ID to U-7. The ownership check should stop the agent from showing the order.
5. Set `max_cost` to 0.50. The second model call brings the cost to ₹0.60 so the trace ends with *cost limit reached* and the customer gets the polite fallback.

---

## 7. Common Mistakes

These mistakes show up again and again when a demo is pushed to production too quickly.

### 7.1 Mistakes Teams Make

- Letting the model decide which customer's data to read instead of passing the logged in user to every tool.
- Treating the first timeout as a final failure instead of retrying.
- Having step limits in the demo but no cost limit in production.
- Logging only the final reply so wrong actions cannot be traced.
- Launching without a test set and finding problems only through customer complaints.

> **Golden Rule**
> 
> Identity and budgets and traces must exist before launch day. Adding them after an incident always costs more.

---

## 8. Interview Questions

System design questions for agent roles often end with this one. How would you take this to production? These answers give you a strong structure.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What layers does a production agent need? | Channel and API. Login and permissions. Runtime with budgets. Model and tools and memory. Guardrails and approvals. Logs and traces and evaluation. |
| How do you stop an agent from reading another user's data? | Pass the logged in user to every tool and let the tool check ownership. |
| What is a model gateway? | A layer that routes model calls and can switch to a backup model when needed. |
| Why use a trace ID? | It links every step of one request so any single chat can be explained later. |
| What should happen when a budget runs out? | Stop politely and hand the chat to a human instead of looping. |

---

## 9. Quick Revision

You have finished **Introduction to AI Agents**. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- A production agent is the same loop wrapped in six layers.
- Every tool must know the user and check permissions.
- Budgets on steps and cost and time stop runaway chats.
- Tools need timeouts and retries and a polite fallback.
- Risky actions go through guardrails and human approval.
- Traces and a test set make the agent explainable and safe to change.

### 9.2 Introduction to AI Agents on One Page

| Lesson | Key Idea |
|---|---|
| What Is an AI Agent? | An LLM in a loop with tools working toward a goal |
| AI Agents vs Traditional Software | Agents decide steps at run time. Plain code follows fixed rules |
| AI Agents vs AI Chatbots | Chatbots reply. Agents finish tasks |
| AI Agents vs AI Assistants | With assistants the human drives. With agents the AI drives |
| AI Agents vs Agentic Workflows | Workflows follow a fixed path. Agents choose their path |
| Components of an AI Agent | Model and instructions and tools and memory and runtime and guardrails and logs |
| Agent Autonomy and Decision Making | Every decision ends in act or ask or refuse inside clear limits |
| Reactive vs Proactive Agents | Reactive agents wait for triggers. Proactive agents watch and move first |
| Single Agent vs Multi Agent Systems | Teams gain focus and speed but cost more calls |
| Real World Applications | Pick tasks with messy input and varying steps and ready tools |
| Limitations and Challenges | Every limit has a fix in tools or tests or rules |
| Anatomy of a Production Agent | The loop plus six layers that make it safe and reliable |

### 9.3 What Comes Next

Next comes **AI Agent Architecture**. It starts with **Core Architecture of an AI Agent**. You will go deeper into how each layer is designed and how the parts fit together inside real systems.

