# Building Custom Agents vs Using Frameworks

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-custom-agents-vs-using-frameworks

Once teams discover agent frameworks many of them use one for every agent. Others refuse to use any framework at all. Both habits waste money. A job that needs one model call does not need a team of agents. A job that waits days for approvals does not need its own home made checkpoint system. The right choice depends on the actual job of each agent.

![A new agent is checked for what it needs. One call and speed means write it by hand. Long waits with approvals and branches mean use a framework. A few tools and short chats mean a small loop or a light agent SDK](../images/aad-building-custom-agents-vs-using-frameworks/overview.png)

*Look at what the agent needs. The answer is different for different agents.*

This lesson compares building an agent by hand with building it on a framework. You will learn the signals that point each way and the hidden costs on both sides. At the end you will run a small decision helper in Python on three real agents.

---

## 1. Understanding the Choice

These words help when weighing the two paths.

- **Custom agent:** An agent whose loop and state and tool handling are your own code.
- **Framework agent:** An agent built on a library that provides that machinery.
- **Light agent SDK:** A small framework that gives a loop and tools and a few built in extras such as tracing and handoffs. The OpenAI Agents SDK is an example.
- **Lock in:** How hard it is to move away from a framework once you depend on it.
- **Abstraction cost:** The time lost when a framework hides something you need to see or change.

> 💡 **Think of It Like This**
> 
> Think of a family in Rajahmundry planning travel. For a ten minute trip to the market they walk or take an auto. Nobody books a tour package for that.
> 
> For a two week pilgrimage across four states with trains and hotels and a priest at each temple they book a tour operator. Doing all of that by phone themselves would take weeks and something would surely go wrong.
> 
> **Walking to the market is writing a small agent by hand. The tour operator is a framework. Using the tour operator for the market trip is using a heavy framework for a one call job.**

---

## 2. A Real Story: The Crew That Read Invoices

Rajahmundry on the Godavari is a hub for rice mills. Mills buy paddy from farmers and sell rice to traders across the south.

### 2.1 The Setup

A rice mill group in Rajahmundry built two agents. One reads supplier invoices and pulls out the amount and the GST number and the due date. The other runs paddy procurement. It collects offers from farmer groups and asks the manager to approve large purchases. Then it books lorries. A procurement run can wait two or three days for the manager.

### 2.2 What Went Wrong

The team liked a multi agent framework and used it for the invoice reader. Four agents passed each invoice between them. Each invoice took 9.4 seconds and cost Rs 3.10. That came to Rs 37,200 a month for 12,000 invoices. One model call could do the same job. The procurement agent went the other way. The team wrote it by hand to keep control. Every deploy wiped the approvals that were waiting and the resume code they wrote kept breaking.

![Comparison of two approaches. One choice for everything ran the invoice reader as a four agent crew at 9.4 seconds and Rs 37,200 a month and the hand built procurement agent lost approvals on restart. A choice for each agent made the invoice reader one model call by hand at 1.1 seconds and Rs 2,400 a month and moved procurement to a graph framework with built in checkpoints and approval pauses](../images/aad-building-custom-agents-vs-using-frameworks/choice-compare.png)

*Each agent needed its own answer.*

### 2.3 Choosing per Agent

Finance head Ravi Teja asked the team to decide for each agent on its own. They listed what each agent needs and scored it.

> 💡 **Step by Step**
> 
> - The invoice reader needs one model call and a fast reply. It is rewritten by hand in under a hundred lines.
> - It now takes 1.1 seconds and costs Rs 2,400 a month.
> - The procurement agent waits for people and needs approvals and has many branches. It moves to a graph framework.
> - Checkpoints and approval pauses now come from the framework.
> - A dealer question bot with two tools sits in the middle. The team keeps a small custom loop for it.
> - Business rules stay in plain functions so either path can call them.

---

## 3. Signals That Point Each Way

No single signal decides the question. Look at all of them together.

| Signal | Points Toward | Why |
|---|---|---|
| One model call does the job | By hand | There is no loop to manage |
| Replies must be very fast | By hand | Every layer adds time |
| Auditors must read every line | By hand | Framework code is large and changes often |
| Runs wait hours or days | Framework | Checkpoints and resume are hard to get right |
| Risky steps need approval | Framework | Interrupts and approvals come ready |
| Many branches and loops | Framework | Graphs make the flow clear |
| Several agents hand off work | Framework | Handoffs and shared state come ready |
| The team already knows a framework | Framework | Less to learn |

> **Golden Rule**
> 
> Decide for each agent on its own. One company can and often should use both paths.

---

## 4. Hidden Costs on Both Sides

Both paths have costs that do not show up on the first day.

![Building by hand means more code to write and keep but gives full control and no lock in. Using a framework means less plumbing to write but you accept its choices and its upgrades](../images/aad-building-custom-agents-vs-using-frameworks/costs.png)

*Hand code costs effort. A framework costs control. Pick the cost you can afford.*

- **Hand code grows:** Retries and timeouts and resume and tracing creep in one by one. Soon you have built a framework of your own with fewer tests.
- **Frameworks change:** Agent frameworks release new versions often. Upgrades can rename classes and change behaviour.
- **Frameworks hide things:** When something goes wrong you may need to read the framework's own code to understand why.
- **Frameworks pull you in:** Code written in a framework's style is hard to move to another.

