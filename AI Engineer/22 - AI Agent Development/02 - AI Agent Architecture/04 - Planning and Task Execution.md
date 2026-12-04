# Planning and Task Execution

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-planning-and-task-execution

Some goals need just one tool call. Others need many steps in a sensible order. Getting a new employee ready for day one or launching a product or closing the books at month end are all like that. For these the agent must first plan the steps and then carry them out one by one while handling whatever goes wrong.

![Planning and execution where a goal becomes a plan and the agent runs ready steps and checks the results and retries or replans on failure and loops until all steps are done](../images/aad-planning-and-task-execution/overview.png)

*Plan the steps. Run what is ready. Check the results. Retry or replan on failure and keep going until nothing is left to run.*

This lesson shows how a plan is written and how an agent executes it safely. **Agent Planning and Task Decomposition** goes much deeper into advanced planning.

---

## 1. Understanding Planning and Execution

Planning and execution are two halves of the same job. One decides the steps. The other gets them done.

### 1.1 What Is a Plan?

A plan is a list of steps that together reach a goal. Each step names an action. Many steps also have **needs**. These are other steps that must finish first. A plan written this way can be checked and tracked and changed.

### 1.2 What Is Execution?

Execution is carrying out the plan. The agent runs steps whose needs are met and records the result of each one. When a step fails it decides whether to retry or change the plan or stop and ask for help.

> 💡 **Think of It Like This**
> 
> Think about cooking a full South Indian meal for guests. You soak the dal first of all. Rice can cook while the dal boils. Sambar needs the dal to be ready. Papad is fried at the very end so it stays crisp.
> 
> Halfway through you find there is no curd. You do not cancel the dinner. You send someone to the neighbour or make rasam instead. Then you carry on.
> 
> **Knowing what depends on what is planning. Cooking in that order is execution. Finding another way when curd runs out is replanning.**

### 1.3 What You Will Learn in This Lesson

- How to write a plan with steps and dependencies
- How an agent runs the steps that are ready
- How to track the status of every step
- What to do when a step fails
- When to plan everything first and when to decide one step at a time

---

## 2. The Story: Onboarding a New Developer

Onboarding is a perfect planning example. It has many small steps and some of them must wait for others.

### 2.1 The Goal

Pooja handles HR at a software company in Indore. Riya Sharma joins on Monday as a backend developer. Before then Riya needs a company email and a chat account and a laptop and a place in the payroll system and a welcome mail with her login details. Pooja asks the onboarding agent to get everything ready.

### 2.2 The Plan

The agent first writes a plan of five steps and notes which ones depend on others.

![Five onboarding steps where create email leads to the chat account and the welcome mail and order laptop also leads to the welcome mail while add to payroll stands alone](../images/aad-planning-and-task-execution/dependencies.png)

*The onboarding plan. Blue steps can start at once. White steps must wait for the steps that point to them.*

| Step | Action | Needs |
|---|---|---|
| 1 | Create email | Nothing |
| 2 | Create chat account | Step 1 |
| 3 | Order laptop | Nothing |
| 4 | Add to payroll | Nothing |
| 5 | Send welcome mail | Steps 1 and 3 |

### 2.3 Execution Day

![Onboarding agent completing five steps in three rounds and switching the laptop order to a backup vendor after the first vendor was out of stock](../images/aad-planning-and-task-execution/onboarding-run.png)

*The plan in action. Three rounds finished five steps. One failure was handled by replanning.*

> 💡 **Step by Step**
> 
> - In round 1 steps 1 and 3 and 4 have no needs so the agent runs all three.
> - Email and payroll succeed. The laptop order fails because the first vendor is out of stock.
> - The agent changes step 3 to use the backup vendor instead of giving up.
> - In round 2 the email exists so step 2 can run. The laptop order is retried and succeeds.
> - In round 3 both needs of step 5 are met so the welcome mail goes out.
> - With all five steps finished the agent reports the goal as met.

---

## 3. What Makes a Good Plan

A plan is only useful if the agent can execute it and a person can check it. Three qualities make that possible.

- **Small Clear Steps:** Each step should map to one action or one tool. *Order the laptop* is a good step. *Set up all the equipment* is too vague to execute or check.
- **Dependencies Written Down:** Write the needs of every step explicitly. The welcome mail cannot go before the email exists. When needs are written down the executor can start independent steps together and never run a step too early.
- **A Clear Sign of Done:** Every step needs a way to know it worked. For the laptop that is an order number. For the email it is the new address. A step without a clear done signal tends to be marked complete when it is not.

