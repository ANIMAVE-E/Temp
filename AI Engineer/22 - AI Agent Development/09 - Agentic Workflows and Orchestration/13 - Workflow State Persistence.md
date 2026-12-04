# Workflow State Persistence

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-workflow-state-persistence

Some workflows run for days. A tea lot waits for broker valuations. Loans wait for documents and claims wait for a surveyor. Servers restart many times during such a run because of deploys and crashes and updates. **Workflow state persistence** keeps a run alive through every restart. The common way is a step journal. Every finished step saves its result. After a restart the workflow replays the saved results and carries on from the first step that has none.

![Record and replay. When workflow code reaches a step it checks whether the result is already in the journal. If yes it uses the saved result. If no it runs the step for real and saves the result in the journal. Both paths lead to the next step](../images/aad-workflow-state-persistence/overview.png)

*A finished step is never run again. Its saved result is used instead and the run continues where it stopped.*

The lessons **Persistent Agent State** and **Checkpointing in LangGraph** covered saving the state of one agent. This lesson saves a whole workflow run with its steps and timers and status. You will learn how replay works and why workflow code must make the same choices each time. You will also see how to wait for days without a sleeping process. A Python example then survives a crash and a three day wait.

---

## 1. Understanding Durable Workflows

These words describe a workflow that survives restarts.

- **Run:** One execution of a workflow for one item such as one tea lot.
- **Step journal:** A saved list of finished steps and their results for each run.
- **Replay:** Running the workflow code again after a restart while taking finished results from the journal.
- **Deterministic workflow code:** Code that picks the same path whenever it sees the same saved results.
- **Durable timer:** A wait saved as a due time in the store and not as a sleeping process.
- **Run status:** A short saved line saying where each run is and what it is waiting on.
- **Workflow engine:** A tool that provides the journal and replay and timers for you.

> 💡 **Think of It Like This**
> 
> Think of the weighing shed in a tea garden near Dibrugarh. Every time a worker brings leaf the clerk weighs it and writes the kilos in a register against her name.
> 
> If the clerk falls ill at noon another clerk takes the register and carries on. Nobody weighs the morning's leaf again. The register shows exactly what was already done.
> 
> **The register is the step journal. Reading it before carrying on is replay. Never weighing the same leaf twice is why finished steps are not run again.**

---

## 2. A Real Story: Forty Lots Sampled Twice

Dibrugarh sits in the middle of Assam's tea country. Many estates sell their tea through auctions. Brokers taste samples of each lot and value it before the sale.

### 2.1 The Setup

A tea estate group near Dibrugarh ran an agentic workflow for every lot. It recorded the lot and sent samples to three brokers. An LLM turned the estate taster's notes into a short tasting summary. The workflow then waited up to three days for broker valuations before writing the catalogue entry. Developer Nandini Baruah built it as a Python service that kept each run in memory.

### 2.2 What Went Wrong

On a Friday evening a deploy restarted the service. Forty runs in progress vanished. The team restarted all forty from the beginning. Every one of them sent samples to the brokers a second time. The LLM also wrote the tasting summaries again. Nine of them came out with different wording from the notes the brokers already had. Brokers called to ask which description was right.

There was one more problem. The three day waits were sleeping threads inside the service. Operations head Pranjal Gogoi could not see which lots were waiting or for what.

![Comparison of two designs. Runs held in memory lost 40 runs in a deploy and sent samples twice and changed 9 tasting summaries and hid which lots were waiting. Runs with a step journal replayed saved steps after a restart and sent samples once and kept the first summary wording and showed every waiting lot with its due day](../images/aad-workflow-state-persistence/memory-vs-journal.png)

*The steps and the model were the same. Saving each finished step turned a restart into a pause.*

### 2.3 Adding a Step Journal

Nandini changed how each run kept its progress.

> 💡 **Step by Step**
> 
> - Every step saves its result in a journal table with the run ID and the step name.
> - When a run starts or restarts the code checks the journal at each step. A saved result is used and the step is skipped.
> - Sending samples and the LLM summary are steps. Their results are saved so they run once per lot.
> - The three day wait is saved as a due day. A small job checks due runs every morning and wakes them.
> - A status table holds one line per run. Pranjal's dashboard reads it.

---

## 3. How Record and Replay Works

Replay sounds strange at first. After a restart the workflow code runs from the top again. It does not repeat the work though. Each step first looks in the journal.

- **Saved result found:** The step returns it at once. No model call and no API call happens.
- **No saved result:** The step runs for real and saves its result before the code moves on.
- **Same values downstream:** Because saved results are reused later steps see exactly what they saw before the crash.
- **LLM answers stay fixed:** A model asked twice can answer differently. Replay makes sure it is asked only once per step.
- **The gap after a step:** A crash after a step runs but before its result is saved means that step runs again on replay. So a step that sends or pays or books must be safe to repeat. Pass the run ID and step name as an idempotency key to the outside system. Workflow engines have the same rule and run such steps at least once.

