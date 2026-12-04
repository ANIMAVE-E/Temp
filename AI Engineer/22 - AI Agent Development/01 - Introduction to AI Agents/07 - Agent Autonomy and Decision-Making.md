# Agent Autonomy and Decision-Making

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-autonomy-and-decision-making

Every time an agent runs it makes many small choices. Which tool should it call? What should it pass in? Is it done or should it keep going? Should it ask a human first? This lesson is about those choices and about how much freedom an agent should have when making them.

![Context made of the goal and rules and memory and tools flows into the LLM which weighs options and picks a move. Act or ask a human or refuse and explain](../images/aad-agent-autonomy-and-decision-making/overview.png)

*Every decision an agent makes ends in one of three moves. Act. Ask a human. Or refuse and explain why.*

By the end you will know how the model actually picks a move and how to set rules that keep those picks safe.

---

## 1. Understanding Agent Decisions

We will start with two simple definitions. Everything else in this lesson builds on them.

### 1.1 What Is a Decision for an Agent?

A decision is any point where the agent must choose what happens next. It may choose which tool to call or what inputs to send. It may choose to stop because the goal is met. It may choose to pause and ask a person. An agent running a ten step task can make thirty or forty such decisions.

### 1.2 What Is Autonomy?

Autonomy is the freedom to act on those decisions without asking a human each time. In **AI Agents vs AI Assistants** you saw the five levels of autonomy. Here we go one level deeper. We look at the rules inside a single agent that decide when it may act alone and when it must stop and ask.

> 💡 **Think of It Like This**
> 
> Think of a cashier at a bank branch in Nagpur. A customer wants to withdraw ₹15,000. The cashier checks the slip and pays out the cash at once. That is within the cashier's limit.
> 
> Another customer wants ₹3 lakh in cash. The cashier does not refuse. Instead the slip goes to the branch manager for a signature. A third person brings a cheque where the signature does not match. The cashier refuses to pay and reports it.
> 
> **The cashier is acting and asking and refusing based on clear rules. A well designed agent works exactly the same way.**

### 1.3 What You Will Learn in This Lesson

- What an LLM looks at when it makes a decision
- Why its decisions sometimes go wrong
- The three moves of act and ask and refuse
- How to set money and tool and data and step limits
- How to write a decision policy in Python

---

## 2. A Real Story: The Nightly Restock

Restocking a warehouse is full of small decisions with real money at stake. That makes it a perfect place to see autonomy in action.

### 2.1 The Problem

Pradeep runs Sharma Traders. It is a wholesale grocery supplier in Nagpur with about 400 products. Every night he checks the stock and places orders with suppliers. It often keeps him up past midnight. He wants an agent to do this but he does not want it spending lakhs of rupees without him knowing.

### 2.2 The Agent's Rules

Pradeep sets clear rules before switching the agent on.

- Orders up to ₹20,000 from approved suppliers can be placed without asking.
- Orders above ₹20,000 need his approval.
- Orders above ₹1 lakh or from unknown suppliers are refused and reported.
- When sales suddenly jump the agent must ask before ordering.

### 2.3 One Night's Decisions

![The restock agent placing a rice order on its own then sending sugar and dry fruit orders for approval and refusing an unapproved mustard oil supplier](../images/aad-agent-autonomy-and-decision-making/restock-run.png)

*One night of restocking. One order placed alone. Two sent for approval. One refused. Every choice came with a reason.*

> 💡 **Step by Step**
> 
> - Rice is below its reorder level. The order costs ₹18,000 from an approved supplier so the agent places it alone.
> - Sugar is also low but the order costs ₹64,000. That is more than the agent may spend alone so it sends the order to Pradeep.
> - Mustard oil is low but the only supplier listed is not approved. The agent refuses and reports it.
> - Dry fruits cost only ₹16,000 to restock. But sales jumped from about 10 boxes a week to 30. The agent is not confident about the right quantity so it asks.
> - Tea is above its reorder level. The agent does nothing.

Look at the dry fruits. The money was within the limit yet the agent still asked. The reason was low confidence and not high cost. Good agents check both.