---

## 4. Executing the Plan

The executor is the part of the controller that walks through the plan. It follows a few simple rules.

### 4.1 Run What Is Ready

In each round the executor looks for pending steps with all their needs finished. Steps without dependencies on each other can run in the same round. This is why the onboarding took three rounds instead of five.

### 4.2 Track the Status

| Status | Meaning |
|---|---|
| Pending | Not started yet or waiting to be retried |
| Done | Finished with a clear result |
| Failed | Tried and did not work this time |
| Blocked | Cannot finish without a human |

### 4.3 Pass Results Forward

Later steps often need results from earlier ones. The welcome mail needs the new email address and the laptop order number. The executor stores each result and hands the right values to the steps that need them.

---

## 5. When Steps Fail

Plans meet the real world and the real world fails often. A good executor has a clear path for every failure.

### 5.1 The Failure Path

![A failed step goes to a retry when it is worth retrying and otherwise to a backup option that leads to replanning or to being marked blocked for a human](../images/aad-planning-and-task-execution/failure.png)

*Retry for temporary problems. Replan when there is a backup. Ask a human when there is no way forward.*

### 5.2 Retry or Replan

A timeout or a network error is often temporary so a single retry makes sense. An out of stock vendor will not fix itself in a second. Retrying it is useless. The right move is to replan the step with a backup option.

### 5.3 Know When to Stop

When there is no backup the step is blocked. Steps that depend on it must wait. The agent should report clearly what is done and what is blocked and why. Pretending the goal was met is the worst possible outcome.

> **Golden Rule**
> 
> Never mark a goal as met while any step is blocked or failed. Report exactly what is done and what needs a human.

---

## 6. Plan First or Step by Step?

There are two broad ways to combine planning and execution. Each suits different tasks.

### 6.1 Two Approaches

| Approach | How It Works | Best For |
|---|---|---|
| Plan then execute | Write the full plan first and then run it | Tasks with known steps such as onboarding |
| Step by step | Decide only the next step after seeing each result | Investigations where findings change the path |

### 6.2 Mixing Them

Many real agents do both. They write a rough plan first and replan after each surprise. The onboarding agent planned everything up front and changed only one step when the vendor failed. **Agent Planning and Task Decomposition** covers patterns such as plan and execute and replanning in detail.

---

## 7. Build the Executor in Python

Here is the onboarding plan and a small executor. The plan lists steps with their needs. The executor runs ready steps in rounds and passes results forward and replans the laptop order when it fails.

### 7.1 The Full Code

```python
STOCK = {"TechMart Indore": 0, "Malwa Computers": 4}
BACKUP_VENDOR = {"TechMart Indore": "Malwa Computers"}


def create_email(name):
    return {"ok": True, "email": "riya.sharma@cloudcraft.in"}


def create_chat_account(email):
    return {"ok": True, "chat_id": "riya.sharma"}


def order_laptop(vendor):
    if STOCK.get(vendor, 0) == 0:
        return {"ok": False, "error": f"{vendor} is out of stock"}
    return {"ok": True, "order": "LAP-118", "vendor": vendor}


def add_to_payroll(name):
    return {"ok": True, "employee_id": "CC-0457"}


def send_welcome_email(email, laptop_order):
    return {"ok": True, "sent_to": email}


TOOLS = {
    "create_email": create_email,
    "create_chat_account": create_chat_account,
    "order_laptop": order_laptop,
    "add_to_payroll": add_to_payroll,
    "send_welcome_email": send_welcome_email,
}

PLAN = [
    {"id": 1, "action": "create_email", "needs": [], "args": {"name": "Riya Sharma"}},
    {"id": 2, "action": "create_chat_account", "needs": [1], "args": {"email": "$1.email"}},
    {"id": 3, "action": "order_laptop", "needs": [], "args": {"vendor": "TechMart Indore"}},
    {"id": 4, "action": "add_to_payroll", "needs": [], "args": {"name": "Riya Sharma"}},
    {"id": 5, "action": "send_welcome_email", "needs": [1, 3], "args": {"email": "$1.email", "laptop_order": "$3.order"}},
]


def resolve(args, results):
    resolved = {}
    for key, value in args.items():
        if isinstance(value, str) and value.startswith("$"):
            step_id, field = value[1:].split(".")
            value = results[int(step_id)][field]
        resolved[key] = value
    return resolved


def execute(plan, max_rounds=10):
    status = {step["id"]: "pending" for step in plan}
    results = {}
    for round_no in range(1, max_rounds + 1):
        ready = [s for s in plan if status[s["id"]] == "pending" and all(status[n] == "done" for n in s["needs"])]
        if not ready:
            break
        for step in ready:
            outcome = TOOLS[step["action"]](**resolve(step["args"], results))
            if outcome["ok"]:
                status[step["id"]] = "done"
                results[step["id"]] = outcome
                print(f"Round {round_no}: step {step['id']} {step['action']} done")
                continue
            print(f"Round {round_no}: step {step['id']} {step['action']} failed because {outcome['error']}")
            backup = BACKUP_VENDOR.get(step["args"].get("vendor"))
            if backup:
                step["args"]["vendor"] = backup
                print(f"  Replan: step {step['id']} will now use {backup}")
            else:
                status[step["id"]] = "blocked"
    complete = all(value == "done" for value in status.values())
    return status, complete


if __name__ == "__main__":
    status, complete = execute(PLAN)
    print()
    print("Final status:", status)
    print("Onboarding complete" if complete else "Onboarding needs a human")
```

