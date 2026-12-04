# Plan-and-Execute Pattern

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-plan-and-execute-pattern

ReAct decides one step at a time and that works well for short tasks. Give the same loop a task with forty steps and it starts to strain. Every call carries the whole history so far. A crash halfway means starting again. Nobody can tell how far along it is. The Plan and Execute pattern writes all the steps down first as a checklist and then works through them one by one.

![A goal becomes a written plan in the form of a checklist. The agent runs the next open step and then marks it done and saves the checklist. If steps are left it runs the next one. If none are left it is done](../images/aad-plan-and-execute-pattern/overview.png)

*Write the checklist once. Then run one open step at a time and save after each one.*

**Plan-and-Execute Architecture** showed how splitting the planner and the executor across a big and a small model saves money. This lesson looks at the same idea as a way of reasoning. You will see why a long ReAct run turns slow and fragile and how a saved checklist fixes that. You will also see how the two patterns work together inside one agent.

---

## 1. Understanding the Pattern

The pattern has a small set of parts. Each one solves a specific problem of long tasks.

- **Plan:** The full list of steps written before any work starts. The model writes it once with the whole goal in view.
- **Checklist:** The plan stored outside the model with a status on each step. Todo or done or failed.
- **Step context:** The small bundle of facts one step needs. It holds the step itself and its inputs and nothing more.
- **Checkpoint:** Saving the checklist after each step so that work is never lost.
- **Resume:** Starting again from the first open step after a crash or a pause.
- **Replan point:** A moment where the agent may change the remaining steps because something unexpected happened.

> 💡 **Think of It Like This**
> 
> Think of a cashier at a bank in Hubballi counting five lakh rupees in hundred rupee notes. A careless cashier counts the whole pile in one go. If a customer interrupts at note number 3,200 they have to start again from one.
> 
> A good cashier ties a band around every bundle of one hundred notes and writes the bundle count on a slip. When interrupted they only recount the loose bundle in their hand.
> 
> **The list of fifty bundles is the plan. The slip with the count is the saved checklist. Each band is a checkpoint and picking up from the loose bundle is the resume.**

---

## 2. A Real Story: Month End at a CA Office

Every month before the 20th a CA office prepares GST return drafts for each client. The steps are the same for everyone and there are many clients.

### 2.1 The Setup

Shruti Kulkarni runs a small chartered accountancy practice in Hubballi with twelve business clients. Each client needs three steps. Fetch the month's sales and match the purchase register and prepare the return draft for her review. One client usually needs extra digging when a supplier invoice does not match.

### 2.2 What Went Wrong

The first agent ran everything as one long ReAct loop. Each call read the full history of every earlier step so the calls got slower and costlier as the night went on. After 22 calls the server restarted during a routine deploy. All progress lived in that history so the agent began again with the first client. When Shruti asked at midnight how many drafts were ready nobody could answer.

### 2.3 Checklist First

The team switched to Plan and Execute. The first call writes 36 steps for the 12 clients and the checklist is saved to the database. Each step then runs with only its own small context. The status is saved after every step.

![Comparison of one long ReAct loop that reread the whole history and lost 22 calls of work on a restart against a checklist first agent that gave each step only what it needed and resumed at the right step after the restart](../images/aad-plan-and-execute-pattern/gst-compare.png)

*The saved checklist made the run cheaper and safe to stop and start.*

> 💡 **Step by Step**
> 
> - The planner reads the goal and the client list and writes 36 steps.
> - The checklist is saved with every step marked todo.
> - The executor runs each step with a small context of about 350 tokens.
> - At Navya Pharma one invoice is missing. A short inner loop in that step searches the supplier filings and marks Rs 18,400 of credit as pending.
> - The server restarts after 22 calls. The checklist shows 6 of 12 clients done.
> - The agent resumes at the draft step for Siddharoodha Agencies. No finished work is repeated.
> - All 12 drafts are ready for Shruti's review after 39 calls.

---

## 3. Why Long ReAct Runs Get Costly

A ReAct call rereads everything that happened before it. The history grows by one step each time so the cost of each call keeps climbing.

| Model Call | ReAct Reads | Plan and Execute Reads |
|---|---|---|
| 1st | 600 tokens | 350 tokens |
| 10th | 1,950 tokens | 350 tokens |
| 20th | 3,450 tokens | 350 tokens |
| 38th | 6,150 tokens | 350 tokens |
| Whole run with the restart | 1,76,100 tokens | 14,650 tokens |

Prompt caching on most model APIs makes the repeated part of a long history cheaper to read again. It does not make it free and it does nothing for the other two problems. Cost is only part of the trouble. Models also follow long histories less carefully. An instruction from the first message is easier to miss on call forty than on call four. A short step context keeps the model focused on one job. And a history that lives only inside one running process is lost on a restart however cheap it was to read.