---

## 3. How the LLM Makes a Decision

To control decisions you first need to understand how they are made. This section looks inside the model's choice.

### 3.1 What the Model Looks At

At every step the runtime sends the model a bundle of text called the **context**. The model sees only what is in this bundle.

- **The goal.** What the agent is trying to achieve.
- **The instructions.** The role and the rules and the limits.
- **The memory.** Everything that happened so far in this task.
- **The tool list.** Names and descriptions of every tool it may call.
- **The latest result.** What the last tool returned.

### 3.2 How It Picks a Move

The model reads the context and produces the most suitable next action. In most agents this comes out as structured output such as a tool name with its inputs. Model providers call this feature **tool calling** or **function calling** and the Tool Calling and Function Execution module covers it in detail. The model is not looking anything up when it chooses. It predicts what a sensible next step looks like given everything in front of it.

This has a big consequence. The quality of a decision can never be better than the quality of the context. Clear rules and good tool descriptions and accurate memory lead to good choices.

### 3.3 Why Decisions Go Wrong

| Cause | Example | Fix |
|---|---|---|
| Missing information | The agent does not know about a festival so it underorders | Add the needed data through a tool |
| Vague rules | Be careful with big orders | Write a number such as ₹20,000 |
| Similar tools | Two tools with almost the same description | Make each description clearly different |
| Misleading data | A typo shows stock as 300 instead of 30 | Validate tool results before trusting them |
| Too many choices | Forty tools in one agent | Give each agent only the tools it needs |

---

## 4. The Three Moves

Each decision ends in act or ask or refuse. A good design makes it clear which move fits which situation.

- **Act:** The agent acts alone when the action is allowed and within limits and it is confident about the details. Most routine steps should land here. An agent that asks about everything is no better than doing the work by hand.
- **Ask:** The agent asks a human when the stakes are higher than its limit or when it is unsure. Asking is not failure. It is the agent working exactly as designed.
- **Refuse:** The agent refuses when an action breaks a rule or falls outside its job. Refusing should always come with a clear reason and a report to a human.

![A decision policy that refuses unapproved suppliers and asks the manager when an order is above the auto limit or when sales look unusual and acts alone otherwise](../images/aad-agent-autonomy-and-decision-making/policy.png)

*The restock agent's decision policy. Three red checks decide between refuse and ask and act.*

| Situation | Move |
|---|---|
| Allowed action within limits and data looks normal | Act |
| Allowed action but above the money limit | Ask |
| Allowed action but the data looks unusual | Ask |
| Action outside the agent's job or rules | Refuse |
| Goal already met | Stop and report |

---

## 5. Setting Boundaries

Autonomy is safe only inside clear boundaries. This idea is often called **bounded autonomy**. The agent is free inside the fence and must stop at its edges.

### 5.1 Four Kinds of Limits

![Four red limits on money and allowed tools and allowed data and steps and time surrounding an agent that works freely inside them and produces safe actions](../images/aad-agent-autonomy-and-decision-making/boundaries.png)

*Bounded autonomy. Four kinds of limits form a fence. Inside it the agent works freely.*

| Limit | What It Controls | Restock Example |
|---|---|---|
| Money | How much the agent may spend or refund alone | ₹20,000 per order |
| Tools | Which actions are available at all | Can order stock but cannot change prices |
| Data | What the agent may read or change | Can see stock and suppliers but not salaries |
| Steps and time | How long it may run | At most 50 steps per night |

### 5.2 Confidence Checks

Limits on money and tools are easy to write. Confidence is harder. A simple way is to compare current data with normal data. The restock agent compares last week's sales with the average of the weeks before. When sales jump by more than half it asks. These simple checks catch many cases where the model would otherwise guess.

### 5.3 Asking the Right Way

A good escalation saves the human time. It should say what the agent wants to do and why it stopped and what the options are. Compare these two messages.

| Weak Escalation | Strong Escalation |
|---|---|
| Need approval for sugar | Sugar is at 10 bags against a reorder level of 25. I want to order 40 bags from Wardha Sugars for ₹64,000. This is above my ₹20,000 limit. Reply yes to order or give a new quantity. |

