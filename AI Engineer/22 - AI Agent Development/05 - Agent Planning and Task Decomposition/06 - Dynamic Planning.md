# Dynamic Planning

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-dynamic-planning

A plan is written with what the agent knows at the start. The world then keeps changing. Roads close and prices move and users change their minds. A dynamic planner expects such change. It plans what comes soon in detail and keeps the rest rough. It watches for news that matters and changes the plan when the news is important. Just as important it ignores news that does not matter so the plan does not change every few minutes.

![Dynamic planning loop. Plan the next steps in detail and act. When new information arrives check what it means. If the plan breaks or the goal changes plan again. If the new plan would only be a little better keep the current plan and carry on acting](../images/aad-dynamic-planning/overview.png)

*Replan when the plan breaks or the goal changes. Ignore small gains.*

This lesson shows when an agent should change its plan and when it should leave the plan alone. You will build a day planner that reacts to three pieces of news in three different ways.

---

## 1. Understanding Dynamic Planning

Dynamic planning uses a few ideas that help an agent change course without losing control.

- **Rolling horizon:** Only the next few steps are planned in detail. Later steps stay as a rough list until they come closer.
- **Replan trigger:** An event that makes the agent look at its plan again. Such as a closed road or a new request from the user.
- **Commitment:** Something already promised such as a booked taxi. Changing it has a cost.
- **Switching cost:** The trouble caused by changing the plan. Messages to send and bookings to cancel and people to confuse.
- **Margin:** How much better a new plan must be before the agent switches to it.

> 💡 **Think of It Like This**
> 
> Think of a map app on a drive from Siliguri to Gangtok. It tells you the next turn in exact detail. The rest of the route is only a line on the screen.
> 
> When a landslide blocks the highway it changes the route at once. When another road would save thirty seconds it does not keep flipping between them. That would make the drive confusing and stressful.
> 
> **The exact next turn is the rolling horizon. The landslide is a replan trigger. Ignoring the thirty second saving is the margin at work.**

---

## 2. A Real Story: A Day in the Hills

Tourist days in the hills of Sikkim change with the weather and with permits that open and close at short notice.

### 2.1 The Setup

Pema runs a travel desk in Gangtok. Her agent plans day trips for visiting families and sends the plan to the driver. One morning a family of five with a grandmother wants the best possible day around Gangtok.

### 2.2 What Went Wrong

The first agent wrote an exact plan for the whole day the night before. When Nathula permits closed in the morning it kept trying to book them. The team then made it react to every piece of news. After that it changed the plan for every weather update and rumour. One driver received five different plans before lunch.

### 2.3 Change Only When It Matters

Pema's team gave the agent clear rules. Plan the next two stops in detail. Look at the plan again when news arrives. Change it when the plan stops working or the family's needs change. For anything else switch only when the new plan is clearly better.

![The day trip agent through the morning. At six it plans Tsomgo Lake and Nathula Pass. At six thirty Nathula permits close so it swaps in Baba Mandir. At nine a festival at MG Marg would only reorder the day so the plan stays. At ten the grandmother feels unwell so the agent drops the high places and heads to town](../images/aad-dynamic-planning/trip-day.png)

*Two pieces of news changed the plan. One did not because it gained nothing.*

> 💡 **Step by Step**
> 
> - At 6 AM the agent plans Tsomgo Lake and Nathula Pass first because the road up closes at 1 PM.
> - At 6:30 Nathula permits close. The plan cannot run so the agent swaps in Baba Mandir.
> - At 9 a guide says MG Marg has a food festival. A new plan would visit the same places in a different order. The gain is zero so nothing changes.
> - At 10 the family finishes at Tsomgo Lake.
> - The grandmother feels unwell in the cold. The goal now rules out high places so Baba Mandir is dropped.
> - The agent plans MG Marg and Rumtek Monastery and Hanuman Tok and sends one clear update to the driver.

---

## 3. What Should Trigger a Replan

Not all news deserves a new plan. Sort each event by what it does to the current plan.