### 7.2 What You Will See

Save the file as `onboarding.py` and run `python onboarding.py`.

```text
Round 1: step 1 create_email done
Round 1: step 3 order_laptop failed because TechMart Indore is out of stock
  Replan: step 3 will now use Malwa Computers
Round 1: step 4 add_to_payroll done
Round 2: step 2 create_chat_account done
Round 2: step 3 order_laptop done
Round 3: step 5 send_welcome_email done

Final status: {1: 'done', 2: 'done', 3: 'done', 4: 'done', 5: 'done'}
Onboarding complete
```

### 7.3 How the Code Works

1. **The plan.** `PLAN` lists five steps. Each has an action and its needs and its arguments.
2. **Results passed forward.** An argument like `$1.email` means take the email field from the result of step 1. `resolve` fills these in.
3. **Rounds.** `execute` gathers the ready steps and runs them in the same round. Here they run one after another to keep the code simple. A real executor would run them at the same time with threads or `asyncio` because they do not depend on each other.
4. **Replanning.** When the laptop order fails the code looks up a backup vendor and changes the step. The step stays pending so it runs again next round. If there is no backup the step is marked blocked. To keep the code short this sample does not use the failed status or retry timeouts from section 5.
5. **Honest ending.** The goal is reported as complete only when all five steps have finished.

### 7.4 Try These Changes Yourself

1. Set the stock of Malwa Computers to 0. The backup vendor also fails and has no backup of its own so the laptop step should be blocked and the welcome mail should never run.
2. Add a sixth step called `book_desk` that needs step 4 and add a matching `book_desk` function to `TOOLS`. It should run in round 2.
3. Make step 4 need step 2. Payroll now waits for the chat account and runs in round 3 next to the welcome mail.

---

## 8. Common Mistakes

Planning bugs often stay hidden until a step fails. These are the usual ones.

### 8.1 Mistakes Teams Make

- Writing steps so broad that nobody can tell when they are done.
- Forgetting dependencies so a step runs before the data it needs exists.
- Retrying a failure that will never fix itself such as an out of stock item.
- Marking the whole goal as met while one step is still blocked.
- Running every step one by one even when many could run together.

> **Golden Rule**
> 
> Write the needs of every step in the plan itself. An executor can only run steps safely when it knows the needs of each one.

---

## 9. Interview Questions

Planning questions often ask you to sketch a plan for a small goal. Name the steps and their needs out loud.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a plan in an agent? | An ordered list of steps with the actions and the dependencies needed to reach a goal. |
| How does an executor decide what to run next? | It runs every pending step whose needs are already done. |
| When should a failed step be retried? | When the problem is likely temporary such as a timeout. |
| What is replanning? | Changing a step or the plan after a failure so the goal can still be reached. |
| When is a goal complete? | Only when every step is done. Any blocked step must be reported to a human. |

---

## 10. Quick Revision

Here are the main points about planning and execution.

### 10.1 Points to Remember

- A plan is a list of small steps with clear needs.
- The executor runs every step whose needs are met.
- Each step has a status of pending or done or failed or blocked.
- Results from earlier steps are passed to later ones.
- Retry temporary failures and replan when there is a backup.
- Report blocked steps honestly and never claim a goal is met too early.

### 10.2 What Comes Next

To run a plan the agent must remember where it is and what it has seen. In the next lesson **Agent State and Context** you will learn how that information is stored and fed to the model.

