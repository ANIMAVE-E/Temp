# Latency vs Accuracy Trade-Offs

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-latency-vs-accuracy-trade-offs

Almost every way to make an agent more accurate also makes it slower. A larger model thinks better but replies later. A self check step catches mistakes but adds another call. Retrieving more documents gives better facts but takes longer to read. Users do not wait forever. If a reply takes too long many leave before it arrives and an accurate answer helps nobody who has gone. Yet for some tasks a wrong answer is very costly and people are willing to wait. **Latency versus accuracy trade offs** means choosing for each type of task how much speed to give up for how much accuracy. The choice uses real numbers for how long users wait and what an error costs.

![Sort tasks by risk. Set a wait budget for each type. Measure accuracy and wait per option. Count users who stay and errors that cost. Pick the option per task type](../images/aad-latency-vs-accuracy-trade-offs/overview.png)

*Choose speed or care for each task.*

This lesson covers the levers that trade speed for accuracy and how to choose between them. It also covers ways to feel faster without losing accuracy. A Python example then compares three options for quick questions and for scooter bookings.

---

## 1. Understanding the Trade Off

These words describe balancing speed and correctness.

- **Latency:** The time from a question to a usable answer.
- **Time to first token:** How long until the first words of a streamed reply appear. Users judge speed mostly by this.
- **p95 latency:** The wait that 95 out of 100 requests stay within. Averages hide the slow replies that make people leave.
- **Accuracy:** The share of answers that are correct.
- **Wait budget:** The longest wait acceptable for a type of task.
- **Abandonment:** Users leaving before a reply arrives.
- **Error cost:** The harm or money lost when an answer is wrong.
- **Perceived speed:** How fast a reply feels to the user.

> 💡 **Think of It Like This**
> 
> Think of a stall at the Friday market in Mapusa. A tourist asks the price of cashews and wants an answer in a second. Another wants to rent a scooter for a week and will wait while the owner checks the papers.
> 
> The owner answers prices from memory. For rentals he checks the licence and the scooter twice even if it takes a few minutes.
> 
> **The price question has a short wait budget. The rental has a high error cost. Treating them differently is the trade off done well.**

---

## 2. A Real Story: Better but Gone

Mapusa is a town in North Goa. Its Friday market draws traders and visitors from across the region.

### 2.1 The Setup

A scooter rental and tours company in Mapusa ran a chat agent for tourists. It answered quick questions about timings and prices and also took rental bookings. Owner Anthony Fernandes had seen some wrong booking details. Developer Sneha Naik moved every message to a larger model and added a self check step.

### 2.2 What Went Wrong

Accuracy rose by about three points. Replies now took eleven seconds. Tourists asking simple questions closed the chat before the answer came and many never returned. The extra care helped bookings but hurt the far larger number of quick questions.

Chats that ended without an answer more than doubled in a week.

![A large model and a self check were used for all messages. Accuracy rose three points. Replies took eleven seconds. Tourists left before the answer](../images/aad-latency-vs-accuracy-trade-offs/slow.png)

*More accuracy for everyone cost most users.*

### 2.3 Choosing per Task

Sneha measured both sides for each type of message.

> 💡 **Step by Step**
> 
> - Messages were split into quick questions and bookings.
> - Chat logs showed how long users waited before leaving.
> - Each wrong answer type got a cost in rupees.
> - Three options were tested for each type.
> - Quick questions moved to the large model with no self check.
> - Bookings kept the self check because errors were costly.

---

## 3. Levers That Trade Speed for Accuracy

Several choices move an agent along the line between fast and careful.

![The balance depends on model size and extra checking steps and the amount of retrieval and streaming the first words](../images/aad-latency-vs-accuracy-trade-offs/levers.png)

*Each lever moves speed and care.*

| Lever | More Accurate When | Faster When |
|---|---|---|
| Model size | Larger | Smaller |
| Checking steps | Self check or second opinion | No checks |
| Retrieval | More documents | Fewer documents |
| Reasoning length | Longer thinking | Short direct answers |
| Tool calls | Verify with tools | Trust cached data |

The reasoning lever is now a direct setting on many models. Reasoning models let you choose how much they think before answering. The OpenAI API calls this reasoning effort and the Anthropic API sets a budget or effort level for extended thinking. Low effort replies faster and costs less. High effort helps with hard multi step problems. Treat it like model size and pick it per task type and not once for the whole agent.

> **Golden Rule**
> 
> Set a wait budget for each task type from real user behaviour. Users leave at very different waits for a quick question and a booking.

---

## 4. Feeling Faster Without Losing Accuracy

Some changes help speed without giving up care.

- **Stream the first words:** Users stay when text starts to appear.
- **Show progress:** Checking your licence feels better than silence.
- **Run steps in parallel:** Retrieval and tool calls at the same time.
- **Check later:** Answer now and run a slower check in the background for low risk tasks.
- **Cache common answers:** Fast and still correct.

---

## 5. Choosing With Numbers

Good choices compare value and not just accuracy.

