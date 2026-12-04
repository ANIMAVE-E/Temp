# Task Completion Rate

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-task-completion-rate

The first question about any agent is simple. Did it get the job done? Answering it honestly is harder than it looks. A chat that ends without an error is not the same as a finished task. A user who gives up halfway did not succeed even if nothing crashed. **Task completion rate** is the share of tasks where the user's goal was truly reached. Done must be defined for each kind of task and checked in the records and not guessed from the chat. Abandoned tasks count as not done. The rate should be broken down by kind of task and shown with a likely range because small samples can mislead.

![Define done for each task. Verify it in the records. Count abandoned tasks as not done. Split by task type. Report the rate with a likely range](../images/aad-task-completion-rate/overview.png)

*Count only goals that were really reached.*

This lesson covers how to define and verify done and how to read the rate. It also covers finding where tasks stall. A Python example then compares an old success metric with a true completion rate for twenty sessions.

---

## 1. Understanding Completion Rate

These words describe measuring whether tasks were finished.

- **Task completion rate:** The percent of tasks that ended with the goal met.
- **Success criteria:** The exact condition that means a task is done.
- **Abandonment:** A user leaving before the task was finished.
- **Partial completion:** The share of steps done in an unfinished task.
- **Segment:** A group of tasks such as returns or tracking.
- **Likely range:** The band the true rate probably falls within given the sample size.

> 💡 **Think of It Like This**
> 
> Think of a tea estate shop near Mirik lake that sends packets across India. The manager once counted a good day as a day with no complaints at the counter.
> 
> Then he started checking the dispatch book. A sale counted only if the packet was sent and a return only if the pickup was booked. Many quiet days turned out to have unfinished work.
> 
> **The dispatch book check is verifying done. Counting only sent packets is the success criteria. Splitting sales from returns is looking at segments.**

---

## 2. A Real Story: Ninety Percent Success

Mirik is a small hill town in the Darjeeling hills built around a lake. Tea gardens and orange orchards cover the slopes around it.

### 2.1 The Setup

A tea estate near Mirik sold packets online and used an agent for orders and returns and tracking. Manager Bikash Tamang wanted a weekly success number. Developer Priyanka Chhetri counted a chat as a success if it ended without an error.

### 2.2 What Went Wrong

The weekly report showed 90 percent success for months. Yet return complaints kept rising on social media. Most return chats ended quietly when the buyer could not upload a photo of the damaged packet.

No error was logged so every one of those chats counted as a success. Only one in three return requests ever reached a booked pickup.

![Success meant no error. The report showed 90 percent. Returns were mostly unfinished. The result was angry buyers and refund calls](../images/aad-task-completion-rate/no-error.png)

*No error is not the same as done.*

### 2.3 Measuring What Was Done

Priyanka redefined success.

> 💡 **Step by Step**
> 
> - Each task type got a clear rule for done.
> - An order was done when it was saved and paid.
> - A return was done when a pickup was booked.
> - The rule was checked in the order records and not in the chat.
> - Chats that stopped early counted as not done.
> - Rates were reported per task type with a likely range.

---

## 3. Defining Done

Every task type needs its own rule that can be checked.

| Task | Done Means | Checked In |
|---|---|---|
| Order | Order saved and paid | Order records |
| Return | Pickup booked | Courier bookings |
| Tracking | Correct status shown | Courier status |
| Address change | New address saved before dispatch | Order records |
| Question | Answer matches the help page | Reviewed sample |

> **Golden Rule**
> 
> Check done in the records and not in the chat. An agent can say it booked a pickup when the courier never received the request.

---

## 4. Finding Where Tasks Stall

A low rate is a starting point. The next question is where users stop.

![Return steps are find the order then pick a reason then upload a photo then book a pickup. Most unfinished returns stopped at the photo step](../images/aad-task-completion-rate/funnel.png)

*Look for the step where users give up.*

- **Steps per task:** List the steps every task must pass through.
- **Last step reached:** Record how far each unfinished task got.
- **Partial completion:** The average fraction completed shows how close tasks came.
- **Fix the worst step:** One hard step can sink a whole task type.

---

## 5. Reading the Rate Honestly

A single number can mislead in several ways.

- **Split by type:** A high overall rate can hide one failing task type.
- **Show a range:** Twenty sessions cannot pin a rate to one exact number.
- **Same definition over time:** Changing the rule makes old and new rates incomparable.
- **Watch the mix:** More easy tasks one week raises the rate without real progress.
- **Pair with other numbers:** Cost and time and safety matter too.

---

## 6. Measure Completion in Python

This example reads twenty logged sessions. Each holds the task type and whether it ended in an error and whether the goal was verified. It also holds how many steps were done out of how many were needed. The code compares the old no error metric with the true completion rate. It shows a likely range and splits by task type and finds where returns stopped.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The likely range uses the Wilson method at about 95 percent confidence.

