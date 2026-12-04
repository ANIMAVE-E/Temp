# Planner-Executor Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-planner-executor-pattern

An agent that decides one step at a time asks the model what to do after every action. That works for short tasks. For longer tasks it is costly because a strong model is called at every step. It can also lose sight of the whole job and skip a step that matters. **The planner executor pattern** splits thinking from doing. A strong planner model writes the full plan once as data with steps and the order between them. Plain code checks the plan before anything runs. A cheaper executor then carries out each step with tools. When a step fails the planner is called again only to plan the steps that remain.

![A goal from the user goes to a strong planner that writes the plan. Code checks the plan. A cheap executor runs each step. The planner replans only on failure](../images/aad-planner-executor-pattern/overview.png)

*Think once and then act.*

This lesson covers what a good plan looks like and how to check it. It also covers replanning and when step by step agents are still better. A Python example then plans a boating trip with a slot that is already full.

---

## 1. Understanding Planner and Executor

These words describe an agent that plans before it acts.

- **Planner:** The model call that turns a goal into a list of steps.
- **Executor:** The part that carries out steps with tools.
- **Plan:** Steps written as data with ids and tools and arguments.
- **Dependency:** A step that must wait for another step to finish.
- **Plan check:** Code that rejects plans with unknown tools or missing steps.
- **Replan:** Asking the planner for new steps after a failure.

> 💡 **Think of It Like This**
> 
> Think of a school teacher in Tehri planning a lake trip. She sits down once and writes the list on paper. Check the weather and get the permit and then book boats and a guide and finally message the parents.
> 
> The school peon carries out each item without asking her every time. If the boats are full at ten he comes back and she changes only the rest of the list to two o'clock.
> 
> **The teacher is the planner. The peon is the executor. Changing only the rest of the list is the replan.**

---

## 2. A Real Story: The Missing Permit

Tehri is a district in Garhwal in Uttarakhand. The large lake behind the Tehri dam is now a centre for boating and water sports.

### 2.1 The Setup

A tour operator in New Tehri used an agent to arrange group boating trips. Owner Vikram Negi wanted school trips booked from one message. Developer Ankita Bisht built an agent that asked a strong model what to do after every tool call.

### 2.2 What Went Wrong

For a school group of eighteen the agent checked the weather and booked boats and a guide. It never asked for the lake permit. Each step had looked sensible on its own but the whole job had a gap.

The group was stopped at the jetty and the trip was cancelled. Each booking had also cost a strong model call.

![The strong model decided every step. The permit step was forgotten. Boats were booked without a permit. The trip was stopped at the jetty](../images/aad-planner-executor-pattern/drift.png)

*Step by step choices lost the whole picture.*

### 2.3 Plan First

Ankita split the agent into a planner and an executor.

> 💡 **Step by Step**
> 
> - A strong model wrote the whole plan as JSON steps.
> - Code checked that every tool existed and the permit step was there.
> - Booking boats waited for both weather and permit.
> - A cheap executor ran the steps with tools.
> - A failed step sent the unfinished part back to the planner.
> - Finished steps were never redone.

---

## 3. What a Good Plan Looks Like

A plan is data that code can read and check.

![Check weather and issue permit both lead to book boats. Book boats leads to book guide and then send summary](../images/aad-planner-executor-pattern/plan.png)

*Steps with ids and clear order.*

| Field | Example |
|---|---|
| id | 3 |
| tool | book_boats |
| args | 3 boats in the morning slot |
| after | steps 1 and 2 |
| goal link | transport for 18 students |

> **Golden Rule**
> 
> Check every plan in code before it runs. A plan with an unknown tool or a missing required step should never reach the executor.

---

## 4. Replanning

Plans meet the real world and sometimes fail.

- **Replan the rest:** Keep finished steps and plan only what remains.
- **Pass the reason:** Tell the planner why the step failed.
- **Limit replans:** After two or three hand the job to a person.
- **Recheck the new plan:** The same code checks apply.
- **Small fixes in code:** A simple retry needs no new plan.

---

## 5. Planner Executor or Step by Step

Each style suits different work.

