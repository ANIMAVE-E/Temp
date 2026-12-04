# Planning Under Constraints

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-planning-under-constraints

Real plans must fit inside limits. A truck carries only so many tonnes. A driver may drive only so many hours. A budget has a ceiling and a hall has a fixed number of seats. Some limits can never be broken. Others are wishes that are nice to meet when possible. An agent that plans without respecting these limits writes plans that look fine on paper and fail on the road.

![Planning under constraints. The goal comes with hard rules and soft wishes. The agent searches for plans that keep every hard rule. If it finds some it picks the one that best meets the wishes. If it finds none it explains which rule blocks and asks a person](../images/aad-planning-under-constraints/overview.png)

*Hard rules decide what is allowed. Soft wishes decide which allowed plan is best.*

In this lesson you will separate hard rules from soft wishes and search for the best plan that keeps every hard rule. You will also check a plan written by a model and explain clearly when no plan can fit.

---

## 1. Understanding Constraints

Constraint planning has its own vocabulary. These words appear throughout the lesson.

- **Hard constraint:** A rule that must never be broken. Truck capacity and legal driving hours and permits.
- **Soft constraint:** A wish that is good to meet but can be dropped. A customer's favourite driver.
- **Valid plan:** A plan that keeps every hard constraint.
- **Cost:** A number that scores how well a valid plan meets the soft wishes. Lower is better.
- **Search:** Trying combinations in a careful order and dropping any branch the moment it violates a limit.
- **No valid plan:** The situation where every combination breaks some hard rule. The agent must explain and ask.

> 💡 **Think of It Like This**
> 
> Think of a family in Salem planning seating for a wedding reception in a hall that holds 300 people. The fire safety limit of 300 is not open to debate. Seating each branch of the family together and keeping two quarrelling uncles apart are wishes.
> 
> The family first makes sure nobody is turned away and nobody sits in an aisle. Then they try to meet as many wishes as possible. If 340 people confirm they do not squeeze in 40 extra chairs. They call the elders and decide together.
> 
> **The hall limit is a hard constraint. Seating families together is a soft one. Calling the elders is what an agent should do when no valid plan exists.**

---

## 2. A Real Story: The Sago Trucks

Salem has many sago factories that send bags of sago to wholesalers across South India every day.

### 2.1 The Setup

Ganesh runs a transport company in Salem with three trucks of different sizes. Each morning the agent assigns the day's orders to trucks. Every order is a round trip from Salem. Only two trucks have permits to enter Karnataka. Company rules say no driver may drive more than 12 hours in a day.

### 2.2 What Went Wrong

The first agent let the model write the day's plan directly. The plans read well but broke rules. One put 7 tonnes on a 5 tonne truck. One sent the truck without a permit to Bengaluru where it was fined at the border. Another gave a driver 13 hours on the road. On a busy day the model simply stretched hours to fit everything in.

### 2.3 Hard Rules in Code

Ganesh's team wrote the hard rules as code. The agent now searches only plans that keep every rule and picks the cheapest among them. A plan from the model is still welcome but it must pass the same checks. When nothing fits the agent explains why and asks Ganesh.

![Comparison of a plan written by the model which overloaded a small truck and sent a truck without a permit to Bengaluru and gave a driver 13 hours against a plan found by a checked search where every load fits and Bengaluru goes on a permitted truck and no driver drives more than 12 hours](../images/aad-planning-under-constraints/truck-compare.png)

*The checked search kept every hard rule. It dropped one soft wish and said so.*

> 💡 **Step by Step**
> 
> - The model's plan is checked first. It fails three hard rules so it is rejected.
> - The search places the longest order first. Chennai needs 9 tonnes so only T1 can take it.
> - Bengaluru needs a permit and 7 tonnes. T1 would go over 12 hours so it goes on T2.
> - The smaller orders fill the remaining hours on each truck.
> - Coimbatore prefers Murugan on T2. Bengaluru must already be on T2 and the two together would give Murugan 15 hours. The wish is dropped.
> - An urgent Madurai order arrives. Orders now need 42 hours and the trucks give only 36 so the agent asks Ganesh.

---

## 3. Hard Rules and Soft Wishes

Deciding which limits are hard is a business decision. The agent must never make that call on its own.

| Constraint | Hard or Soft | Why |
|---|---|---|
| Truck capacity | Hard | Overloading is illegal and unsafe |
| Driver hours | Hard | Tired drivers cause accidents |
| Interstate permit | Hard | Trucks without permits are fined or stopped |
| Favourite driver for a customer | Soft | Nice for the relationship but not required |
| Fewest trucks used | Soft | Saves money but a fourth truck is allowed |