A good middle path is to keep business logic in plain functions. Tools and rules and prompts live in your own modules. The framework only wires them together. **Framework Interoperability** covers this in more depth.

---

## 5. Build a Decision Helper in Python

This example scores three of the rice mill's agents against the signals and prints a suggestion with reasons. It also shows what the wrong choice cost for the invoice reader.

### 5.1 The Full Code

```python
RULES = [
    ("single_call", -3, "one model call does the whole job"),
    ("strict_latency", -1, "replies must come back in about a second"),
    ("audit_every_line", -1, "auditors must read every line that runs"),
    ("waits_for_people", 2, "runs pause for hours or days"),
    ("needs_approval", 1, "risky steps need a person to approve"),
    ("branching_steps", 1, "many steps with loops and branches"),
    ("several_agents", 1, "several agents hand work to each other"),
    ("team_knows_framework", 1, "the team already knows a framework"),
]

AGENTS = {
    "Invoice reader": {"single_call", "strict_latency"},
    "Paddy procurement agent": {"waits_for_people", "needs_approval", "branching_steps", "team_knows_framework"},
    "Dealer question bot": {"branching_steps", "audit_every_line"},
}


def decide(traits):
    score, reasons = 0, []
    for trait, weight, why in RULES:
        if trait in traits:
            score += weight
            reasons.append(f"{'+' if weight > 0 else ''}{weight} {why}")
    if score >= 2:
        verdict = "use a framework"
    elif score <= -2:
        verdict = "write it by hand"
    else:
        verdict = "a small custom loop or a light agent SDK"
    return score, verdict, reasons


for name, traits in AGENTS.items():
    score, verdict, reasons = decide(traits)
    print(f"{name}: score {score} so {verdict}")
    for line in reasons:
        print(f"  {line}")
    print()

COST = {"one model call": (1.1, 0.20), "four agent crew": (9.4, 3.10)}
print("Invoice reader on 12,000 invoices a month")
for way, (seconds, rupees) in COST.items():
    print(f"  {way:<16} {seconds:>4} s per invoice  Rs {rupees * 12000:>9,.0f} a month")
```

### 5.2 What You Will See

Save the file as `build_or_framework.py` and run `python build_or_framework.py`.

```text
Invoice reader: score -4 so write it by hand
  -3 one model call does the whole job
  -1 replies must come back in about a second

Paddy procurement agent: score 5 so use a framework
  +2 runs pause for hours or days
  +1 risky steps need a person to approve
  +1 many steps with loops and branches
  +1 the team already knows a framework

Dealer question bot: score 0 so a small custom loop or a light agent SDK
  -1 auditors must read every line that runs
  +1 many steps with loops and branches

Invoice reader on 12,000 invoices a month
  one model call    1.1 s per invoice  Rs     2,400 a month
  four agent crew   9.4 s per invoice  Rs    37,200 a month
```

### 5.3 How the Code Works

1. **RULES.** Each signal with a weight. Negative weights point toward hand code and positive ones toward a framework.
2. **AGENTS.** Three agents and the signals that apply to each.
3. **decide.** Adds the weights and turns the total into a suggestion with its reasons.
4. **COST.** The time and money per invoice for the two ways of building the invoice reader.

### 5.4 Try These Changes Yourself

1. Add the waits_for_people and needs_approval signals to the dealer question bot. Its score goes from 0 to 3 and the suggestion changes to a framework. Adding needs_approval alone only lifts it to 1 so the suggestion stays the same.
2. Add a signal for strict data residency that points toward hand code and give it a weight.
3. Score an agent you know from your own work.

---

## 6. Common Mistakes

Most mistakes come from making one choice for every agent.

### 6.1 Mistakes Teams Make

- Using a multi agent framework for a single call job.
- Hand writing checkpoints and approvals for long running agents.
- Choosing a framework because it is popular rather than because it fits.
- Mixing business rules into framework code so nothing can move.
- Never measuring the time and cost per run of each approach.
- Assuming hand code is always faster without checking.

> **Golden Rule**
> 
> Measure time and cost per run before and after any framework choice. Numbers settle arguments that opinions cannot.

---

## 7. Interview Questions

These questions check whether you can make a sensible build or buy decision for agents.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When should you build an agent by hand? | One call jobs or when speed and auditability matter most. |
| When does a framework clearly help? | Runs that wait for people or need approvals or branch a lot or use several agents. |
| What is the hidden cost of hand code? | It grows into your own untested framework. |
| What is the hidden cost of a framework? | Lock in and frequent upgrades and hidden behaviour. |
| How do you keep the choice reversible? | Keep tools and rules and prompts in plain functions outside framework code. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Make the choice agent by agent.
- One call jobs and strict speed point toward hand code.
- Long waits and approvals and branches point toward a framework.
- Both paths have hidden costs worth naming up front.
- Keep business logic in plain functions so the choice can change.

### 8.2 What Comes Next

The most widely used graph framework is LangGraph. The next lesson **LangGraph Fundamentals** shows how to build an agent as a state graph.