> **Golden Rule**
> 
> A long task should never depend on one ever growing history. Keep progress in a saved checklist that lives outside the model.

---

## 4. Using Both Patterns Together

The two patterns are not rivals. The best long running agents use a plan on the outside and a small ReAct loop inside any step that needs exploring.

![The outer plan for Navya Pharma has three steps. Fetch sales then match purchases then prepare the draft. The match purchases step needs exploring so it runs its own think and act loop. A thought notes that invoice NP-4471 is missing. The action searches supplier filings. The observation shows the credit is pending](../images/aad-plan-and-execute-pattern/hybrid.png)

*The plan gives order. The small loop inside one step handles the part nobody could predict.*

Nobody knew in advance that invoice NP-4471 would be missing. The plan could not list those lookups. The step could still explore on its own and finish. The rest of the plan never had to change.

- **The plan owns order:** Which steps run and in what order and what counts as done.
- **The step owns detail:** How to finish one step including any lookups it discovers along the way.
- **The inner loop has its own limit:** A small step budget such as five calls. Hitting it marks the step failed instead of looping forever.
- **Only surprises go back to the planner:** A step that finds the plan itself is wrong triggers a replan. A step that just needs extra lookups does not.

---

## 5. Choosing Between the Two

Ask two questions about the task. Can you list the steps before starting? Are there more than a handful of them?

![For a new task ask whether the steps can be listed now. When they cannot use ReAct. If they can and there are more than a few steps use Plan and Execute with a saved checklist. If there are only a few steps ReAct is enough](../images/aad-plan-and-execute-pattern/choose.png)

*Plan and Execute wins on long tasks with known steps. ReAct wins when the next step depends on what you just found.*

| Task | Better Pattern | Why |
|---|---|---|
| Should Ravi sell his chilli today? | ReAct | Each fact decides the next fact to fetch |
| Prepare GST drafts for twelve clients | Plan and Execute | Same steps per client and a long run |
| Find why a website is slow | ReAct | Nobody knows the steps until the first clue |
| Send fee reminders to three hundred parents | Plan and Execute | Steps are known and progress must survive a crash |
| Book a trip with a few fixed steps | Either | Short enough that both work |

---

## 6. Build Plan and Execute in Python

This example runs the twelve client month end twice. Both runs hit a server restart after 22 calls. Only the second one keeps a saved checklist.

### 6.1 The Full Code

```python
CLIENTS = [
    "Basaveshwara Traders", "Sai Steel", "Durga Textiles", "Hubli Electricals",
    "Mahalaxmi Kirana", "Navya Pharma", "Siddharoodha Agencies", "Kalmath Hardware",
    "Unkal Motors", "Vidya Book House", "Gokul Sweets", "Keshwapur Tyres",
]
STEPS = ["fetch_sales", "match_purchases", "draft_3b"]
LOOKUPS = {("Navya Pharma", "match_purchases"): ["find invoice NP-4471 in supplier filings", "mark Rs 18,400 credit as pending"]}

SYSTEM_TOKENS = 600
RESULT_TOKENS = 150
STEP_TOKENS = 350
PLAN_TOKENS = 900
RUPEES_PER_MILLION = 250
CRASH_BEFORE_CALL = 23


class ServerRestart(Exception):
    pass


def work():
    return [(c, s) for c in CLIENTS for s in STEPS]


def react_run():
    calls = tokens = 0
    attempt = 1
    while True:
        try:
            history = 0
            for client, step in work():
                for _ in range(1 + len(LOOKUPS.get((client, step), []))):
                    if attempt == 1 and history + 1 == CRASH_BEFORE_CALL:
                        raise ServerRestart()
                    calls += 1
                    tokens += SYSTEM_TOKENS + history * RESULT_TOKENS
                    history += 1
            return calls, tokens
        except ServerRestart:
            print(f"  Server restarted after call {calls}. Progress lived only in the history so the run starts again")
            attempt += 1


saved_checklist = {}


def clients_done():
    return sum(all(saved_checklist[(c, s)] == "done" for s in STEPS) for c in CLIENTS)


def plan_execute_run():
    calls, tokens = 1, PLAN_TOKENS
    for item in work():
        saved_checklist[item] = "todo"
    print(f"  Plan written: {len(saved_checklist)} steps for {len(CLIENTS)} clients")
    attempt, work_calls = 1, 0
    while True:
        try:
            for (client, step), status in saved_checklist.items():
                if status == "done":
                    continue
                lookups = LOOKUPS.get((client, step), [])
                for j in range(1 + len(lookups)):
                    if attempt == 1 and work_calls + 1 == CRASH_BEFORE_CALL:
                        raise ServerRestart()
                    work_calls += 1
                    calls += 1
                    tokens += STEP_TOKENS + j * RESULT_TOKENS
                if lookups:
                    print(f"  {client} {step}: small ReAct loop inside the step  {' > '.join(lookups)}")
                saved_checklist[(client, step)] = "done"
            return calls, tokens
        except ServerRestart:
            nxt = next(k for k, v in saved_checklist.items() if v == "todo")
            print(f"  Server restarted. Checklist shows {clients_done()} of {len(CLIENTS)} clients done. Resuming at {nxt[0]} {nxt[1]}")
            attempt += 1


def rupees(tokens):
    return tokens * RUPEES_PER_MILLION / 1_000_000


print("One long ReAct loop")
r_calls, r_tokens = react_run()
print(f"  Finished with {r_calls} model calls and {r_tokens} tokens read  Rs {rupees(r_tokens):.2f}\n")
print("Plan and execute with a saved checklist")
p_calls, p_tokens = plan_execute_run()
print(f"  Finished with {p_calls} model calls and {p_tokens} tokens read  Rs {rupees(p_tokens):.2f}")
print(f"  Checklist: {clients_done()} of {len(CLIENTS)} clients have a draft ready for review")
```

