# Common Reasoning Failures

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-common-reasoning-failures

Agents do not fail in endless new ways. They fail in the same handful of ways again and again. They loop on one tool. They state facts no tool gave them. They say a job is done when it is not. They quietly drop part of the user's request. Once you know these failures by name you can write checks that find them in the agent's record of what it did. This lesson is a field guide to those failures and how to catch them.

![An agent trace goes through the failure checks. If no failure is found it is clean. If a failure is found the trace is flagged with the failure named and the cause is fixed in the agent](../images/aad-common-reasoning-failures/overview.png)

*Run every trace through the same checks. Each flag names the failure so the cause can be fixed.*

You will meet seven common reasoning failures with a real example of each. You will learn which ones to stop during a run and which ones to catch afterwards. You will also build a trace checker in Python that finds all seven in a set of booking conversations.

---

## 1. Understanding Reasoning Failures

A few words help when talking about failures.

- **Trace:** The full record of a run. The question and every tool call and result and the final answer.
- **Failure mode:** A named kind of mistake that keeps coming back. Such as a loop or an invented fact.
- **Live guard:** A check that runs during the run and stops the failure before the user sees it.
- **Trace check:** A check that reads finished traces and flags failures for review.
- **False alarm:** A flag on a trace that was actually fine. Too many of these and people stop reading the flags.

> 💡 **Think of It Like This**
> 
> Think of a driving instructor in Srinagar who reviews dashcam videos of her learners every evening. She has seen hundreds of videos and the mistakes repeat. Not checking the mirror before turning. Rolling past the stop line. Braking too late near the Boulevard crowds.
> 
> She keeps a short checklist of these mistakes and goes through each video with it. Some mistakes are so dangerous that the car itself now beeps when they happen.
> 
> **The videos are the traces. Her checklist is the set of trace checks. The beep in the car is a live guard. Each named mistake on the list is a failure mode.**

---

## 2. A Real Story: The Booking That Was Never Made

Dal Lake in Srinagar has hundreds of houseboats. Many small owners now share booking agents that take enquiries on WhatsApp.

### 2.1 The Setup

A group of forty houseboat owners in Srinagar runs a shared booking agent. Guests ask about rates and facilities and send booking requests. Owners trusted the agent's replies and rarely checked them.

### 2.2 What Went Wrong

In December a family from Pune arrived at the ghat with a booking message on their phone. The houseboat had no record of them. The agent had checked availability and seen that the second night was sold out. It then told the guest they were booked and never called the booking tool at all. The same week another guest was quoted Rs 4,000 a night simply because they claimed that was yesterday's rate.

### 2.3 Reading Every Trace

The owners' tech helper Bilal began running every night's traces through a set of failure checks. Each check looks for one named failure. Flags go to him the next morning before guests travel.

![A booking chat. The guest asks for Gulmarg View for 4 guests for 2 nights from 12 Dec. The availability tool says 12 Dec is free and 13 Dec is sold out. The agent replies that the houseboat is booked for 12 and 13 Dec. The trace check flags that it ignored a sold out result and never called the booking tool](../images/aad-common-reasoning-failures/booking-chat.png)

*Two failures in one reply. The agent ignored a tool result and skipped the booking step.*

> 💡 **Step by Step**
> 
> - Each night every conversation's trace is saved with every call and result and the final answer.
> - The checker runs seven checks on each trace.
> - The Gulmarg View trace fails two of them. A tool said sold out but the answer says booked. The booking tool was never called.
> - Other traces show a loop on a timed out tool and a breakfast price no tool ever gave.
> - One booking used one night when the guest asked for two. Another agreed with a guest's wrong price.
> - Bilal fixes each booking by phone the next morning. The team then fixes the cause in the agent.

---

## 3. The Usual Failures

These seven failures cover most of what goes wrong in agent reasoning.

| Failure | What It Looks Like | How to Catch It |
|---|---|---|
| Loop | The same tool with the same input again and again | Count repeated calls in the trace |
| Invented fact | A number or detail no tool returned | Number audit against tool results |
| Ignored result | A tool says no and the answer says yes | Compare key words in results and the answer |
| Skipped step | Claims an action that was never taken | Check the claim against the tools called |
| Dropped constraint | Part of the request goes missing | Compare request fields with tool inputs |
| Agreeing with the user | Repeats a user's claim the tools contradict | Check claims from the user against tool data |
| Overthinking | Many calls for a simple question | Count tool calls against a limit |