> **Golden Rule**
> 
> Every ask should be answerable with one word. State the action and the reason and the cost so the human can simply say yes or no.

---

## 6. Build a Decision Policy in Python

Let us write the restock agent's rules as code. The `decide` function returns act or ask or refuse or skip with a reason. The runtime then calls the matching tool. In a full agent the LLM would read stock reports and propose orders. Rules like these then check every proposal before anything happens.

### 6.1 The Full Code

```python
AUTO_LIMIT = 20000
HARD_LIMIT = 100000
APPROVED_SUPPLIERS = {"Vidarbha Grains", "Wardha Sugars"}

STOCK = [
    {"item": "Rice 25 kg bag", "in_stock": 32, "reorder_level": 40, "order_qty": 30,
     "unit_price": 600, "supplier": "Vidarbha Grains", "weekly_sales": [38, 41, 40, 39]},
    {"item": "Sugar 50 kg bag", "in_stock": 10, "reorder_level": 25, "order_qty": 40,
     "unit_price": 1600, "supplier": "Wardha Sugars", "weekly_sales": [20, 22, 21, 23]},
    {"item": "Mustard oil 15 L tin", "in_stock": 5, "reorder_level": 20, "order_qty": 25,
     "unit_price": 2100, "supplier": "New Oil Traders", "weekly_sales": [18, 17, 19, 18]},
    {"item": "Dry fruits 1 kg box", "in_stock": 12, "reorder_level": 15, "order_qty": 20,
     "unit_price": 800, "supplier": "Vidarbha Grains", "weekly_sales": [10, 11, 9, 30]},
    {"item": "Tea 1 kg pack", "in_stock": 60, "reorder_level": 30, "order_qty": 50,
     "unit_price": 450, "supplier": "Vidarbha Grains", "weekly_sales": [25, 27, 26, 24]},
]


def place_order(item, qty, supplier):
    return f"Order placed for {qty} x {item} from {supplier}"


def send_for_approval(item, reason):
    return f"Sent to manager Pradeep: {item}. {reason}"


def report_refusal(item, reason):
    return f"Refused and reported: {item}. {reason}"


def decide(entry):
    if entry["in_stock"] >= entry["reorder_level"]:
        return "skip", "Stock is fine"
    value = entry["order_qty"] * entry["unit_price"]
    if entry["supplier"] not in APPROVED_SUPPLIERS:
        return "refuse", f"{entry['supplier']} is not an approved supplier"
    if value > HARD_LIMIT:
        return "refuse", f"Order of {value} is above the hard limit of {HARD_LIMIT}"
    if value > AUTO_LIMIT:
        return "ask", f"Order of {value} is above the auto limit of {AUTO_LIMIT}"
    sales = entry["weekly_sales"]
    usual = sum(sales[:-1]) / len(sales[:-1])
    if sales[-1] > 1.5 * usual:
        return "ask", f"Sales jumped from about {round(usual)} to {sales[-1]} last week"
    return "act", f"Order of {value} is within limits"


def run_restock(stock):
    counts = {"act": 0, "ask": 0, "refuse": 0, "skip": 0}
    for entry in stock:
        choice, reason = decide(entry)
        counts[choice] += 1
        if choice == "act":
            outcome = place_order(entry["item"], entry["order_qty"], entry["supplier"])
        elif choice == "ask":
            outcome = send_for_approval(entry["item"], reason)
        elif choice == "refuse":
            outcome = report_refusal(entry["item"], reason)
        else:
            outcome = f"No action for {entry['item']}. {reason}"
        print(f"{choice.upper():7} {outcome}")
    return counts


if __name__ == "__main__":
    print("Summary:", run_restock(STOCK))
```

### 6.2 What You Will See

Save the file as `restock.py` and run `python restock.py`.