### 6.2 What You Will See

Save the file as `gst_month_end.py` and run `python gst_month_end.py`.

```text
One long ReAct loop
  Server restarted after call 22. Progress lived only in the history so the run starts again
  Finished with 60 model calls and 176100 tokens read  Rs 44.02

Plan and execute with a saved checklist
  Plan written: 36 steps for 12 clients
  Navya Pharma match_purchases: small ReAct loop inside the step  find invoice NP-4471 in supplier filings > mark Rs 18,400 credit as pending
  Server restarted. Checklist shows 6 of 12 clients done. Resuming at Siddharoodha Agencies draft_3b
  Finished with 39 model calls and 14650 tokens read  Rs 3.66
  Checklist: 12 of 12 clients have a draft ready for review
```

### 6.3 How the Code Works

1. **work.** Builds the 36 client and step pairs in order.
2. **LOOKUPS.** Holds the extra lookups that only Navya Pharma's matching step needs.
3. **react_run.** Charges each call the system prompt plus every earlier step in the history. On a restart the history is gone so it begins again.
4. **saved_checklist.** Stands in for a database table. The status of each step is written to it right after the step finishes.
5. **plan_execute_run.** Charges each step a fixed small context. Inner lookups add a little extra. On a restart it skips every step already marked done.

### 6.4 Try These Changes Yourself

1. Move `CRASH_BEFORE_CALL` to 35 and compare how much each run loses.
2. Add twelve more clients and watch the ReAct token count grow much faster than the checklist run.
3. Give Gokul Sweets three lookups in `LOOKUPS` and see the extra cost stay inside that one step.

---

## 7. Common Mistakes

Teams adopting Plan and Execute often keep the plan but lose its benefits through small design slips.

### 7.1 Mistakes Teams Make

- Keeping the plan only in the model's history instead of saving it outside.
- Passing the whole history into every step so the cost grows just like ReAct.
- Saving progress only at the end of the run instead of after each step.
- Replanning the whole job when one step only needed a couple of extra lookups.
- Forcing a fixed plan onto a task where nobody can know the steps in advance.
- Giving the inner loop of a step no limit of its own.

> **Golden Rule**
> 
> Save the checklist after every step. Work that is not saved will be done twice.

---

## 8. Interview Questions

These questions test whether you know when a plan helps and how to make it survive real conditions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How does Plan and Execute differ from ReAct? | It writes every step first and then runs them. ReAct decides one step at a time. |
| What makes a long ReAct run costly? | Every call rereads the whole growing history. |
| What makes a long run safe to restart? | A checklist saved after every step so the agent resumes at the first open step. |
| Can the two patterns work together? | Yes. An outer plan with a mini ReAct loop in steps that need exploring. |
| When is ReAct the better choice? | When the next step depends on what the last one found. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plan and Execute writes all steps first and stores them as a checklist.
- Each step runs with a small context so cost stays flat as the task grows.
- Saving after every step lets a run resume after a crash with no repeated work.
- Steps that need exploring can run their own ReAct loop.
- Pick ReAct for short exploring tasks and Plan and Execute for long tasks with known steps.

### 9.2 What Comes Next

A finished step is not always a good step. The next lesson **Reflection Pattern** shows how an agent reviews its own draft before anyone else sees it.