> **Golden Rule**
> 
> Save the result of every LLM step and every side effect. A model call that runs again after a restart may give a different answer to a question you already acted on.

---

## 4. Keep Workflow Code Deterministic

Replay works only when the workflow code makes the same choices every time. Anything that can change must live inside a step so its result is saved.

![Workflow code makes the same decisions on every replay. It calls steps for an LLM call and a tool or API call and the current time or a random number. Each of these results is saved once in the journal](../images/aad-workflow-state-persistence/deterministic.png)

*The workflow code only decides what to do next. Anything that can change is a step with a saved result.*

A few rules follow from that idea.

- **No direct model calls:** Call the LLM only inside a step.
- **No direct clock reads:** Reading today's date inside the workflow code can give a new answer on replay. Make it a step.
- **No direct random numbers:** A random choice must be saved like any other result.
- **Careful code changes:** Changing the order of steps while runs are in progress can confuse replay because saved results no longer match the steps that ask for them. Give the workflow a version and let old runs finish on the old version.

---

## 5. Durable Timers and Long Waits

A run that waits three days should not hold a process for three days. Save the wait as data instead.

- **Save a due time:** The timer step saves the time the run should wake up.
- **Stop the run:** The run returns at once with a status such as waiting for valuation until day four.
- **Wake on schedule:** A small job finds runs that are due and runs them again. Replay brings them to the timer and past it.
- **Wake on events:** A broker valuation that arrives early can wake the run before the timer ends.

Scheduling these wake ups is covered in **Workflow Scheduling** later in this module.

---

## 6. Where to Keep the Journal

The journal must live outside the process that runs the workflow. A few common choices follow.

| Store | Good For | Watch Out For |
|---|---|---|
| A file on disk | Learning and single machine tools | Lost with the machine and unsafe with many workers |
| SQLite | Small services on one server | Only one writer at a time |
| Postgres or MySQL | Most production services | Needs a clear table for runs and one for steps |
| A workflow engine such as Temporal or AWS Step Functions or Azure Durable Functions | Many long runs with timers and retries | A new system to learn and run |

Whatever the store keep a run status table next to the journal. It answers the questions people really ask. Which lots are waiting? Did any fail? Has any run been stuck for more than a day?

---

## 7. Survive a Crash in Python

This example runs one tea lot workflow with a journal saved in a JSON file. The first process crashes after the tasting summary. A restart replays the saved steps and sets a three day timer. Daily checks wake it until the timer is due. The LLM is a scripted stand in that words its answer differently each time it is called.

### 7.1 The Full Code

The code needs only Python 3.9 or newer. It writes `tea_journal.json` in the folder it runs from.

```python
import json
import os

JOURNAL = "tea_journal.json"
COUNTS = {"llm": 0, "samples": 0}
WORDINGS = ["Bright liquor with a brisk malty taste", "Strong coppery liquor with a malty finish"]


class Crash(Exception):
    pass


def llm_tasting_summary():
    text = WORDINGS[COUNTS["llm"] % 2]
    COUNTS["llm"] += 1
    return text


def send_samples():
    COUNTS["samples"] += 1
    return "samples sent to 3 brokers"


def load():
    if not os.path.exists(JOURNAL):
        return {"steps": {}, "status": {}}
    with open(JOURNAL) as f:
        return json.load(f)


def save(journal):
    tmp = JOURNAL + ".tmp"
    with open(tmp, "w") as f:
        json.dump(journal, f, indent=1)
    os.replace(tmp, JOURNAL)


def step(journal, run_id, name, fn):
    key = f"{run_id}:{name}"
    if key in journal["steps"]:
        print(f"    replay  {name:<16} {journal['steps'][key]}")
        return journal["steps"][key]
    result = fn()
    journal["steps"][key] = result
    save(journal)
    print(f"    ran     {name:<16} {result}")
    return result


def tea_lot_workflow(run_id, today, crash_after=None):
    journal = load()
    step(journal, run_id, "record_lot", lambda: "DBR-118 1200 kg CTC")
    step(journal, run_id, "send_samples", send_samples)
    summary = step(journal, run_id, "tasting_summary", llm_tasting_summary)
    if crash_after == "tasting_summary":
        raise Crash("server restarted during a deploy")
    due = step(journal, run_id, "valuation_timer", lambda: today + 3)
    if today < due:
        journal["status"][run_id] = f"waiting for broker valuation until day {due}"
        save(journal)
        return journal["status"][run_id]
    price = step(journal, run_id, "valuation", lambda: "Rs 238 a kg")
    step(journal, run_id, "catalogue_entry", lambda: f"DBR-118 | {summary} | {price}")
    journal["status"][run_id] = "listed for auction"
    save(journal)
    return journal["status"][run_id]


if os.path.exists(JOURNAL):
    os.remove(JOURNAL)

for day, label, crash in [(1, "first process", "tasting_summary"), (1, "after the restart", None),
                          (2, "daily check", None), (4, "daily check", None)]:
    print(f"Day {day} {label}")
    try:
        print(f"  status: {tea_lot_workflow('run-118', day, crash)}")
    except Crash as why:
        print(f"  CRASH: {why}")
    print()

print(f"samples sent {COUNTS['samples']} time   tasting summaries written {COUNTS['llm']}")
print(f"a fresh restart with no journal would have written: {llm_tasting_summary()}")
print(f"runs and their status: {load()['status']}")
```