| Question | Planner Executor | Step by Step |
|---|---|---|
| Are steps known up front | Mostly yes | No they depend on what is found |
| Is the task long | Yes many steps | Short |
| Is model cost a concern | Yes one strong call | Less so |
| Must a step never be skipped | Yes plan checks help | Harder to guarantee |

### 5.1 Known Variants

This pattern has a few well known versions in research and in frameworks. Knowing their names helps when you read papers or framework docs.

| Variant | Main Idea | What It Adds |
|---|---|---|
| Plan and Solve prompting | Ask the model to write a plan and then follow it in the same answer | Fewer skipped steps with no extra code |
| Plan and execute agent | A planner model writes steps and a separate executor agent runs them with a replan step | The split used in this lesson |
| ReWOO | The planner writes every tool call up front with placeholders for earlier results | Far fewer model calls because results are filled in by code |
| LLMCompiler | The plan is a graph of steps and steps whose inputs are ready run in parallel | Lower total time on plans with independent steps |

Whichever version you use the same three rules hold. The plan is data. Code checks it before it runs. A failure replans only what is left. In this lesson weather and permit do not depend on each other so a graph executor like LLMCompiler could run them at the same time.

---

## 6. A Planner Executor in Python

This example books a boating trip for eighteen students. The planner writes five steps with an order between them. Code checks the tools and required steps. The executor runs each step and booking boats at 10 AM fails because no boats are free. The planner is called again for the remaining steps at 2 PM. Cost is compared with calling a strong model at every step.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Model costs are made up figures and the planner is scripted.

```python
STRONG_COST = 6.0
CHEAP_COST = 0.5
ALLOWED = {"check_weather", "book_boats", "book_guide", "issue_permit", "send_summary"}
REQUIRED = {"issue_permit", "book_boats"}

SLOTS = {"10 AM": 0, "2 PM": 3}


def tool(name, args):
    if name == "check_weather":
        return True, "wind 12 km/h fine for boating"
    if name == "book_boats":
        free = SLOTS.get(args["slot"], 0)
        if free < args["boats"]:
            return False, f"only {free} boats free at {args['slot']}"
        SLOTS[args["slot"]] = free - args["boats"]
        return True, f"{args['boats']} boats at {args['slot']}"
    if name == "book_guide":
        return True, f"guide for {args['slot']}"
    if name == "issue_permit":
        return True, "lake permit TL-2219"
    if name == "send_summary":
        return True, "summary sent to group leader"
    return False, "unknown tool"


def planner(goal, failed=None):
    slot = "2 PM" if failed else "10 AM"
    steps = [
        {"id": 1, "tool": "check_weather", "args": {}},
        {"id": 2, "tool": "issue_permit", "args": {"people": 18}},
        {"id": 3, "tool": "book_boats", "args": {"boats": 3, "slot": slot}, "after": [1, 2]},
        {"id": 4, "tool": "book_guide", "args": {"slot": slot}, "after": [3]},
        {"id": 5, "tool": "send_summary", "args": {}, "after": [4]},
    ]
    if failed:
        steps = [s for s in steps if s["id"] >= failed]
    return steps


def validate(plan, done=None):
    done = done or {}
    problems = [f"step {s['id']} uses unknown tool {s['tool']}" for s in plan if s["tool"] not in ALLOWED]
    have = {s["tool"] for s in plan} | set(done.values())
    problems += [f"missing required step {t}" for t in sorted(REQUIRED - have)]
    seen = set(done)
    for s in plan:
        for d in s.get("after", []):
            if d not in seen:
                problems.append(f"step {s['id']} waits for step {d} which does not run before it")
        seen.add(s["id"])
    return problems


def check_plan(plan, done=None):
    problems = validate(plan, done)
    if problems:
        raise ValueError(f"plan rejected: {problems}")


def run(goal):
    cost = STRONG_COST
    plan = planner(goal)
    check_plan(plan)
    print(f"  plan: {[s['tool'] for s in plan]}")
    done = {}
    replans = 0
    i = 0
    while i < len(plan):
        step = plan[i]
        cost += CHEAP_COST
        ok, out = tool(step["tool"], step["args"])
        print(f"  step {step['id']} {step['tool']:<14} {'ok  ' if ok else 'FAIL'} {out}")
        if ok:
            done[step["id"]] = step["tool"]
            i += 1
            continue
        replans += 1
        cost += STRONG_COST
        plan = planner(goal, failed=step["id"])
        check_plan(plan, done)
        print(f"  replan remaining steps: {[(s['tool'] + ' ' + s['args'].get('slot', '')).strip() for s in plan]}")
        i = 0
    return cost, replans, len(done)


def step_by_step_cost(steps, failures):
    return (steps + failures) * STRONG_COST


def main():
    goal = "Boating trip on Tehri lake for 18 students on Saturday"
    print("Goal:", goal)
    cost, replans, done = run(goal)
    print()
    print(f"planner executor: {done} steps done  replans {replans}  cost Rs {cost:.1f}")
    print(f"strong model at every step: cost Rs {step_by_step_cost(done, 1):.1f}")
    print()
    bad = [{"id": 1, "tool": "check_weather"}, {"id": 2, "tool": "charge_card"}]
    print("checking a bad plan:", validate(bad))


main()
```

