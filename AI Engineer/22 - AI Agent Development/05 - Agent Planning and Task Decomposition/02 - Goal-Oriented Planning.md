# Goal-Oriented Planning

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-goal-oriented-planning

Some agents start with the first action they can think of and hope the goal appears at the end. Goal oriented agents start from the end instead. They write down what must be true when the work is finished and then ask what would make each part of it happen. This way every step in the plan exists for a reason and nothing is done that the goal does not need.

![Goal oriented planning loop. Start from the goal conditions and check whether anything is missing. If something is missing find an action that gives it and turn that action's needs into new subgoals. When nothing is missing run the plan forwards](../images/aad-goal-oriented-planning/overview.png)

*Work backwards from the goal until every need is already met. Then run the plan forwards.*

In this lesson you will describe a goal as a set of conditions and list for each action what it needs and what it gives. Then you will build a small planner that works backwards from the goal and checks its plan before running it.

---

## 1. Understanding Goal-Oriented Planning

Goal oriented planning uses a small set of ideas. Learn these and the rest of the lesson follows easily.

- **Goal state:** The facts that must be true at the end. Such as quality passed and papers filed and container booked.
- **Current state:** The facts that are true right now before the agent acts.
- **Precondition:** A fact an action needs before it can run. Packing crates needs parts that passed inspection.
- **Effect:** A fact an action makes true once it runs. Packing gives packed crates and a packing list.
- **Subgoal:** A missing precondition that the planner now has to bring about.
- **Backward chaining:** Starting from the goal and following preconditions back until everything needed already holds.

> 💡 **Think of It Like This**
> 
> Think of catching a 6 AM train from Rajkot station. You do not plan from the moment you wake up. You start from the train. To board at 6 you must reach the platform by 5:45. That means the auto must leave home at 5:15. To leave at 5:15 you must be ready by 5:10 so the alarm goes at 4:30.
> 
> Anything that does not help you board that train such as reading the newspaper never enters the plan. Your ticket is already on your phone so you skip printing it.
> 
> **Boarding the train is the goal. Each time you ask what has to happen first you find a precondition. Skipping the ticket printing is skipping a fact you already have.**

---

## 2. A Real Story: The Container at Mundra

Export orders have many paper and factory steps that must all line up before a ship sails.

### 2.1 The Setup

Harsh handles exports for an engineering company in Rajkot that makes diesel engine parts. Order 4471 is going to a buyer in Mombasa. Harsh asks the agent to ship the order. The parts are machined and the price is agreed but nothing else is done.

### 2.2 What Went Wrong

The first agent treated ship the order as a single action and booked a container straight away. Its truck reached Mundra port with crates that had not been inspected and with no shipping bill filed. The container sat at the port for four days and the company paid charges for every one of them.

### 2.3 Goal Written as Conditions

Harsh rewrote the goal as three facts. Parts passed quality. Export papers filed. Container booked. Each tool now says what it needs and what it gives. The agent starts from those three facts and works backwards to find the steps.

![The export planning agent works backwards in five rounds. Container booking needs packed crates and filed papers. Filing needs an invoice and a packing list. The invoice needs a confirmed price which is already agreed. The packing list needs inspected parts. Inspection needs machined parts which are already done. The final plan has five steps](../images/aad-goal-oriented-planning/export-chain.png)

*Every round asks what the missing fact needs. The chain stops at facts that already hold.*

> 💡 **Step by Step**
> 
> - The agent lists the three goal facts and sees that all three are missing.
> - For quality passed it finds `inspect_parts`. That needs machined parts which already exist.
> - For papers filed it finds `file_shipping_bill`. That needs an invoice and a packing list.
> - The invoice comes from `make_invoice` and the packing list from `pack_crates`.
> - For the container it finds `book_container` whose needs are now covered by earlier steps.
> - The agent plays the five steps forward on paper and confirms the goal is reached before calling any tool.

---

## 3. Goals as Conditions

A goal written as an instruction leaves the agent guessing when it is finished. A goal written as facts can be checked.

| Goal as an Instruction | Goal as Conditions |
|---|---|
| Ship the order | Quality passed and papers filed and container booked |
| Get the new shop ready | GST registered and bank account open and stock received |
| Sort out the refund | Refund approved and money sent and customer informed |
| Arrange the doctor visit | Slot booked and patient confirmed and reports shared |

Conditions also tell the agent what it can skip. The Rajkot parts were already machined so the plan never ordered steel or ran the machines again. An instruction gives no such hint.

> **Golden Rule**
> 
> Write every goal as facts that can be checked. If you cannot check a goal you cannot know when the agent is finished.

---

## 4. Working Backwards

There are two ways to search for a plan. Forward search starts from now and tries actions to see where they lead. Backward search starts from the goal and only looks at actions that give a missing fact.

![Backward tree for the export goal. The goal shipment booked comes from book container. Book container needs export docs filed from file shipping bill and packed from pack crates. File shipping bill needs invoice ready from make invoice and packing list ready from pack crates. Pack crates needs quality passed from inspect parts. Make invoice and inspect parts need facts the factory already has](../images/aad-goal-oriented-planning/backward-tree.png)

*Red is the goal and blue boxes are actions. Each arrow names the fact the action above it needs.*

Backward search wastes less effort when there are many tools and only a few of them help. A factory agent may have fifty tools but only five of them lead to a booked container. When one action gives two facts such as packed and a packing list the planner uses it once and both facts come along.

This way of describing actions by preconditions and effects is old. It comes from STRIPS. That planning system was built in 1971 at SRI International which was then called the Stanford Research Institute. Game developers later used the same idea as Goal Oriented Action Planning or GOAP to drive enemy characters in the 2005 game F.E.A.R. What is new with LLM agents is that the model can write these action descriptions and plans from plain language. The checking still works best in ordinary code like the planner below.

---

## 5. Letting the Model Plan Toward a Goal

You do not always write the planner by hand. Often you give the model the goal and the current facts and the list of actions and ask it for a plan. A prompt for that looks like the one below.

```text
Goal facts: quality_passed, export_docs_filed, shipment_booked
True now: raw_steel, parts_machined, price_confirmed
Actions:
  inspect_parts       needs parts_machined                     gives quality_passed
  pack_crates         needs quality_passed                     gives packed, packing_list_ready
  make_invoice        needs price_confirmed                    gives invoice_ready
  file_shipping_bill  needs invoice_ready, packing_list_ready  gives export_docs_filed
  book_container      needs packed, export_docs_filed          gives shipment_booked
Return the actions in order as a JSON list. Use only the actions above.
```

Models are good at this but they still slip. In the code below a model's plan skips inspection and books the container before the papers are filed. Playing the plan forward against the needs of each action stops at the first broken step. So the plan is rejected before any real tool runs. Once that step is fixed the same check would catch the late filing too.

> **Golden Rule**
> 
> Check every plan by playing it forward on paper before running it. A plan that fails on paper will fail in the real world too.

---

## 6. Build a Backward Planner in Python

Here is Harsh's planner. It works backwards from the three goal facts and then checks the plan by playing it forward. It also checks a plan that came from a model and shows what happens when a fact has no action that gives it.

### 6.1 The Full Code

```python
ACTIONS = {
    "order_steel": {"needs": [], "gives": ["raw_steel"]},
    "machine_parts": {"needs": ["raw_steel"], "gives": ["parts_machined"]},
    "inspect_parts": {"needs": ["parts_machined"], "gives": ["quality_passed"]},
    "pack_crates": {"needs": ["quality_passed"], "gives": ["packed", "packing_list_ready"]},
    "confirm_price": {"needs": [], "gives": ["price_confirmed"]},
    "make_invoice": {"needs": ["price_confirmed"], "gives": ["invoice_ready"]},
    "file_shipping_bill": {"needs": ["invoice_ready", "packing_list_ready"], "gives": ["export_docs_filed"]},
    "book_container": {"needs": ["packed", "export_docs_filed"], "gives": ["shipment_booked"]},
}

GOAL = ["quality_passed", "export_docs_filed", "shipment_booked"]


class PlanningError(Exception):
    pass


def plan_for(goal, state):
    known = set(state)
    plan, trail = [], []

    def achieve(fact, depth, chain):
        if fact in known:
            trail.append(f"{'  ' * depth}{fact}: already true")
            return
        if fact in chain:
            raise PlanningError(f"loop while trying to reach {fact}")
        makers = [name for name, a in ACTIONS.items() if fact in a["gives"]]
        if not makers:
            raise PlanningError(f"no action gives {fact}")
        action = makers[0]
        trail.append(f"{'  ' * depth}{fact}: missing so use {action}")
        for need in ACTIONS[action]["needs"]:
            achieve(need, depth + 1, chain | {fact})
        if action not in plan:
            plan.append(action)
            known.update(ACTIONS[action]["gives"])

    for fact in goal:
        achieve(fact, 0, frozenset())
    return plan, trail


def simulate(plan, state, goal):
    world = set(state)
    for step in plan:
        missing = [n for n in ACTIONS[step]["needs"] if n not in world]
        if missing:
            return f"{step} cannot run because {missing[0]} is not true"
        world.update(ACTIONS[step]["gives"])
    unmet = [g for g in goal if g not in world]
    return "goal reached" if not unmet else f"goal not reached because {unmet[0]} is missing"


for label, start in [("Parts already machined and price agreed", {"raw_steel", "parts_machined", "price_confirmed"}),
                     ("Fresh order with nothing done", set())]:
    plan, trail = plan_for(GOAL, start)
    print(label)
    print("\n".join("  " + line for line in trail))
    print("  plan:", " > ".join(plan))
    print("  check:", simulate(plan, start, GOAL))
    print()

model_plan = ["make_invoice", "pack_crates", "book_container", "file_shipping_bill"]
print("Plan suggested by a model")
print("  plan:", " > ".join(model_plan))
print("  check:", simulate(model_plan, {"raw_steel", "parts_machined", "price_confirmed"}, GOAL))

ACTIONS["file_shipping_bill"]["needs"].append("iec_code")
try:
    plan_for(GOAL, set())
except PlanningError as error:
    print("\nAfter the shipping bill starts needing an IEC code")
    print("  planner says:", error)
```

### 6.2 What You Will See

Save the file as `export_planner.py` and run `python export_planner.py`.

```text
Parts already machined and price agreed
  quality_passed: missing so use inspect_parts
    parts_machined: already true
  export_docs_filed: missing so use file_shipping_bill
    invoice_ready: missing so use make_invoice
      price_confirmed: already true
    packing_list_ready: missing so use pack_crates
      quality_passed: already true
  shipment_booked: missing so use book_container
    packed: already true
    export_docs_filed: already true
  plan: inspect_parts > make_invoice > pack_crates > file_shipping_bill > book_container
  check: goal reached

Fresh order with nothing done
  quality_passed: missing so use inspect_parts
    parts_machined: missing so use machine_parts
      raw_steel: missing so use order_steel
  export_docs_filed: missing so use file_shipping_bill
    invoice_ready: missing so use make_invoice
      price_confirmed: missing so use confirm_price
    packing_list_ready: missing so use pack_crates
      quality_passed: already true
  shipment_booked: missing so use book_container
    packed: already true
    export_docs_filed: already true
  plan: order_steel > machine_parts > inspect_parts > confirm_price > make_invoice > pack_crates > file_shipping_bill > book_container
  check: goal reached

Plan suggested by a model
  plan: make_invoice > pack_crates > book_container > file_shipping_bill
  check: pack_crates cannot run because quality_passed is not true

After the shipping bill starts needing an IEC code
  planner says: no action gives iec_code
```

### 6.3 How the Code Works

1. **ACTIONS.** Every action lists the facts it needs and the facts it gives.
2. **achieve.** Skips a fact that already holds. Otherwise it picks an action that gives the fact and first achieves that action's needs.
3. **chain.** Remembers the facts being worked on so a loop is reported instead of running forever.
4. **simulate.** Plays a plan forward and reports the first step whose needs are still missing.
5. **PlanningError.** Raised when nothing can produce a fact the plan needs such as the IEC code. A person must step in.

### 6.4 Try These Changes Yourself

1. Add `get_iec_code` that gives `iec_code` and confirm the planner works again.
2. Start from a state where the invoice is already ready and see which step disappears.
3. Add a second action that also gives `packed` and decide how the planner should choose between them.

---

## 7. Common Mistakes

Goal oriented agents go wrong when the goal or the action details are vague.

### 7.1 Mistakes Teams Make

- Treating a large goal such as ship the order as one action.
- Writing goals that cannot be checked such as make the customer happy.
- Leaving out preconditions so the planner orders steps that cannot run yet.
- Running a model's plan without playing it forward first.
- Planning again from zero and redoing work that is already finished.
- Picking the first action that gives a fact when a cheaper or safer one exists. When several actions give the same fact the planner needs a cost or a rule to choose.

> **Golden Rule**
> 
> Describe each action by what it needs and what it gives. The planner can only be as good as these descriptions.

---

## 8. Interview Questions

These questions check whether you can describe goals and actions in a form a planner can use.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is goal oriented planning? | Starting from the facts that must be true at the end and finding actions that make them true. |
| What are preconditions and effects? | Preconditions are what an action needs. Effects are what it makes true. |
| Why work backwards from the goal? | It only considers actions that help and skips facts that are already true. |
| How do you check a plan before running it? | Play it forward and confirm each step's needs are true when it starts. |
| What should happen when no action gives a needed fact? | Stop and tell a person instead of guessing. |
| Where does the precondition and effect model come from? | Classical AI planning such as STRIPS. Game AI uses the same idea as GOAP. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Write the goal as facts that can be checked.
- Describe each action by what it needs and what it gives.
- Work backwards from missing facts to find the steps.
- Skip facts that already hold.
- Play the plan forward before running any real tool.
- Hand over to a person when nothing can produce a needed fact.

### 9.2 What Comes Next

Some goals are too large for a short chain of actions. In the next lesson **Breaking Complex Tasks into Subtasks** you will split big goals into smaller pieces the agent can handle.