### 7.2 What You Will See

Save the file as `tea_durable.py` and run `python tea_durable.py`.

```text
Day 1 first process
    ran     record_lot       DBR-118 1200 kg CTC
    ran     send_samples     samples sent to 3 brokers
    ran     tasting_summary  Bright liquor with a brisk malty taste
  CRASH: server restarted during a deploy

Day 1 after the restart
    replay  record_lot       DBR-118 1200 kg CTC
    replay  send_samples     samples sent to 3 brokers
    replay  tasting_summary  Bright liquor with a brisk malty taste
    ran     valuation_timer  4
  status: waiting for broker valuation until day 4

Day 2 daily check
    replay  record_lot       DBR-118 1200 kg CTC
    replay  send_samples     samples sent to 3 brokers
    replay  tasting_summary  Bright liquor with a brisk malty taste
    replay  valuation_timer  4
  status: waiting for broker valuation until day 4

Day 4 daily check
    replay  record_lot       DBR-118 1200 kg CTC
    replay  send_samples     samples sent to 3 brokers
    replay  tasting_summary  Bright liquor with a brisk malty taste
    replay  valuation_timer  4
    ran     valuation        Rs 238 a kg
    ran     catalogue_entry  DBR-118 | Bright liquor with a brisk malty taste | Rs 238 a kg
  status: listed for auction

samples sent 1 time   tasting summaries written 1
a fresh restart with no journal would have written: Strong coppery liquor with a malty finish
runs and their status: {'run-118': 'listed for auction'}
```

### 7.3 How the Code Works

1. **step.** The heart of replay. It returns a saved result when one exists. Otherwise it runs the function and saves the result before returning.
2. **load and save.** Read and write the journal file so each call behaves like a fresh process. save writes a temp file first and swaps it in with `os.replace` so a crash during a write never leaves a broken journal.
3. **tea_lot_workflow.** The workflow code. It calls steps in order and makes no direct model or clock calls.
4. **valuation_timer.** A durable timer. It saves the due day and the run returns until that day arrives.
5. **COUNTS.** Shows that samples were sent once and the summary was written once across all four runs.

Look at the last lines. A fresh restart with no journal would have written a different tasting summary. The journal kept the first one.

### 7.4 Try These Changes Yourself

1. Delete the journal file between the crash and the restart and count how many times samples are sent.
2. Add a step that emails the catalogue entry and make the process crash right after it.
3. Add a second lot with its own run ID and check that the status table lists both.

---

## 8. Common Mistakes

Persistence bugs hide until the first restart under real load.

### 8.1 Mistakes Teams Make

- Keeping runs only in memory because restarts seem rare.
- Saving state but not the result of each LLM step.
- Calling the model or the clock directly in workflow code.
- Waiting days with a sleeping process instead of a saved timer.
- Changing the step order while runs are still in progress.
- Having no status table so nobody can see stuck runs.

> **Golden Rule**
> 
> Test every long workflow by killing it in the middle of each step. If a restart repeats a side effect or changes an answer the persistence is not done.

---

## 9. Interview Questions

These questions check whether you can make a workflow survive restarts.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a step journal? | A saved record of each finished step and its result for every run. |
| What happens during replay? | Workflow code runs again but finished steps return their saved results. |
| Why must workflow code be deterministic? | So replay makes the same choices and reaches the same step. |
| Why save LLM results? | A second call can give a different answer to something already used. |
| What is a durable timer? | A wait saved as a due time so no process sleeps through it. |
| Where should the journal live? | In a store outside the process such as a database. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Save each finished step and its result in a journal outside the process.
- After a restart replay the code and reuse saved results.
- Keep model calls and clock reads and random choices inside steps.
- Save long waits as due times and wake runs with a small job.
- Keep a run status table so people can see waiting and stuck runs.

### 10.2 What Comes Next

Steps fail for many reasons. The next lesson **Workflow Retries and Recovery** shows how to retry them safely and recover when retries are not enough.