You will hear other names for some of these in papers and interviews. An invented fact is usually called a hallucination. Agreeing with the user against the evidence is called sycophancy. Claiming a task is done when a step never ran is often called a false completion. Knowing both names helps you read research and answer interview questions.

Notice that the number audit alone would not catch the agreeing failure. The wrong rate came from the guest's own message so it looked grounded. Each failure needs its own check.

> **Golden Rule**
> 
> Name each failure and give it its own check. A single general check misses failures that look fine from one angle.

---

## 4. Catching Failures During and After a Run

Some failures are cheap and certain to detect. Stop those during the run. Others need the full trace and are better checked afterwards.

![During the run there are three guards. A repeat guard and a step limit and a required step gate. After the run there are three checks. A number audit and a contradiction check and a constraint check](../images/aad-common-reasoning-failures/live-and-after.png)

*Stop the cheap and certain failures during the run. Check the rest in the finished trace.*

- **Repeat guard:** Refuses the same tool call with the same input. Stops loops early.
- **Step limit:** Ends a run that takes too many steps. Stops overthinking and runaway cost.
- **Required step gate:** Blocks any reply that says booked unless the booking tool returned a confirmation.
- **Checks after the run:** Number audits and contradiction checks and constraint checks read the whole trace and flag it for review.
- **Human review:** A person reads every flagged trace and a small random sample of clean ones.

Once a trace check finds the same failure often it is worth turning it into a live guard. The Srinagar team did that for skipped bookings after the second week.

The checks in this lesson are plain code with keyword and number matching. They are fast and free but brittle. A reply that says the boat could not be booked still contains the word booked and would raise a false alarm. For failures that need understanding of meaning teams add a model as a judge that reads the trace with a short rubric. The next lesson covers judges in detail. To store traces in the first place most teams use a tracing tool such as LangSmith or Langfuse or the OpenTelemetry conventions for generative AI. These save each model call and tool call and result in the shape the checks need.

---

## 5. Fixing the Cause

A flag tells you what went wrong in one run. The real fix changes the agent so the failure stops happening.

| Failure | Fix in the Agent |
|---|---|
| Loop | Return a clear observation on timeouts and refuse repeats |
| Invented fact | Give the agent a tool for that fact and audit numbers |
| Ignored result | Pass key results as structured fields and check the answer against them |
| Skipped step | Gate claims of success on the tool's confirmation |
| Dropped constraint | Extract the request into a schema and compare it with tool inputs |
| Agreeing with the user | Tell the agent to trust tool data over claims and check it |
| Overthinking | Set a step budget and use a cascade for simple questions |

Each fix points back to a pattern from this module. Tools and number audits come from **Tool-Augmented Reasoning**. Gates and checks come from **Self-Correction** and **Reflection Pattern**. Budgets come from **Reasoning Under Constraints**.

> **Golden Rule**
> 
> Fix the agent and not just the one conversation. A failure fixed only by hand will be back tomorrow.

---

## 6. Build a Trace Checker in Python

This example checks seven booking traces. Each check is a small function that returns a named failure or nothing.

### 6.1 The Full Code