| Event | Does the Plan Still Run? | What the Agent Does |
|---|---|---|
| A place on the plan closes | No | Replan at once |
| The user changes what they want | No because the goal changed | Replan around the new goal |
| A step takes much longer than planned | Maybe | Recheck the times of later steps |
| A slightly better option appears | Yes | Keep the plan unless the gain beats the margin |
| The driver is ten minutes late | Yes | Keep the plan |

Commitments make the margin bigger. Cancelling a booked boat or a paid ticket costs money and trust. A plan that only touches steps that are not booked yet can switch more freely.

> **Golden Rule**
> 
> Replan when the plan can no longer run or the goal changes. For anything else switch only when the gain is clearly worth the trouble.

---

## 4. Plan the Near Steps in Detail

Detailed plans for far away steps are mostly wasted. By the time the agent gets there something will have changed.

![Rolling horizon. The next step and the step after have exact times and places. Later steps are only a rough list. The goal sits at the end](../images/aad-dynamic-planning/horizon.png)

*Two steps in full detail. The rest stays rough until it comes closer.*

Keeping later steps rough has two benefits. Changes are cheap because there is less to rewrite. The agent also avoids making promises such as exact times to people too early. Each time a step finishes the next rough step gets its details.

In an LLM agent the same split works well. Plain code watches for the replan triggers such as a closed place or a changed goal. Only when a trigger fires does the agent send the model the goal and the finished steps and the news and ask for a fresh plan. Code then compares the new plan with the old one using the margin. Asking the model to rethink the whole plan after every tool result wastes tokens and makes the plan jumpy in exactly the way Pema's second agent was.

---

## 5. Build a Dynamic Day Planner in Python

Here is Pema's planner. It builds the day from the places that are open and allowed. When news arrives it checks whether the current plan still runs and how much a new plan would gain.

### 5.1 The Full Code

```python
PLACES = {
    "Tsomgo Lake": {"value": 9, "hours": 3, "high": True},
    "Nathula Pass": {"value": 8, "hours": 3, "high": True},
    "Baba Mandir": {"value": 6, "hours": 2, "high": True},
    "Rumtek Monastery": {"value": 6, "hours": 2, "high": False},
    "MG Marg": {"value": 5, "hours": 2, "high": False},
    "Hanuman Tok": {"value": 4, "hours": 1, "high": False},
}
DAY_ENDS = 18
ROAD_UP_CLOSES = 13
MARGIN = 3
DETAIL = 2


def make_plan(state):
    left = [p for p in PLACES if p not in state["done"] and p not in state["closed"]]
    if state["avoid_high"]:
        left = [p for p in left if not PLACES[p]["high"]]
    high = sorted((p for p in left if PLACES[p]["high"]), key=lambda p: -PLACES[p]["value"])
    town = sorted((p for p in left if not PLACES[p]["high"]), key=lambda p: -PLACES[p]["value"])
    plan, clock = [], state["time"]
    for place in high + town:
        hours = PLACES[place]["hours"]
        if PLACES[place]["high"] and clock >= ROAD_UP_CLOSES:
            continue
        if clock + hours <= DAY_ENDS:
            plan.append((place, clock, clock + hours))
            clock += hours
    return plan


def value(plan):
    return sum(PLACES[p]["value"] for p, _, _ in plan)


def still_works(plan, state):
    clock = state["time"]
    for place, _, _ in plan:
        if place in state["closed"] or (state["avoid_high"] and PLACES[place]["high"]):
            return False
        if PLACES[place]["high"] and clock >= ROAD_UP_CLOSES:
            return False
        clock += PLACES[place]["hours"]
    return clock <= DAY_ENDS


def retime(plan, start):
    out, clock = [], start
    for place, _, _ in plan:
        out.append((place, clock, clock + PLACES[place]["hours"]))
        clock += PLACES[place]["hours"]
    return out


def show(plan):
    near = [f"{p} {a}:00 to {b}:00" for p, a, b in plan[:DETAIL]]
    later = [p for p, _, _ in plan[DETAIL:]]
    return f"next: {' then '.join(near) or 'nothing'} | later: {', '.join(later) or 'nothing'} | value {value(plan)}"


def on_event(state, plan, message):
    current = retime(plan, state["time"])
    fresh = make_plan(state)
    if not still_works(current, state):
        print(f"  {message}\n    current plan cannot run so replan\n    {show(fresh)}")
        return fresh
    if value(fresh) - value(current) >= MARGIN:
        print(f"  {message}\n    new plan is clearly better so switch\n    {show(fresh)}")
        return fresh
    print(f"  {message}\n    gain is {value(fresh) - value(current)} which is below {MARGIN} so keep the plan")
    return current


state = {"time": 7, "done": [], "closed": set(), "avoid_high": False}
plan = make_plan(state)
print("6:00 first plan")
print("   ", show(plan))

state["closed"].add("Nathula Pass")
print("6:30")
plan = on_event(state, plan, "Army closes Nathula permits for today")

print("9:00")
PLACES["MG Marg"]["value"] = 7
plan = on_event(state, plan, "Guide says MG Marg has a food festival today")

place, _, end = plan[0]
state["done"].append(place)
state["time"] = end
plan = plan[1:]
print(f"{end}:00 finished {place}")

state["avoid_high"] = True
plan = on_event(state, plan, "Grandmother feels unwell in the cold")
```