- **Users who stay:** Measure how wait changes abandonment.
- **Value of a right answer:** What the business gains.
- **Cost of a wrong answer:** Refunds and fixes and lost trust.
- **Per task type:** Never one setting for all tasks.
- **Test with real users:** Run a small trial before switching all.

---

## 6. Latency and Accuracy in Python

This example compares three options for two task types. Each option has a wait time and an accuracy. Each task type has a patience time after which users start to leave and a cost for a wrong answer. For 1000 users the code counts who stayed and how many got right answers and the cost of errors. It picks the option with the best value counting ten rupees for each right answer minus the cost of errors.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The waits and costs are made up for teaching.

```python
OPTIONS = {
    "small model": {"seconds": 1.5, "accuracy": 0.84},
    "large model": {"seconds": 4.0, "accuracy": 0.91},
    "large plus self check": {"seconds": 11.0, "accuracy": 0.94},
}

TASKS = {
    "info question": {"share": 0.8, "error_cost": 5, "patience": 6},
    "rental booking": {"share": 0.2, "error_cost": 400, "patience": 25},
}


def stay_rate(seconds, patience):
    if seconds <= patience * 0.5:
        return 0.98
    if seconds >= patience * 2:
        return 0.30
    return 0.98 - 0.68 * (seconds - patience * 0.5) / (patience * 1.5)


def value(option, task, users=1000):
    o = OPTIONS[option]
    t = TASKS[task]
    stayed = users * stay_rate(o["seconds"], t["patience"])
    right = stayed * o["accuracy"]
    wrong = stayed - right
    return stayed, right, wrong * t["error_cost"]


def main():
    print("For 1000 users of each task type")
    print()
    for task, t in TASKS.items():
        print(f"{task}  patience about {t['patience']} s  cost of a wrong answer Rs {t['error_cost']}")
        print("  option                  wait s  users stayed  right answers  cost of errors Rs")
        best = None
        for option, o in OPTIONS.items():
            stayed, right, err = value(option, task)
            print(f"  {option:<22} {o['seconds']:>7.1f}  {stayed:>12.0f}  {right:>13.0f}  {err:>17,.0f}")
            score = right * 10 - err
            if best is None or score > best[0]:
                best = (score, option)
        print(f"  best balance at Rs 10 per right answer minus errors: {best[1]}")
        print()


main()
```

### 6.2 What You Will See

Save the file as latency_accuracy.py and run `python latency_accuracy.py`.

```text
For 1000 users of each task type

info question  patience about 6 s  cost of a wrong answer Rs 5
  option                  wait s  users stayed  right answers  cost of errors Rs
  small model                1.5           980            823                784
  large model                4.0           904            823                407
  large plus self check     11.0           376            353                113
  best balance at Rs 10 per right answer minus errors: large model

rental booking  patience about 25 s  cost of a wrong answer Rs 400
  option                  wait s  users stayed  right answers  cost of errors Rs
  small model                1.5           980            823             62,720
  large model                4.0           980            892             35,280
  large plus self check     11.0           980            921             23,520
  best balance at Rs 10 per right answer minus errors: large plus self check
```

### 6.3 How the Code Works

1. **OPTIONS.** Wait and accuracy for three setups.
2. **TASKS.** Patience and error cost for quick questions and bookings.
3. **stay_rate.** Share of users who wait for a reply of a given length.
4. **value.** Users who stayed and right answers and the cost of errors.
5. **main.** Prints every option and picks the best balance per task.

Look at quick questions. The self check gave the highest accuracy but only 376 of 1000 users stayed for an eleven second reply. The large model kept 904 users and gave the best balance. For bookings users were patient so all options kept 980 users. There the self check cut error costs from Rs 35280 to Rs 23520 and was the best choice.

### 6.4 Try These Changes Yourself

1. Make the self check take 6 seconds and see the quick question results.
2. Raise the booking error cost to Rs 1000.
3. Add a third task type for payment questions.

---

## 7. Common Mistakes

These mistakes chase one number and lose the other.

### 7.1 Mistakes Teams Make

- Raising accuracy for all tasks at any wait.
- Cutting waits for risky tasks too.
- Judging options by accuracy alone.
- No data on when users leave.
- Silence while the agent works.
- One setting for every task type.

> **Golden Rule**
> 
> Keep slow careful steps for tasks where errors are costly. Quick low risk questions need speed more than a second check.

---

## 8. Interview Questions

These questions check whether you can balance speed and accuracy.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why can more accuracy reduce value? | Users leave before slow replies arrive. |
| What is a wait budget? | The longest acceptable wait for a task type. |
| Name two levers. | Model size and checking steps. |
| How can replies feel faster? | Stream the first words and show progress. |
| When is a slow check worth it? | When a wrong answer is costly. |
| What should options be judged on? | Users served and error costs per task type. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Accuracy usually costs time.
- Set wait budgets per task type.
- Weigh error cost against users who leave.
- Stream and show progress.
- Careful steps only where errors hurt.

### 9.2 What Comes Next

All of these ideas fit into one design. The last lesson of this module **Cost-Aware Agent Architecture** brings them together.