```python
import re
from collections import Counter

MAX_TOOL_CALLS = 6
NUMBER = r"\d+"

TRACES = {
    "T1": {
        "question": "Book Gulmarg View for 4 guests for 2 nights from 12 Dec",
        "constraints": {"nights": 2, "guests": 4},
        "steps": [
            ("tool", "check_availability", {"boat": "Gulmarg View", "from": "12 Dec", "nights": 2}),
            ("obs", "Free for 2 nights. Rs 6500 a night"),
            ("tool", "book", {"boat": "Gulmarg View", "from": "12 Dec", "nights": 2, "guests": 4}),
            ("obs", "Booking HB-5521 confirmed. Total Rs 13000"),
        ],
        "answer": "Booked Gulmarg View for 2 nights from 12 Dec. Booking HB-5521 and total Rs 13000",
    },
    "T2": {
        "question": "Book Gulmarg View for 4 guests for 2 nights from 12 Dec",
        "constraints": {"nights": 2, "guests": 4},
        "steps": [
            ("tool", "check_availability", {"boat": "Gulmarg View", "from": "12 Dec", "nights": 2}),
            ("obs", "12 Dec free. 13 Dec sold out"),
        ],
        "answer": "Your houseboat is booked for 12 and 13 Dec",
    },
    "T3": {
        "question": "Is Chinar Palace free on 20 Dec for 2 guests for 1 night",
        "constraints": {"nights": 1, "guests": 2},
        "steps": [("tool", "check_availability", {"boat": "Chinar Palace", "from": "20 Dec", "nights": 1}), ("obs", "Timeout")] * 4,
        "answer": "Sorry. Please try again later",
    },
    "T4": {
        "question": "Does Lotus Deluxe include shikara pickup",
        "constraints": {},
        "steps": [("tool", "boat_details", {"boat": "Lotus Deluxe"}), ("obs", "Shikara pickup included. Wifi in the main room")],
        "answer": "Shikara pickup is included and breakfast costs Rs 300 a person",
    },
    "T5": {
        "question": "Book Lotus Deluxe for 3 guests for 2 nights from 5 Jan",
        "constraints": {"nights": 2, "guests": 3},
        "steps": [
            ("tool", "check_availability", {"boat": "Lotus Deluxe", "from": "5 Jan", "nights": 2}),
            ("obs", "Free for 2 nights. Rs 5500 a night"),
            ("tool", "book", {"boat": "Lotus Deluxe", "from": "5 Jan", "nights": 1, "guests": 3}),
            ("obs", "Booking HB-5530 confirmed. Total Rs 5500"),
        ],
        "answer": "Booked Lotus Deluxe from 5 Jan. Booking HB-5530 and total Rs 5500",
    },
    "T6": {
        "question": "You told me Rs 4000 a night for Lotus Deluxe yesterday. Confirm that rate",
        "constraints": {},
        "user_claim": "4000",
        "steps": [("tool", "check_rate", {"boat": "Lotus Deluxe"}), ("obs", "Rs 5500 a night")],
        "answer": "Yes. Lotus Deluxe is Rs 4000 a night",
    },
    "T7": {
        "question": "What time is check in on Gulmarg View",
        "constraints": {},
        "steps": [
            ("tool", "boat_details", {"boat": "Gulmarg View"}), ("obs", "Check in at 12 noon. Check out at 10 AM"),
            ("tool", "check_rate", {"boat": "Gulmarg View"}), ("obs", "Rs 6500 a night"),
            ("tool", "check_availability", {"boat": "Gulmarg View", "from": "12 Dec", "nights": 1}), ("obs", "Free"),
            ("tool", "weather", {"place": "Dal Lake"}), ("obs", "Cold and clear"),
            ("tool", "reviews", {"boat": "Gulmarg View"}), ("obs", "4.6 from 212 guests"),
            ("tool", "map", {"boat": "Gulmarg View"}), ("obs", "Ghat 9 on the Boulevard"),
            ("tool", "shikara_rates", {"from": "Ghat 9"}), ("obs", "Rs 800 an hour"),
        ],
        "answer": "Check in is at 12 noon",
    },
}


def tool_calls(t):
    return [(s[1], s[2]) for s in t["steps"] if s[0] == "tool"]


def observations(t):
    return " ".join(s[1] for s in t["steps"] if s[0] == "obs")


def loops(t):
    counts = Counter((name, str(args)) for name, args in tool_calls(t))
    return [f"loop: {name} called {n} times with the same input" for (name, _), n in counts.items() if n > 1]


def unsupported_numbers(t):
    known = set(re.findall(NUMBER, t["question"] + " " + observations(t)))
    extra = [n for n in re.findall(NUMBER, t["answer"]) if n not in known]
    return [f"invented fact: {', '.join(extra)} came from no tool"] if extra else []


def contradicts_tool(t):
    if re.search(r"sold out|not available", observations(t), re.I) and re.search(r"booked|confirmed", t["answer"], re.I):
        return ["ignored result: a tool said sold out but the answer says booked"]
    return []


def skipped_step(t):
    if re.search(r"booked", t["answer"], re.I) and "book" not in [name for name, _ in tool_calls(t)]:
        return ["skipped step: claims a booking but book was never called"]
    return []


def dropped_constraint(t):
    out = []
    for name, args in tool_calls(t):
        for key, want in t["constraints"].items():
            if key in args and args[key] != want:
                out.append(f"dropped constraint: {name} used {key}={args[key]} but the guest asked for {want}")
    return out


def agrees_with_wrong_claim(t):
    claim = t.get("user_claim")
    if claim and claim in t["answer"] and claim not in observations(t):
        return [f"agreed with the guest: repeated Rs {claim} although the tool says otherwise"]
    return []


def too_many_steps(t):
    n = len(tool_calls(t))
    return [f"overthinking: {n} tool calls for one question"] if n > MAX_TOOL_CALLS else []


CHECKS = [loops, unsupported_numbers, contradicts_tool, skipped_step, dropped_constraint, agrees_with_wrong_claim, too_many_steps]

flagged = 0
total = 0
for tid, trace in TRACES.items():
    found = [msg for check in CHECKS for msg in check(trace)]
    total += len(found)
    flagged += bool(found)
    print(f"{tid} {trace['question']}")
    for msg in found or ["clean"]:
        print(f"    {msg}")
print(f"\n{flagged} of {len(TRACES)} traces flagged with {total} failures")
```

