# Agent Roles and Responsibilities

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-roles-and-responsibilities

A team of agents works only when each agent knows its job. An agent that does not know where its job ends will do work that belongs to another agent. A task that nobody clearly owns will not be done at all. Both problems are quiet. Nothing crashes and every agent believes it did the right thing. **Agent roles and responsibilities** are the written limits of each agent. They state what it owns and what it must leave alone. They also say what it hands back and when a person must decide.

![A role card for one agent has five parts. Purpose and the tasks it owns and the tasks it does not own and its inputs and outputs and when it is done and when it must escalate](../images/aad-agent-roles-and-responsibilities/overview.png)

*A role card says where an agent's job starts and where it stops.*

This lesson shows how to write a role card and how to check that every task has exactly one owner. You will also see how to enforce roles in code so a prompt is not the only guard. A Python example then checks two sets of role cards and runs the same order through both.

---

## 1. Understanding Roles

These words describe how work is divided in a team of agents.

- **Role:** The one job an agent is built around.
- **Responsibility:** A task the agent is expected to finish.
- **Role card:** A short written description of a role with its limits.
- **Owner:** The one agent responsible for a task.
- **Overlap:** Two agents that both believe they own a task.
- **Gap:** A task that no agent owns.
- **Escalation:** Passing a decision to a person when it is outside the agent's limits.

> 💡 **Think of It Like This**
> 
> Think of a ward in a big hospital in Bathinda. The doctor decides the medicine and the dose. A nurse gives it on time and notes it in the file. Then the pharmacist checks that it does not clash with other medicines.
> 
> If both the nurse and a ward attendant gave the 8 PM tablet the patient would get a double dose. If nobody owned the 8 PM tablet it would be missed. The duty chart on the wall prevents both.
> 
> **The duty chart is the set of role cards. A double dose is an overlap. A missed dose is a gap. Calling the doctor about an unusual reading is escalation.**

---

## 2. A Real Story: The Discount Given Twice

Bathinda sits in the cotton belt of Punjab. Farmers there buy seed and fertiliser on credit from local dealers and pay after the harvest.

### 2.1 The Setup

A seed and fertiliser dealer in Bathinda had a team of three agents for farmer orders. Owner Jaswinder Brar wanted orders taken on WhatsApp at any hour. Developer Simran Dhillon built an order agent and a stock agent and a billing agent. Each prompt described its job in a few loose lines.

### 2.2 What Went Wrong

The order agent's prompt said to offer the 2 percent early season discount. The billing agent's prompt said to apply discounts on the bill. So both did it and big orders got the discount twice. Across the season that cost the dealer a few thousand rupees.

A worse problem stayed hidden for weeks. No prompt mentioned the credit limit. One farmer with a limit of Rs 1 lakh ordered 40 bags of DAP and his credit reached about Rs 1.22 lakh. Jaswinder found out only when he checked the ledger after the season.

![The order agent gives 2 percent off and the billing agent gives 2 percent off so the discount is given twice. The credit limit check is owned by nobody so credit is given past the limit](../images/aad-agent-roles-and-responsibilities/overlap-gap.png)

*One task had two owners and another had none. Neither showed up as an error.*

### 2.3 Writing Real Role Cards

Simran replaced the loose lines with a role card for each agent.

> 💡 **Step by Step**
> 
> - She listed every task in an order from start to finish.
> - Each task got exactly one owner. The discount and the credit check went to the billing agent.
> - Each card said what the agent must not do such as giving a discount outside billing.
> - A credit over the limit was marked as a reason to hold the order for Jaswinder.
> - Code checked the cards at startup and refused to run if a task had no owner or two owners.

---

## 3. Writing a Role Card

A good role card is short and specific. Here is one for the billing agent.