```text
ACT     Order placed for 30 x Rice 25 kg bag from Vidarbha Grains
ASK     Sent to manager Pradeep: Sugar 50 kg bag. Order of 64000 is above the auto limit of 20000
REFUSE  Refused and reported: Mustard oil 15 L tin. New Oil Traders is not an approved supplier
ASK     Sent to manager Pradeep: Dry fruits 1 kg box. Sales jumped from about 10 to 30 last week
SKIP    No action for Tea 1 kg pack. Stock is fine
Summary: {'act': 1, 'ask': 2, 'refuse': 1, 'skip': 1}
```

### 6.3 How the Code Works

1. **Limits as constants.** `AUTO_LIMIT` and `HARD_LIMIT` and `APPROVED_SUPPLIERS` sit at the top so anyone can read and change the rules.
2. **Order of checks.** `decide` first skips any item that still has enough stock. For the rest it checks the supplier and then the hard limit and then the auto limit and only then the sales pattern. The most serious problems are caught first.
3. **The confidence check.** It compares last week's sales with the average of the earlier weeks. A jump of more than half means ask.
4. **One tool per move.** Acting calls `place_order`. Asking calls `send_for_approval`. Refusing calls `report_refusal`.
5. **A reason for everything.** Every move prints its reason so Pradeep can see why the agent chose it.

### 6.4 Try These Changes Yourself

1. Raise `AUTO_LIMIT` to 70000. The sugar order should now be placed without asking.
2. Add New Oil Traders to the approved suppliers. Mustard oil should now go for approval because ₹52,500 is above the auto limit.
3. Change the last dry fruit sales number from 30 to 12. The agent should now order it alone.

---

## 7. Decision Policies in Real Products

The act and ask and refuse pattern shows up in almost every serious agent product. Here are a few common ways teams draw the lines.

### 7.1 Common Patterns

| Domain | Act Alone | Ask First | Refuse |
|---|---|---|---|
| Customer refunds | Small refunds with a clear reason | Large refunds or repeat claims | Refunds on orders that do not exist |
| Coding agents | Edit files and run tests in a sandbox | Merging into the main branch | Deleting the production database |
| IT helpdesk | Reset a user's own password | Give access to finance systems | Give admin rights to an unknown account |
| Travel booking | Search and hold options | Final payment | Bookings for people not on the account |

---

## 8. Common Mistakes

Decision rules are where many agent projects quietly fail. These are the usual problems.

### 8.1 Mistakes Teams Make

- Writing limits in words like be careful instead of clear numbers.
- Checking only money and ignoring confidence so the agent orders confidently on bad data.
- Making the agent ask about everything so people stop reading the requests.
- Refusing without a reason so nobody knows what went wrong.
- Putting the rules only in the prompt instead of also enforcing them in code.

> **Golden Rule**
> 
> Write every limit twice. Once in the instructions so the model knows it and once in code so it is enforced even when the model forgets.

---

## 9. Interview Questions

Questions about agent decisions test whether you can design something safe. Use a concrete example in each answer.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How does an LLM decide the next step? | It reads the context of goal and rules and memory and tools and predicts the most suitable next action. |
| What are the three moves an agent can make? | Act alone. Ask a human. Refuse and explain. |
| What is bounded autonomy? | Letting an agent act freely inside clear limits on money and tools and data and steps. |
| Why add confidence checks? | Because an action can be within budget yet based on unusual data. Checks catch these cases before the agent guesses. |
| Why enforce limits in code and not only in the prompt? | The model can ignore or misread a prompt. Code enforces the rule every time. |

---

## 10. Quick Revision

Here is the lesson in six lines. Read them aloud once and they will stay with you.

### 10.1 Points to Remember

- An agent makes many small decisions in every task.
- The model decides from its context so better context means better decisions.
- Every decision ends in act or ask or refuse.
- Bounded autonomy sets limits on money and tools and data and steps.
- Confidence checks catch unusual data even within budget.
- Write limits in the prompt and enforce them in code.

### 10.2 What Comes Next

So far almost every agent waited for someone to give it a task. Even the restock agent only ran when its nightly schedule started it. In the next lesson **Reactive vs Proactive Agents** you will meet agents that notice problems and start work on their own.