Soft wishes are turned into costs. Each truck used costs 4000 rupees and each missed preference costs 1500 rupees in the example. The agent then picks the valid plan with the lowest total. Changing these numbers changes what the agent cares about most.

> **Golden Rule**
> 
> An agent may drop a soft wish when it must. It may never break a hard rule without a person saying yes.

---

## 4. Searching for a Plan

With a handful of orders the agent can try combinations one by one. The trick is to stop exploring a branch the moment it breaks a hard rule.

![Search tree. The longest order Chennai goes first. T2 and T3 are too small so only T1 is explored. The next order Bengaluru cannot go on T1 because it would pass 12 hours and cannot go on T3 because it lacks a permit so only T2 is explored. The search carries on with the remaining orders](../images/aad-planning-under-constraints/search.png)

*Red branches are cut at once. Only blue branches are explored further.*

Placing the hardest orders first makes the search much faster because the tightest choices are settled early. For larger problems teams use a constraint solver such as the CP-SAT solver in Google OR-Tools. The model can help turn a messy request into the solver's inputs but the solver finds the plan. Either way the rules live in code.

When no valid plan exists a good agent says exactly why with numbers. Orders need 42 hours and three trucks give 36. That message lets the owner choose between hiring a truck and moving an order to tomorrow.

---

## 5. Build a Constraint Planner in Python

Here is Ganesh's planner. It checks a model's plan and searches for the cheapest valid plan and explains when nothing fits. All costs are example numbers.

### 5.1 The Full Code

```python
MAX_HOURS = 12
TRUCK_DAY_COST = 4000
MISSED_PREFERENCE_COST = 1500

TRUCKS = {
    "T1": {"tonnes": 10, "permit": True, "driver": "Selvam"},
    "T2": {"tonnes": 7, "permit": True, "driver": "Murugan"},
    "T3": {"tonnes": 5, "permit": False, "driver": "Arun"},
}

ORDERS = {
    "Chennai": {"tonnes": 9, "hours": 10, "interstate": False},
    "Bengaluru": {"tonnes": 7, "hours": 8, "interstate": True},
    "Coimbatore": {"tonnes": 3, "hours": 7, "interstate": False, "prefers": "T2"},
    "Erode": {"tonnes": 4, "hours": 3, "interstate": False},
    "Dharmapuri": {"tonnes": 5, "hours": 3, "interstate": False},
    "Namakkal": {"tonnes": 3, "hours": 2, "interstate": False},
}


def hard_problems(order, truck, hours_used):
    o, t = ORDERS[order], TRUCKS[truck]
    problems = []
    if o["tonnes"] > t["tonnes"]:
        problems.append(f"{order} needs {o['tonnes']} t but {truck} carries {t['tonnes']} t")
    if o["interstate"] and not t["permit"]:
        problems.append(f"{order} needs an interstate permit which {truck} lacks")
    if hours_used + o["hours"] > MAX_HOURS:
        problems.append(f"{truck} would drive {hours_used + o['hours']} hours which is over {MAX_HOURS}")
    return problems


def soft_cost(plan):
    used = {truck for truck in plan.values()}
    missed = [o for o, t in plan.items() if ORDERS[o].get("prefers", t) != t]
    return len(used) * TRUCK_DAY_COST + len(missed) * MISSED_PREFERENCE_COST, missed


def search(orders):
    order_list = sorted(orders, key=lambda o: -ORDERS[o]["hours"])
    best = {"cost": None, "plan": None}
    tried = [0]

    def place(i, plan, hours):
        if i == len(order_list):
            cost, _ = soft_cost(plan)
            if best["cost"] is None or cost < best["cost"]:
                best["cost"], best["plan"] = cost, dict(plan)
            return
        order = order_list[i]
        for truck in TRUCKS:
            tried[0] += 1
            if not hard_problems(order, truck, hours[truck]):
                plan[order] = truck
                hours[truck] += ORDERS[order]["hours"]
                place(i + 1, plan, hours)
                hours[truck] -= ORDERS[order]["hours"]
                del plan[order]

    place(0, {}, {t: 0 for t in TRUCKS})
    return best["plan"], best["cost"], tried[0]


def check(plan):
    hours, problems = {t: 0 for t in TRUCKS}, []
    for order, truck in plan.items():
        problems += hard_problems(order, truck, hours[truck])
        hours[truck] += ORDERS[order]["hours"]
    return problems


def show(plan):
    for truck in TRUCKS:
        loads = [o for o, t in plan.items() if t == truck]
        hours = sum(ORDERS[o]["hours"] for o in loads)
        print(f"  {truck} {TRUCKS[truck]['driver']:<8} {hours:>2} h  {', '.join(loads)}")


model_plan = {"Chennai": "T1", "Bengaluru": "T3", "Coimbatore": "T2", "Erode": "T1", "Dharmapuri": "T2", "Namakkal": "T3"}
print("Plan suggested by a model")
for problem in check(model_plan):
    print("  breaks a hard rule:", problem)

plan, cost, tried = search(list(ORDERS))
print(f"\nBest plan found after {tried} tries")
show(plan)
_, missed = soft_cost(plan)
print(f"  cost Rs {cost}")
for order in missed:
    print(f"  {order} wanted {ORDERS[order]['prefers']} but that would break a hard rule so the preference is dropped")

ORDERS["Madurai"] = {"tonnes": 4, "hours": 9, "interstate": False}
plan, cost, tried = search(list(ORDERS))
need = sum(o["hours"] for o in ORDERS.values())
print("\nUrgent Madurai order added")
if plan is None:
    print(f"  no plan fits. Orders need {need} hours and three trucks give {MAX_HOURS * len(TRUCKS)}")
    print("  hours per driver is a hard rule so the agent will not stretch it")
    print("  asking Ganesh: hire a fourth truck for Rs 9000 or move one order to tomorrow")
```