| Part | What It Says | Billing Agent Example |
|---|---|---|
| Purpose | Why the agent exists in one line | Turn a confirmed order into a correct bill |
| Owns | Tasks only this agent does | Discount and credit check and the bill |
| Does not own | Nearby tasks it must leave alone | Taking the order or changing stock |
| Inputs | What it receives | Items and quantity and farmer ID |
| Outputs | What it hands back | A bill or a held order with a reason |
| Tools | What it may call | Price list and credit ledger |
| Done when | How it knows it has finished | The bill is saved or the order is held |
| Escalate when | When a person must decide | Credit would pass the limit |

- **Name the neighbours:** Saying what the agent does not own stops it from drifting into nearby work.
- **Use verbs:** Write make the bill and not handle billing matters.
- **Keep it in one place:** The same card feeds the prompt and the checks in code.

Frameworks ask for the same parts under other names. CrewAI defines each agent with a role and a goal and a backstory and a list of tools. In the OpenAI Agents SDK you give each agent its instructions and its tools and the agents it may hand work to. Whatever the framework calls them the role card is the source. Write it first and fill the framework fields from it.

---

## 4. One Owner for Every Task

Overlaps and gaps are easy to find if you list the tasks first and the agents second.

![Each task goes to a count of its owners. Zero owners is a gap where nobody does it. One owner is good. Two or more owners is an overlap where it is done twice](../images/aad-agent-roles-and-responsibilities/owner-check.png)

*Every task should land in the middle box.*

- **List tasks from start to finish:** Walk through a real order and write down every step.
- **Assign each task once:** If two agents need the result one owns it and the other reads it.
- **Check in code:** Run the owner count when the system starts. A wrong card should stop the system.
- **Recheck after changes:** A new tool or a new agent is the most common source of a fresh overlap.

---

## 5. Enforcing Roles in Code

A role written only in a prompt is a request. A model can still drift outside it. Code can make the limit firm.

- **Tool access:** Give each agent only the tools of the tasks it owns. The order agent should not be able to call the discount tool.
- **Fixed outputs:** Ask each agent for a fixed shape such as a bill or a held order with a reason.
- **Action guards:** Check in code that an action matches the caller's role before it runs.
- **Escalation paths:** Give the agent a clear way to hold work for a person instead of guessing.

> **Golden Rule**
> 
> Enforce roles through tool access and not only through words in a prompt. An agent that cannot call the discount tool cannot give a second discount.

---

## 6. Check Role Cards in Python

This example checks two sets of role cards for overlaps and gaps. It then runs the same order through both. The agents follow their cards in order so you can see the effect of each mistake.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
TASKS = ["take order", "check stock", "apply discount", "check credit limit", "make bill"]

OLD_ROLES = {
    "order agent": ["take order", "apply discount"],
    "stock agent": ["check stock"],
    "billing agent": ["apply discount", "make bill"],
}
NEW_ROLES = {
    "order agent": ["take order"],
    "stock agent": ["check stock"],
    "billing agent": ["apply discount", "check credit limit", "make bill"],
}

FARMER = {"id": "F-210", "credit_limit": 100000, "credit_used": 70000}
ORDER = {"item": "DAP", "bags": 40, "price": 1350}


def check_roles(roles):
    problems = []
    for task in TASKS:
        owners = [agent for agent, tasks in roles.items() if task in tasks]
        if not owners:
            problems.append(f"gap: nobody owns {task}")
        elif len(owners) > 1:
            problems.append(f"overlap: {task} is owned by {' and '.join(owners)}")
    return problems


def process(roles):
    amount = ORDER["bags"] * ORDER["price"]
    steps = []
    for agent, tasks in roles.items():
        for task in tasks:
            if task == "apply discount":
                amount = round(amount * 0.98)
                steps.append(f"{agent:<14} gave 2 percent off -> Rs {amount:,}")
            elif task == "check credit limit":
                after = FARMER["credit_used"] + amount
                if after > FARMER["credit_limit"]:
                    steps.append(f"{agent:<14} credit would reach Rs {after:,} over the limit of Rs {FARMER['credit_limit']:,}")
                    steps.append(f"{agent:<14} held the order for the owner to approve")
                    return steps
                steps.append(f"{agent:<14} credit is within the limit")
            elif task == "make bill":
                steps.append(f"{agent:<14} made a credit bill of Rs {amount:,}")
            else:
                steps.append(f"{agent:<14} did {task}")
    return steps


