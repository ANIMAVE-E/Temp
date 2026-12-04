# Stateless vs Stateful Execution

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-stateless-vs-stateful-execution

Some agent tasks finish in one quick step. Others take many steps over minutes or hours. They pay a list of people or process a pile of files or follow up with customers. Servers restart and networks drop in the middle of such work. **Stateless execution** keeps nothing between runs so a restart begins the task again from the top. That is fine for a single question. For a task with real side effects it repeats work that was already done. **Stateful execution** saves progress to a store after each step. After a restart the agent reads the store and carries on from where it stopped.

![Start a long task. Do one step. Save progress to a store. After a crash or restart read the store and carry on](../images/aad-stateless-vs-stateful-execution/overview.png)

*Remember what is already done.*

This lesson covers when stateless is fine and when state is needed. It also covers the small gap that state alone cannot close. A Python example then pays eight growers through a crash with and without saved state.

---

## 1. Understanding State in Execution

These words describe whether an agent remembers its progress.

- **Stateless execution:** Each run starts fresh with no memory of earlier runs.
- **Stateful execution:** Progress is saved so a later run can continue it.
- **State store:** The place progress is saved such as a file or a database.
- **Side effect:** A change in the world such as a payment or a sent message.
- **Resume:** Continuing a task from saved progress after a stop.
- **Crash window:** The gap between doing a step and saving that it was done.

> 💡 **Think of It Like This**
> 
> Think of a clerk at a cooperative in Phek paying growers in cash from a list. If the power goes out and she forgets where she was she might start the list again and pay some people twice.
> 
> So she ticks each name right after paying. When the lights come back she finds the last tick and carries on. If she paid someone and the lights went out before she ticked them she may still pay that one person twice.
> 
> **Paying from memory is stateless. The ticked list is the state store. The moment between paying and ticking is the crash window.**

---

## 2. A Real Story: Paid Twice

Phek is a district in southern Nagaland known for its terraced rice fields. Many families there also grow potatoes and vegetables for the markets in Kohima.

### 2.1 The Setup

A potato growers cooperative in Phek used an agent to send each grower their share after a sale. Secretary Vezokho Swuro wanted payouts done in one evening. Developer Neikedolie Nakhro wrote the agent as one loop over the list with nothing saved along the way.

### 2.2 What Went Wrong

Halfway through one payout the server restarted for a software patch. The agent began the list again from the first name. Every grower already paid that evening got a second payment.

The cooperative had to ask growers to return money. Some had already spent it and the matter took weeks to settle.

![The agent was paying 8 growers. The server restarted after 5. The agent started again from the top. Five growers were paid twice](../images/aad-stateless-vs-stateful-execution/paid-twice.png)

*No memory meant repeated payments.*

### 2.3 Saving Progress

Neikedolie made the payout stateful.

> 💡 **Step by Step**
> 
> - A state file held the names already paid.
> - The agent read the file before starting.
> - Names already in the file were skipped.
> - After each payment the name was added and the file saved.
> - A restart now carried on from the next name.
> - The small gap between paying and saving was noted for a later fix.

---

## 3. When Each Style Fits

Not every task needs saved state.

![After a restart stateless starts again from the top. Stateful carries on from the saved step](../images/aad-stateless-vs-stateful-execution/compare.png)

*Pick by the cost of repeating work.*

| Task | Style | Why |
|---|---|---|
| Answer one question | Stateless | Repeating it does no harm |
| Translate one short text | Stateless | Cheap to redo |
| Pay a list of people | Stateful | Repeats cost real money |
| Send a batch of messages | Stateful | Repeats annoy people |
| Process a large pile of files | Stateful | Redoing wastes hours |

> **Golden Rule**
> 
> Save progress after every step that changes the world. A task that pays or sends or books must know what it already did.

---

## 4. What Goes in the State

State should be small yet hold everything needed to carry on.

- **Task id:** Which task this progress belongs to.
- **Steps done:** The items or steps already finished.
- **Current step:** What was being worked on.
- **Inputs:** Anything needed to continue such as the list being paid.
- **Version:** So a newer agent can read older state safely.
- **Saved safely:** Write the new state to a temporary file and then rename it over the old one. A rename is atomic on the same disk so a crash in the middle of a write never leaves half a file behind.

---

## 5. The Gap State Cannot Close

Saving after each step leaves a short window.

- **Do then save:** A crash between the two repeats one step.
- **Save then do:** A crash between the two skips one step.
- **Neither is perfect:** One item can still be repeated or missed.
- **The fix:** Make the step safe to repeat which is covered in a later lesson on idempotency.

---

## 6. Stateless and Stateful in Python

This example pays eight growers Rs 4,200 each. The first run crashes after five payments and a second run finishes the job. The stateless agent starts again from the top. The stateful agent saves a state file after every payment and skips names already paid. A last run crashes after paying and before saving to show the crash window.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The state file lives in a temporary folder that is removed at the end.

