# Handling Incomplete Plans

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-incomplete-plans

Users rarely give every detail up front. They say what they want in a sentence and leave the rest for later. The agent then has a plan with holes in it. It can guess the missing details or flood the user with questions or freeze until everything is known. All three go badly. A better way is to sort the missing details. Ask only what blocks progress. Use safe defaults for small things and say so. Leave the rest until it is needed and run every step that can run now.

![Handling a request with gaps. Find the missing details and sort each one. Details that must be asked are asked only when they block the next step. Safe defaults are used and the user is told. Details needed later are asked when that step comes up](../images/aad-handling-incomplete-plans/overview.png)

*Sort every missing detail. Ask only what blocks the next step.*

In this lesson you will build an agent that makes progress on an incomplete plan without guessing what matters. You will see it ask two questions at once and use two defaults and leave one question for later.

---

## 1. Understanding Incomplete Plans

A plan is incomplete when some steps need details nobody has given yet. These words describe how to deal with that.

- **Gap:** A detail a step needs that the agent does not have. Such as the number of chairs.
- **Blocking detail:** A gap that stops the very next step. It must be asked now.
- **Safe default:** A sensible value for a low risk detail that the agent can use while telling the user.
- **Later detail:** A gap needed only by a step far ahead. Asking it now only adds noise.
- **Progressive detail:** Filling in the plan step by step as answers arrive instead of all at once.

> 💡 **Think of It Like This**
> 
> Think of a tailor in Bareilly taking an order for a kurta. The tailor takes your measurements on the spot because no cutting can start without them. The collar style is assumed to be the usual one unless you say otherwise and the tailor tells you so.
> 
> The choice of buttons is asked at the trial fitting a week later. Nobody asks about buttons before the cloth is even cut.
> 
> **Measurements are a blocking detail. The usual collar is a safe default that is said out loud. The buttons are a later detail.**

---

## 2. A Real Story: The Dining Set Order

Bareilly is known for cane furniture. Many workshops now take custom orders over WhatsApp.

### 2.1 The Setup

Nadeem runs a cane furniture workshop in Bareilly. His agent handles WhatsApp orders from enquiry to delivery. Customers usually start with a single line such as wanting a dining set before a festival.

### 2.2 What Went Wrong

The first version asked nine questions one after another before doing anything. Many customers stopped replying halfway. The next version guessed instead. It assumed four chairs and a teak finish for one customer who wanted six cane chairs. The set had to be remade and Nadeem lost the profit on that order.

### 2.3 Sort Then Act

Nadeem's team made the agent sort every missing detail. Chair count and budget block the quote so both go in a single question message. Material and finish have safe defaults that the agent states. The address is needed only for delivery so it waits. Meanwhile it looks up workshop slots because that step needs only the date.

![WhatsApp chat where the customer asks for a cane dining set before Diwali. The agent looks for free build slots and asks two questions in one message about chairs and budget while stating the default material and finish. The customer replies with six chairs and 45000 rupees. The agent makes the quote and orders cane and schedules the build and asks for the address only at the end](../images/aad-handling-incomplete-plans/order-chat.png)

*Two questions together and two stated defaults. The address waits until it is needed.*

> 💡 **Step by Step**
> 
> - The customer gives only the item and the deadline.
> - The agent checks workshop slots because that step needs only the date.
> - The quote needs chairs and budget so the agent asks both in one message.
> - Material and finish use safe defaults and the agent says so in the same message.
> - The customer answers. The agent makes the quote and orders cane and schedules the build.
> - Only now does the agent ask for the address because delivery is the next step.

---

## 3. Sorting Missing Details

The sort depends on what a wrong guess would cost and when the detail is needed.

| Detail | Sort | Why |
|---|---|---|
| Number of chairs | Ask now | A wrong guess means remaking the whole set |
| Budget | Ask now | Money is never guessed |
| Material | Safe default | Cane with a sheesham frame is what most customers choose |
| Finish | Safe default | Natural polish is easy to change before building |
| Delivery address | Ask later | Needed only for the last step |

Some things are never defaulted. Sizes and quantities and money and addresses and anything legal fall in this group. A wrong guess there costs far more than one extra question. Defaults are fine for small choices that are easy to change and only when the user is told.

LLM agents have a special habit here. When a tool needs an argument the user never gave the model will often fill in a value that merely sounds right. Ask for six chairs and it may still pass four if the conversation is long. Mark such fields as required in the tool schema and tell the model to ask when they are missing. Then keep a short list of never guess fields in code and check that each value really came from the customer's messages before the step runs.

> **Golden Rule**
> 
> Never guess details that are costly to get wrong. Ask for them together in one message and use defaults only for small choices you state openly.

---

## 4. Running What You Can

An incomplete plan is not a stopped plan. Steps whose details are known can run while the agent waits for answers.

![Step status for the dining set order. Check workshop slots is done. Make quote waits for seats and budget. Order cane and schedule build come after the quote. Book delivery needs the address later](../images/aad-handling-incomplete-plans/step-status.png)

*One step done and the next waiting for two answers. Delivery waits for the address.*

Waiting also needs limits. If the customer does not reply within a day the agent sends one gentle reminder. Workshop slots are held for two days and then released. When answers arrive the plan fills in and the waiting steps run.

---

## 5. Build an Incomplete Plan Handler in Python