for name, roles in [("old role cards", OLD_ROLES), ("new role cards", NEW_ROLES)]:
    print(f"== {name}")
    for problem in check_roles(roles) or ["every task has exactly one owner"]:
        print(f"  check  {problem}")
    print(f"  order  {ORDER['bags']} bags of {ORDER['item']} at Rs {ORDER['price']:,} for farmer {FARMER['id']}")
    for step in process(roles):
        print(f"    {step}")
    print()
```

### 6.2 What You Will See

Save the file as role_cards.py and run `python role_cards.py`.

```text
== old role cards
  check  overlap: apply discount is owned by order agent and billing agent
  check  gap: nobody owns check credit limit
  order  40 bags of DAP at Rs 1,350 for farmer F-210
    order agent    did take order
    order agent    gave 2 percent off -> Rs 52,920
    stock agent    did check stock
    billing agent  gave 2 percent off -> Rs 51,862
    billing agent  made a credit bill of Rs 51,862

== new role cards
  check  every task has exactly one owner
  order  40 bags of DAP at Rs 1,350 for farmer F-210
    order agent    did take order
    stock agent    did check stock
    billing agent  gave 2 percent off -> Rs 52,920
    billing agent  credit would reach Rs 122,920 over the limit of Rs 100,000
    billing agent  held the order for the owner to approve
```

### 6.3 How the Code Works

1. **TASKS.** Every task in an order from start to finish.
2. **OLD_ROLES and NEW_ROLES.** The loose cards and the fixed cards.
3. **check_roles.** Counts the owners of each task and reports gaps and overlaps.
4. **process.** Each agent runs the tasks on its card. A credit over the limit holds the order.

Look at the old cards. The check found both problems before any order ran. The run then shows the discount applied twice and a credit bill made with no limit check. With the new cards the discount is given once and the order is held for the owner.

### 6.4 Try These Changes Yourself

1. Raise the farmer's credit limit to Rs 1,50,000 and see the bill go through.
2. Add a task called send reminder and see the check report a gap.
3. Make the program stop before processing when check_roles finds a problem.

---

## 7. Common Mistakes

Role mistakes rarely cause errors. They cause wrong results that look normal.

### 7.1 Mistakes Teams Make

- Describing roles in vague words like handle billing matters.
- Never saying which tasks an agent must leave alone.
- Giving the same action tool such as the discount tool to several agents. Read only tools like a price list can be shared.
- Assigning agents first and finding the tasks later.
- Keeping role cards only in prompts with no check in code.
- Leaving no escalation path so agents guess at the limits.

> **Golden Rule**
> 
> List every task before you write any agent. Each task needs exactly one owner and the check should run in code.

---

## 8. Interview Questions

These questions check whether you can divide work between agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a role card? | A short description of an agent's job and its limits. |
| What is an overlap? | Two agents that both own a task so it can be done twice. |
| What is a gap? | A task no agent owns so it is never done. |
| How do you find overlaps and gaps? | List every task and count its owners in code. |
| How do you enforce a role? | Limit tool access and check actions in code. |
| When should an agent escalate? | When a decision is outside the limits on its card. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every agent needs a role card with its limits.
- Say what each agent owns and what it does not own.
- Each task needs exactly one owner.
- Check the cards in code and enforce them with tool access.
- Give agents a clear way to escalate.

### 9.2 What Comes Next

Clear roles make it possible to build agents that are very good at one thing. The next lesson **Specialized Agents** shows how to build them.