### 6.2 What You Will See

Save the file as planner_executor.py and run `python planner_executor.py`.

```text
Goal: Boating trip on Tehri lake for 18 students on Saturday
  plan: ['check_weather', 'issue_permit', 'book_boats', 'book_guide', 'send_summary']
  step 1 check_weather  ok   wind 12 km/h fine for boating
  step 2 issue_permit   ok   lake permit TL-2219
  step 3 book_boats     FAIL only 0 boats free at 10 AM
  replan remaining steps: ['book_boats 2 PM', 'book_guide 2 PM', 'send_summary']
  step 3 book_boats     ok   3 boats at 2 PM
  step 4 book_guide     ok   guide for 2 PM
  step 5 send_summary   ok   summary sent to group leader

planner executor: 5 steps done  replans 1  cost Rs 15.0
strong model at every step: cost Rs 36.0

checking a bad plan: ['step 2 uses unknown tool charge_card', 'missing required step book_boats', 'missing required step issue_permit']
```

### 6.3 How the Code Works

1. **planner.** Returns the step list and on a failure only the steps from that point on.
2. **validate.** Lists unknown tools and missing required steps and steps that wait for a step that has not run.
3. **check_plan.** Raises an error so a rejected plan can never reach the executor.
4. **tool.** Stands in for real services and fails when no boats are free.
5. **run.** Executes steps and replans once the boat booking fails. The new plan is checked again with the finished steps counted.
6. **step_by_step_cost.** Prices a strong model call for every step and failure.

Look at step 3. Boats at 10 AM failed so the planner moved the rest of the plan to 2 PM. Weather and permit were not checked again. The new plan still passed the check because the permit step was already done. The whole trip cost Rs 15 against Rs 36 with a strong model at every step. The bad plan was rejected for three reasons. It used an unknown charge_card tool and it had no permit step and no boat booking step.

### 6.4 Try These Changes Yourself

1. Set the 2 PM slot to 2 boats and limit replans to one.
2. Remove issue_permit from the planner and watch check_plan stop the run before any booking.
3. Let book_guide run at the same time as book_boats.

---

## 7. Common Mistakes

These mistakes make plans fragile or unsafe.

### 7.1 Mistakes Teams Make

- Plans written as free text that code cannot check.
- No check for required steps.
- Redoing finished steps after a replan.
- Unlimited replans.
- Using a strong model for simple execution.
- Planning ahead for tasks that depend on what is found.

> **Golden Rule**
> 
> Replan only the remaining steps. Redoing finished steps wastes money and can repeat bookings or payments.

---

## 8. Interview Questions

These questions check whether you understand the planner executor pattern.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the planner produce? | A list of steps as data with order between them. |
| Why check the plan in code? | To block unknown tools and missing steps. |
| Why use a cheaper executor? | Running steps needs less reasoning than planning. |
| What happens on a failed step? | The planner plans again for what is left. |
| When is step by step better? | When the next step depends on what was just found. |
| How do you stop endless replans? | Limit them and hand over to a person. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plan once with a strong model.
- Write plans as checkable data.
- Execute with a cheaper model or code.
- Replan only what remains.
- Limit replans.

### 9.2 What Comes Next

Some outputs improve when a second agent reviews them. The next lesson **Generator-Critic Pattern** covers pairing a writer with a reviewer.