Here is Nadeem's agent over three turns. It fills safe defaults and runs every step it can. It asks only what blocks the next step and saves other questions for later.

### 5.1 The Full Code

```python
INPUTS = {
    "deliver_by": {"kind": "ask", "question": "By which date do you need it?"},
    "seats": {"kind": "ask", "question": "How many chairs do you need?"},
    "budget": {"kind": "ask", "question": "What budget do you have in mind?"},
    "material": {"kind": "default", "value": "cane with a sheesham frame"},
    "finish": {"kind": "default", "value": "natural polish"},
    "address": {"kind": "ask", "question": "What is the delivery address?"},
}

PLAN = [
    ("check_workshop_slots", ["deliver_by"]),
    ("make_quote", ["seats", "material", "finish", "budget"]),
    ("order_cane", ["seats", "material"]),
    ("schedule_build", ["seats", "deliver_by"]),
    ("book_delivery", ["address", "deliver_by"]),
]


def fill_defaults(facts):
    added = []
    for name, rule in INPUTS.items():
        if rule["kind"] == "default" and name not in facts:
            facts[name] = rule["value"]
            added.append(f"{name} = {rule['value']}")
    return added


def advance(facts, done):
    ran = []
    for step, needs in PLAN:
        if step in done:
            continue
        missing = [n for n in needs if n not in facts]
        if missing:
            break
        done.append(step)
        ran.append(step)
    return ran


def questions_now(facts, done):
    pending = [needs for step, needs in PLAN if step not in done]
    if not pending:
        return [], []
    now = [n for n in pending[0] if n not in facts]
    later = []
    for needs in pending[1:]:
        for n in needs:
            if n not in facts and n not in now and n not in later:
                later.append(n)
    return now, later


def turn(label, facts, done):
    print(label)
    ran = advance(facts, done)
    print("  ran:", ", ".join(ran) or "nothing yet")
    blocking, later = questions_now(facts, done)
    if blocking:
        print("  ask in one message:", " ".join(INPUTS[n]["question"] for n in blocking))
    if later:
        print("  will ask later:", ", ".join(later))
    if not blocking and not later:
        print("  plan complete")


facts = {"deliver_by": "2026-11-05", "item": "dining set"}
done = []
print("Customer: I want a cane dining set for my new flat before Diwali\n")
print("Defaults used and told to the customer:", "; ".join(fill_defaults(facts)))
turn("\nTurn 1", facts, done)

facts.update({"seats": 6, "budget": 45000})
turn("\nTurn 2 after the customer says 6 chairs and Rs 45000", facts, done)

facts["address"] = "Flat 304 Green Park Apartments Bareilly"
turn("\nTurn 3 after the customer shares the address", facts, done)
```

### 5.2 What You Will See

Save the file as `furniture_order.py` and run `python furniture_order.py`.

```text
Customer: I want a cane dining set for my new flat before Diwali

Defaults used and told to the customer: material = cane with a sheesham frame; finish = natural polish

Turn 1
  ran: check_workshop_slots
  ask in one message: How many chairs do you need? What budget do you have in mind?
  will ask later: address

Turn 2 after the customer says 6 chairs and Rs 45000
  ran: make_quote, order_cane, schedule_build
  ask in one message: What is the delivery address?

Turn 3 after the customer shares the address
  ran: book_delivery
  plan complete
```

### 5.3 How the Code Works

1. **INPUTS.** Marks each detail as one to ask or one that has a safe default value.
2. **fill_defaults.** Adds the safe defaults and returns them so the agent can tell the customer.
3. **advance.** Runs steps in order until one is missing a detail. The steps here depend on each other so it stops at the first blocked one. When some steps are independent the agent should skip a blocked step and run the others.
4. **questions_now.** Splits missing details into those the next step needs now and those only later steps need.
5. **turn.** Runs what it can and then asks all blocking questions in one message.

### 5.4 Try These Changes Yourself

1. Change material from a default to a question and see how the first message changes.
2. Remove the deadline from the first message and see which step now waits.
3. Add a reminder that is sent when no answer arrives within one turn.

---

## 6. Common Mistakes

Agents handle missing details badly in a few familiar ways.

### 6.1 Mistakes Teams Make

- Asking every possible question before doing anything.
- Asking questions one at a time across many messages.
- Guessing sizes or money or addresses to avoid asking.
- Using defaults without telling the user.
- Stopping all work while waiting for one answer.

> **Golden Rule**
> 
> Ask blocking questions together in one message. Each extra message is another chance for the user to stop replying.

---

## 7. Interview Questions

These questions check whether an agent can make progress without inventing facts.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What makes a plan incomplete? | Some steps need details that have not been given yet. |
| How do you decide what to ask now? | Ask the missing details that the next step needs. |
| When is a default acceptable? | For low risk choices that are easy to change and only when the user is told. |
| What should never be guessed? | Sizes and quantities and money and addresses and legal details. |
| Why keep running steps while waiting? | Work that needs no answer can finish so the user waits less. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Sort each gap into ask now or safe default or ask later.
- Put all blocking questions into a single message.
- Use defaults only for small choices and say so.
- Never guess costly details such as size and money.
- Run every step whose details are known.

### 8.2 What Comes Next

You now have every piece of a planning agent. In the final lesson **Building a Planning Agent** you will put them together into one working agent.