### 5.2 What You Will See

Save the file as `truck_planner.py` and run `python truck_planner.py`.

```text
Plan suggested by a model
  breaks a hard rule: Bengaluru needs 7 t but T3 carries 5 t
  breaks a hard rule: Bengaluru needs an interstate permit which T3 lacks
  breaks a hard rule: T1 would drive 13 hours which is over 12

Best plan found after 24 tries
  T1 Selvam   12 h  Chennai, Namakkal
  T2 Murugan  11 h  Bengaluru, Erode
  T3 Arun     10 h  Coimbatore, Dharmapuri
  cost Rs 13500
  Coimbatore wanted T2 but that would break a hard rule so the preference is dropped

Urgent Madurai order added
  no plan fits. Orders need 42 hours and three trucks give 36
  hours per driver is a hard rule so the agent will not stretch it
  asking Ganesh: hire a fourth truck for Rs 9000 or move one order to tomorrow
```

### 5.3 How the Code Works

1. **hard_problems.** Lists every hard rule an assignment would violate. Capacity and permit and driving hours.
2. **soft_cost.** Scores a valid plan by trucks used and missed driver preferences.
3. **search.** Places orders longest first and tries each truck. It goes deeper only when no hard rule breaks.
4. **check.** Runs the same hard rules over a plan written by the model.
5. **No plan found.** When search returns nothing the agent compares the hours needed with the hours available and asks a person.

### 5.4 Try These Changes Yourself

1. Give T3 a permit and see whether Coimbatore can now get Murugan.
2. Raise `MISSED_PREFERENCE_COST` to 20000 and check whether the plan changes.
3. Add a fourth truck T4 and confirm the Madurai order now fits.

---

## 6. Common Mistakes

Constraint mistakes usually come from letting rules live only in a prompt.

### 6.1 Mistakes Teams Make

- Writing hard rules only in the prompt and trusting the model to follow them.
- Treating every wish as a hard rule so no plan is ever valid.
- Quietly stretching a hard limit to make the day fit.
- Saying no plan fits without saying which rule blocks it.
- Letting the agent decide on its own which rules are hard.

> **Golden Rule**
> 
> Keep every hard rule in code and check every plan against it. A prompt can remind the model but only code can enforce a limit.

---

## 7. Interview Questions

Constraint planning appears in scheduling and routing and resource allocation questions.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the difference between hard and soft constraints? | Hard ones must never break. Soft ones are wishes scored as costs. |
| How do you pick between valid plans? | Give soft wishes a cost and pick the lowest total. |
| Why place the tightest tasks first in a search? | Hard choices are settled early so bad branches are cut sooner. |
| Should a model enforce hard limits? | No. The model can propose but code must check every plan. |
| What should an agent do when no plan fits? | Explain which limit blocks it with numbers and ask a person. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Separate hard rules from soft wishes.
- Keep hard rules in code and check every plan against them.
- Turn soft wishes into costs and pick the cheapest valid plan.
- Cut a search branch as soon as it breaks a hard rule.
- When nothing fits explain why with numbers and ask a person.

### 8.2 What Comes Next

The model proposed and the code checked. In the next lesson **Planning and Execution Separation** you will see why keeping planning and doing apart makes agents safer.