### 5.2 What You Will See

Save the file as `day_planner.py` and run `python day_planner.py`.

```text
6:00 first plan
    next: Tsomgo Lake 7:00 to 10:00 then Nathula Pass 10:00 to 13:00 | later: Rumtek Monastery, MG Marg, Hanuman Tok | value 32
6:30
  Army closes Nathula permits for today
    current plan cannot run so replan
    next: Tsomgo Lake 7:00 to 10:00 then Baba Mandir 10:00 to 12:00 | later: Rumtek Monastery, MG Marg, Hanuman Tok | value 30
9:00
  Guide says MG Marg has a food festival today
    gain is 0 which is below 3 so keep the plan
10:00 finished Tsomgo Lake
  Grandmother feels unwell in the cold
    current plan cannot run so replan
    next: MG Marg 10:00 to 12:00 then Rumtek Monastery 12:00 to 14:00 | later: Hanuman Tok | value 17
```

### 5.3 How the Code Works

1. **make_plan.** Puts high places first while the road up is open and then town places by value. It skips anything closed or not allowed.
2. **still_works.** Checks the current plan against the latest news. A closed place or a forbidden high place breaks it.
3. **MARGIN.** A new plan must beat the current one by at least 3 points before the agent switches.
4. **show.** Prints the next two steps with exact times and only names the later ones.
5. **on_event.** Replans when the plan breaks and switches when the gain beats the margin. Otherwise it keeps the plan.

### 5.4 Try These Changes Yourself

1. Set `MARGIN` to 0 and count how often the plan changes.
2. Add an event at 11 that reopens Nathula and see whether the agent goes back up.
3. Raise `DETAIL` to 4 and notice how many exact times now appear early.

---

## 6. Common Mistakes

Dynamic planning goes wrong in two opposite directions. The planner is either too stiff or too jumpy.

### 6.1 Mistakes Teams Make

- Planning the whole day in exact detail at the start.
- Continuing with a plan after it has clearly broken.
- Changing the plan for every small piece of news.
- Forgetting the cost of cancelling things already booked.
- Sending people a new plan without saying what changed and why.

> **Golden Rule**
> 
> When the plan changes tell everyone affected what changed and why in one short message.

---

## 7. Interview Questions

Dynamic planning questions test whether you can balance reacting to news with keeping a stable plan.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is dynamic planning? | Changing the plan as new information arrives instead of following a fixed plan. |
| What is a rolling horizon? | Planning only the coming steps in detail and keeping later ones rough. |
| When should an agent replan? | When the current plan is broken or the goal has changed. For anything else only when a new plan beats the current one by the margin. |
| Why use a margin before switching plans? | To avoid constant changes for tiny gains. |
| How do commitments affect replanning? | Booked or promised steps cost more to change so they raise the bar. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Plan near steps in detail and keep later steps rough.
- Make a new plan once the old one breaks or the goal moves.
- Switch for other reasons only when the gain beats a margin.
- Count the cost of cancelling commitments.
- Tell people clearly when the plan changes.

### 8.2 What Comes Next

News is one reason to change a plan. Failure is another. In the next lesson **Replanning After Failures** you will repair plans when steps go wrong.