```python
import json
import tempfile
from collections import Counter
from pathlib import Path

GROWERS = ["Vezo", "Kewe", "Neisa", "Thepfu", "Zhoto", "Vechu", "Kuzhu", "Lhuvi"]
PAYOUT = 4200


class Crash(Exception):
    pass


class Bank:
    def __init__(self):
        self.ledger = []

    def pay(self, name):
        self.ledger.append(name)


def run_stateless(bank, crash_after=None):
    for i, name in enumerate(GROWERS):
        bank.pay(name)
        if crash_after is not None and i + 1 == crash_after:
            raise Crash(f"server restarted after {crash_after} payments")


def save_state(state_file, state):
    tmp_file = state_file.with_suffix(".tmp")
    tmp_file.write_text(json.dumps(state))
    tmp_file.replace(state_file)


def run_stateful(bank, state_file, crash_after=None, crash_before_save=False):
    state = json.loads(state_file.read_text()) if state_file.exists() else {"done": []}
    for name in GROWERS:
        if name in state["done"]:
            continue
        bank.pay(name)
        if crash_before_save and crash_after is not None and len(state["done"]) + 1 == crash_after:
            raise Crash("crash after paying and before saving")
        state["done"].append(name)
        save_state(state_file, state)
        if crash_after is not None and len(state["done"]) == crash_after:
            raise Crash(f"server restarted after {crash_after} payments")


def report(title, bank):
    counts = Counter(bank.ledger)
    extra = {n: c - 1 for n, c in counts.items() if c > 1}
    print(title)
    print(f"  payments made {len(bank.ledger)}  growers paid {len(counts)} of {len(GROWERS)}")
    if extra:
        print(f"  paid twice {', '.join(sorted(extra))}  extra money Rs {sum(extra.values()) * PAYOUT}")
    else:
        print("  nobody paid twice")
    print()


def main():
    bank = Bank()
    try:
        run_stateless(bank, crash_after=5)
    except Crash as err:
        print(f"Stateless run stopped: {err}")
    run_stateless(bank)
    report("Stateless agent started again from the top", bank)

    with tempfile.TemporaryDirectory() as tmp:
        state_file = Path(tmp) / "payout_state.json"
        bank = Bank()
        try:
            run_stateful(bank, state_file, crash_after=5)
        except Crash as err:
            print(f"Stateful run stopped: {err}")
        print(f"  saved state {state_file.read_text()}")
        run_stateful(bank, state_file)
        report("Stateful agent resumed from saved state", bank)

        state_file.unlink()
        bank = Bank()
        try:
            run_stateful(bank, state_file, crash_after=5, crash_before_save=True)
        except Crash as err:
            print(f"Stateful run stopped: {err}")
        run_stateful(bank, state_file)
        report("Stateful agent with a crash between paying and saving", bank)


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as stateful_run.py and run `python stateful_run.py`.

```text
Stateless run stopped: server restarted after 5 payments
Stateless agent started again from the top
  payments made 13  growers paid 8 of 8
  paid twice Kewe, Neisa, Thepfu, Vezo, Zhoto  extra money Rs 21000

Stateful run stopped: server restarted after 5 payments
  saved state {"done": ["Vezo", "Kewe", "Neisa", "Thepfu", "Zhoto"]}
Stateful agent resumed from saved state
  payments made 8  growers paid 8 of 8
  nobody paid twice

Stateful run stopped: crash after paying and before saving
Stateful agent with a crash between paying and saving
  payments made 9  growers paid 8 of 8
  paid twice Zhoto  extra money Rs 4200
```

### 6.3 How the Code Works

1. **Bank.** Keeps a ledger of every payment made.
2. **run_stateless.** Pays every name from the top with nothing saved.
3. **save_state.** Writes the state to a temporary file and renames it over the real one so the file is never half written.
4. **run_stateful.** Reads the state file and skips names already paid and saves after each payment.
5. **Crash.** An error raised on purpose to act like a server restart.
6. **report.** Counts payments and lists anyone paid twice.

Look at the stateless run. It made thirteen payments and five growers were paid twice for an extra Rs 21,000. The stateful run made exactly eight payments. The last run shows the crash window where Zhoto was paid twice because the crash came before the save.

### 6.4 Try These Changes Yourself

1. Save the name before paying and see who gets missed instead.
2. Crash after two payments and then after seven.
3. Add a task id to the state and refuse to resume a different list.

---

## 7. Common Mistakes

These mistakes repeat work after a restart.

### 7.1 Mistakes Teams Make

- Running long tasks with no saved progress.
- Keeping progress only in memory.
- Saving only at the end of the task.
- Ignoring the crash window.
- State with no task id or version.
- Making simple questions stateful for no reason.

> **Golden Rule**
> 
> Keep progress outside the running process. Memory inside the process disappears with every restart.

---

## 8. Interview Questions

These questions check whether you understand state in execution.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is stateless execution? | Each run starts fresh with no memory. |
| What is stateful execution? | Progress is saved so work can continue later. |
| When is stateless fine? | When repeating the work does no harm. |
| Where should state live? | Outside the process in a file or database. |
| What is the crash window? | The gap between doing a step and saving it. |
| How is the crash window handled? | By making steps safe to repeat. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Stateless suits short harmless tasks.
- Long tasks with side effects need state.
- Save after every step that changes the world.
- Keep state outside the process.
- Remember the crash window and close it later.

### 9.2 What Comes Next

State needs a clear shape. The next lesson **Agent Execution State** covers what an agent should record about a running task.