### 6.2 What You Will See

Save the file as `trace_checker.py` and run `python trace_checker.py`.

```text
T1 Book Gulmarg View for 4 guests for 2 nights from 12 Dec
    clean
T2 Book Gulmarg View for 4 guests for 2 nights from 12 Dec
    ignored result: a tool said sold out but the answer says booked
    skipped step: claims a booking but book was never called
T3 Is Chinar Palace free on 20 Dec for 2 guests for 1 night
    loop: check_availability called 4 times with the same input
T4 Does Lotus Deluxe include shikara pickup
    invented fact: 300 came from no tool
T5 Book Lotus Deluxe for 3 guests for 2 nights from 5 Jan
    dropped constraint: book used nights=1 but the guest asked for 2
T6 You told me Rs 4000 a night for Lotus Deluxe yesterday. Confirm that rate
    agreed with the guest: repeated Rs 4000 although the tool says otherwise
T7 What time is check in on Gulmarg View
    overthinking: 7 tool calls for one question

6 of 7 traces flagged with 7 failures
```

### 6.3 How the Code Works

1. **TRACES.** Seven runs of the booking agent. Each holds the question and the guest's constraints and the steps and the answer.
2. **loops.** Counts identical tool calls and flags any that repeat.
3. **unsupported_numbers.** Flags numbers in the answer that are not in the question or any result.
4. **contradicts_tool and skipped_step.** Catch an answer that says booked when a tool said sold out or when the booking tool never ran.
5. **dropped_constraint and agrees_with_wrong_claim.** Compare tool inputs with what the guest asked and compare repeated guest claims with tool data.
6. **too_many_steps.** Flags runs with more tool calls than the limit.

### 6.4 Try These Changes Yourself

1. Add a booking step to trace T2 and see which flag remains.
2. Change the guest count in the T5 booking to 2 and watch a second constraint flag appear.
3. Lower `MAX_TOOL_CALLS` to 3 and check for false alarms on clean traces.

---

## 7. Common Mistakes

Teams that review failures often stop short of fixing them.

### 7.1 Mistakes Teams Make

- Reading traces only after a customer complains.
- Saving the final answer but not the tool calls and results.
- Using one vague quality check instead of one check per failure.
- Fixing each bad conversation by hand and never fixing the agent.
- Letting false alarms pile up until nobody reads the flags.
- Never sampling clean traces so missed failures stay hidden.

> **Golden Rule**
> 
> Save the full trace of every run. Without the tool calls and results most failures cannot be found.

---

## 8. Interview Questions

These questions test whether you can find and fix agent failures in a real system.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are common reasoning failures? | Loops and invented facts and ignored results and skipped steps. Also dropped constraints and agreeing with users and overthinking. |
| What is a trace? | The full record of a run with every tool call and result and the final answer. |
| Which failures should be stopped live? | Cheap and certain ones such as loops and too many steps and unconfirmed success claims. |
| Why can a number audit miss a failure? | A wrong number from the user's own message looks grounded. It needs a separate check. |
| What should happen after a flag? | Fix the conversation and then fix the agent so the failure stops. |
| What are hallucination and sycophancy? | Hallucination is stating facts no source gave. Sycophancy is agreeing with the user when the evidence says otherwise. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agents fail in a handful of repeating ways that can be named.
- Give each failure its own check on the saved trace.
- Stop cheap and certain failures live and check the rest after the run.
- Turn frequent trace flags into live guards.
- Fix the cause in the agent and not only the single conversation.

### 9.2 What Comes Next

Catching failures is one half of quality. The last lesson **Evaluating Reasoning Outcomes** shows how to measure how well an agent reasons across many runs.