```python
import math
from collections import defaultdict

RETURN_STEPS = ["find the order", "pick a reason", "upload a photo", "book a pickup"]

SESSIONS = [
    ("order", False, True, 3, 3), ("order", False, True, 3, 3), ("order", False, False, 2, 3),
    ("order", False, True, 3, 3), ("order", False, True, 3, 3), ("order", True, False, 1, 3),
    ("order", False, True, 3, 3), ("order", False, True, 3, 3),
    ("return", False, False, 2, 4), ("return", False, False, 2, 4), ("return", False, True, 4, 4),
    ("return", False, False, 2, 4), ("return", False, False, 1, 4), ("return", False, True, 4, 4),
    ("tracking", False, True, 1, 1), ("tracking", False, True, 1, 1), ("tracking", False, True, 1, 1),
    ("tracking", False, False, 0, 1), ("tracking", False, True, 1, 1), ("tracking", True, False, 0, 1),
]


def wilson(passed, n, z=1.96):
    if n == 0:
        return 0.0, 0.0
    p = passed / n
    centre = p + z * z / (2 * n)
    spread = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))
    low = (centre - spread) / (1 + z * z / n)
    high = (centre + spread) / (1 + z * z / n)
    return low, high


def pct(x):
    return f"{100 * x:.0f} percent"


def main():
    n = len(SESSIONS)
    no_error = sum(1 for s in SESSIONS if not s[1])
    done = sum(1 for s in SESSIONS if s[2])
    partial = sum(s[3] / s[4] for s in SESSIONS) / n
    low, high = wilson(done, n)
    print(f"Sessions {n}")
    print(f"Old metric  ended without error  {pct(no_error / n)}")
    print(f"Task completion rate             {pct(done / n)}")
    print(f"  likely range                   {pct(low)} to {pct(high)}")
    print(f"Average share of steps done      {pct(partial)}")
    print()
    groups = defaultdict(list)
    for s in SESSIONS:
        groups[s[0]].append(s)
    print(f"{'task':<10}{'sessions':>9}{'done':>6}{'rate':>6}  likely range")
    for task in sorted(groups):
        rows = groups[task]
        k = sum(1 for s in rows if s[2])
        lo, hi = wilson(k, len(rows))
        print(f"{task:<10}{len(rows):>9}{k:>6}{round(100 * k / len(rows)):>6}  {100 * lo:.0f} to {100 * hi:.0f}")
    print()
    stuck = defaultdict(int)
    for task, err, ok, steps, need in SESSIONS:
        if not ok and task == "return":
            stuck[steps] += 1
    print("Unfinished returns by the step where they stopped")
    for step in sorted(stuck):
        print(f"  {RETURN_STEPS[step]:<16}{stuck[step]}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as completion_rate.py and run `python completion_rate.py`.

```text
Sessions 20
Old metric  ended without error  90 percent
Task completion rate             60 percent
  likely range                   39 percent to 78 percent
Average share of steps done      74 percent

task       sessions  done  rate  likely range
order             8     6    75  41 to 93
return            6     2    33  10 to 70
tracking          6     4    67  30 to 90

Unfinished returns by the step where they stopped
  pick a reason   1
  upload a photo  3
```

### 6.3 How the Code Works

1. **SESSIONS.** Each row holds task type and error and verified done and steps done and steps needed.
2. **wilson.** Works out the likely range for a rate from a small sample.
3. **main overall.** Prints the old metric and the true rate and the average fraction of steps completed.
4. **main by type.** Groups sessions by task and prints each rate with its range.
5. **RETURN_STEPS.** Names the steps so unfinished returns show where they stopped.

Look at the first lines. The old metric said 90 percent while only 60 percent of tasks were done. The range of 39 to 78 percent shows how uncertain twenty sessions are. Returns were the weakest at 33 percent and three of the four unfinished returns stopped at the photo upload.

### 6.4 Try These Changes Yourself

1. Double every session and see how the likely range narrows.
2. Mark the photo step as optional and recount returns.
3. Add an address change task type with five sessions.

---

## 7. Common Mistakes

These mistakes make completion look better than it is.

### 7.1 Mistakes Teams Make

- Counting chats without errors as done.
- Trusting what the agent said instead of the records.
- Leaving abandoned chats out of the count.
- Reporting one overall number only.
- Ignoring the sample size.
- Changing the definition of done between reports.

> **Golden Rule**
> 
> Treat every abandoned task as a failure. Dropping them from the count hides the users the agent failed the most.

---

## 8. Interview Questions

These questions check whether you can measure task completion.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is task completion rate? | The fraction of tasks in which the goal was reached. |
| Why is no error a poor measure? | Users can give up without any error. |
| Where should done be checked? | In the records the task changes. |
| How are abandoned tasks counted? | As not done. |
| Why split by task type? | One weak type can hide in a good average. |
| Why show a range? | Small samples cannot give one exact rate. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Define done for each task type.
- Verify done in the records.
- Count abandoned tasks as not done.
- Split by type and show a range.
- Find the step where tasks stall.

### 9.2 What Comes Next

Many failures start with the wrong tool. The next lesson **Tool Selection Accuracy** covers measuring whether agents pick the right tools.

