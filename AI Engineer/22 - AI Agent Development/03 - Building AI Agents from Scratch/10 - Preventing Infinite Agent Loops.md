# Preventing Infinite Agent Loops

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-preventing-infinite-agent-loops

An agent loop runs until a stop condition is met. Sometimes no stop condition is ever met because the agent keeps doing the same thing. It repeats one call or swings between two choices or tries new things that never teach it anything. These are agent loops that go nowhere. A large step limit will end them eventually but only after wasting money and the user's time.

![Every tool call from the model passes through a loop guard. Calls that look fine run as usual. Repeats or back and forth moves or a lack of progress stop the run and hand it over with a summary](../images/aad-preventing-infinite-agent-loops/overview.png)

*A loop guard checks every call before it runs. Stuck runs are handed over early.*

This lesson shows the three common loop patterns and a small guard that catches each one within a few steps.

---

## 1. Understanding Agent Loops

An agent can get stuck even when every single step looks reasonable on its own.

### 1.1 Why Agents Get Stuck

The model decides each step from what it sees in the history. If a tool keeps giving the same unhelpful answer the model may keep asking the same question. If two options look equally good it may keep switching. Nothing in the model itself says enough.

### 1.2 Why a Step Limit Is Not Enough

A step limit of 30 will stop a stuck run after 30 steps. That can mean two or three minutes of waiting and a pile of wasted model calls. A loop guard looks at the pattern of calls and stops a stuck run after three or four steps instead.

> 💡 **Think of It Like This**
> 
> Think of calling a busy railway enquiry number from Amritsar on a foggy December morning. The line is engaged so you press redial. Engaged again. A sensible person tries three times and then leaves a message or asks a friend at the station.
> 
> Nobody sensible presses redial forty times in a row. Nobody keeps switching between two numbers every few seconds either. After a few tries with nothing new you change your approach or ask someone for help.
> 
> **Pressing redial again and again is a repeat loop. Switching between two numbers is a back and forth loop. The sensible person who stops and asks for help is the loop guard.**

---

## 2. A Real Story: The Fog Day Rebooking

Winter fog in north India cancels many flights at once. That is exactly when a rebooking agent is needed most.

### 2.1 The Setup

A travel agency in Amritsar runs an agent that rebooks customers when their flights are cancelled. On a foggy morning Harpreet Kaur's flight to Mumbai is cancelled. The agent must search for new flights and hold a seat and confirm it with her.

### 2.2 What Went Wrong

The airline search service was overloaded and kept replying that results were being refreshed. The agent sent the same search 37 times in two minutes. In another chat it held a seat on one flight and then switched to another and then switched back again and again. Customers waited with no reply while the model calls kept adding to the bill.

### 2.3 The Loop Guard

The team added a loop guard to the runtime. It blocks a third identical call. It spots a back and forth pattern. It ends a run when three results in a row teach the agent nothing. Each stuck run goes to the travel desk with a short summary.

![Comparison of an agent with no loop guard that repeated one search 37 times and kept switching seats against an agent with a loop guard that blocks the third identical call and stops back and forth moves and hands stuck cases to the travel desk](../images/aad-preventing-infinite-agent-loops/loop-compare.png)

*The same model and tools. The guard turned minutes of looping into a quick handover.*

> 💡 **Step by Step**
> 
> - The agent searches for flights and gets results are being refreshed.
> - It sends the same search again and gets the same reply.
> - The guard sees a third identical call coming and blocks it.
> - The run stops with the reason repeat.
> - The travel desk gets the case with what was tried so far.
> - Harpreet is told someone will call her within 15 minutes.

---

## 3. Three Loop Patterns

Almost every stuck agent shows one of these three patterns.

![Three rows of calls. The same search three times. Holding AI-478 and 6E-2241 in turn four times. Searches for morning and afternoon and evening that all return zero seats. The last call in each row is shown in red where the guard steps in](../images/aad-preventing-infinite-agent-loops/patterns.png)

*Three ways to get stuck. The red box is where the guard steps in.*

Each pattern needs its own simple check.

- **Same call again:** The same tool with the same arguments is called more than twice. Count signatures made from the tool name and its sorted arguments.
- **Back and forth:** The last four calls look like A then B then A then B. The agent cannot settle between two options.
- **Nothing new:** The arguments change but the results stay the same for three steps. The agent is busy but learning nothing.

> **Golden Rule**
> 
> Block the third identical call. Two tries can be bad luck. Three identical tries is a loop.

---

## 4. Ending a Stuck Run Well

Stopping the loop is only half the job. The user still needs help and a person needs enough detail to take over.

| Loop Reason | What the User Hears | What the Travel Desk Gets |
|---|---|---|
| Same call again | A call back within 15 minutes | The search that kept failing |
| Back and forth | An advisor will confirm the best flight | The two flights the agent could not choose between |
| Nothing new | An advisor will look at other routes | Every search tried and its result |

Tell the model about a blocked call too. A short message such as this search was blocked after two identical tries often helps it change its approach if the run continues.

Some repeats are not the model's fault. In the story the search service kept replying try again. The right place to retry that is inside the tool with a short wait that grows each time. For example wait one second and then two and then four with a little random jitter so many agents do not retry at the same instant. This is called exponential backoff. These quiet retries do not cost a model call. If the tool still fails after its own retries it returns a clear error and the model should not keep asking for the same search.

---

## 5. Build a Loop Guard in Python

Here is the travel agency's loop guard with three scripted runs. One repeats a search and one switches seats and one tries new times that all return zero seats.

### 5.1 The Full Code

```python
import json

HANDOVER = {
    "repeat": "I have asked our travel desk to call you within 15 minutes with the latest options.",
    "ping_pong": "I could not settle between two flights. A travel advisor will confirm the best one with you.",
    "no_progress": "No seats are opening up right now. A travel advisor will look at other routes for you.",
    "step_limit": "This is taking too long. A travel advisor will take over.",
}


def search_flights(origin, destination, date, time="any"):
    if time == "any":
        return {"status": "updating", "message": "Results are being refreshed. Try again."}
    return {"status": "ok", "seats": 0}


def hold_seat(flight):
    return {"held": flight}


TOOLS = {"search_flights": search_flights, "hold_seat": hold_seat}


class LoopGuard:
    def __init__(self, max_repeats=2, no_progress_steps=3, max_steps=10):
        self.max_repeats = max_repeats
        self.no_progress_steps = no_progress_steps
        self.max_steps = max_steps
        self.calls = []
        self.results = []

    def before(self, name, args):
        signature = name + json.dumps(args, sort_keys=True)
        if len(self.calls) >= self.max_steps:
            return "step_limit"
        if self.calls.count(signature) >= self.max_repeats:
            return "repeat"
        recent = self.calls[-3:] + [signature]
        if len(recent) == 4 and recent[0] == recent[2] and recent[1] == recent[3] and recent[0] != recent[1]:
            return "ping_pong"
        self.calls.append(signature)
        return None

    def after(self, result):
        self.results.append(json.dumps(result, sort_keys=True))
        last = self.results[-self.no_progress_steps:]
        if len(last) == self.no_progress_steps and len(set(last)) == 1:
            return "no_progress"
        return None


def run(name, planned_calls):
    print(name)
    guard = LoopGuard()
    for step, (tool, args) in enumerate(planned_calls, start=1):
        reason = guard.before(tool, args)
        if reason:
            print(f"  step {step}: blocked {tool} because {reason}")
            return HANDOVER[reason]
        result = TOOLS[tool](**args)
        print(f"  step {step}: {tool} {args} -> {result}")
        reason = guard.after(result)
        if reason:
            print(f"  stopped after step {step} because {reason}")
            return HANDOVER[reason]
    return "Done."


if __name__ == "__main__":
    trip = {"origin": "ATQ", "destination": "BOM", "date": "2026-12-22"}
    retry_forever = [("search_flights", trip)] * 40
    flip_flop = [("hold_seat", {"flight": f}) for f in ["AI-478", "6E-2241"] * 10]
    new_args_same_answer = [("search_flights", {**trip, "time": t}) for t in ["morning", "afternoon", "evening", "night"]]

    for title, calls in [
        ("The API keeps saying try again:", retry_forever),
        ("The agent keeps switching seats:", flip_flop),
        ("New searches that learn nothing new:", new_args_same_answer),
    ]:
        print("Agent:", run(title, calls))
        print()
```

### 5.2 What You Will See

Save the file as `loop_guard.py` and run `python loop_guard.py`.

```text
The API keeps saying try again:
  step 1: search_flights {'origin': 'ATQ', 'destination': 'BOM', 'date': '2026-12-22'} -> {'status': 'updating', 'message': 'Results are being refreshed. Try again.'}
  step 2: search_flights {'origin': 'ATQ', 'destination': 'BOM', 'date': '2026-12-22'} -> {'status': 'updating', 'message': 'Results are being refreshed. Try again.'}
  step 3: blocked search_flights because repeat
Agent: I have asked our travel desk to call you within 15 minutes with the latest options.

The agent keeps switching seats:
  step 1: hold_seat {'flight': 'AI-478'} -> {'held': 'AI-478'}
  step 2: hold_seat {'flight': '6E-2241'} -> {'held': '6E-2241'}
  step 3: hold_seat {'flight': 'AI-478'} -> {'held': 'AI-478'}
  step 4: blocked hold_seat because ping_pong
Agent: I could not settle between two flights. A travel advisor will confirm the best one with you.

New searches that learn nothing new:
  step 1: search_flights {'origin': 'ATQ', 'destination': 'BOM', 'date': '2026-12-22', 'time': 'morning'} -> {'status': 'ok', 'seats': 0}
  step 2: search_flights {'origin': 'ATQ', 'destination': 'BOM', 'date': '2026-12-22', 'time': 'afternoon'} -> {'status': 'ok', 'seats': 0}
  step 3: search_flights {'origin': 'ATQ', 'destination': 'BOM', 'date': '2026-12-22', 'time': 'evening'} -> {'status': 'ok', 'seats': 0}
  stopped after step 3 because no_progress
Agent: No seats are opening up right now. A travel advisor will look at other routes for you.
```

### 5.3 How the Code Works

1. **LoopGuard.before.** Builds a signature from the tool name and sorted arguments. It blocks a repeat or a back and forth pattern or a run past the step limit.
2. **LoopGuard.after.** Remembers each result and stops the run when the last three results are the same.
3. **run.** Checks the guard before and after every call and returns a friendly handover message when the guard steps in.
4. **HANDOVER.** Maps each loop reason to what the customer is told.
5. **The three plans.** Stand in for three stuck models so each pattern can be seen on its own.

### 5.4 Try These Changes Yourself

1. Set `max_repeats` to 4 and count how many more searches run before the guard steps in.
2. Make the evening search return one seat. The results now change so the no progress rule no longer fires after step 3 and the night search runs too.
3. Add a third flight so the plan cycles through three flights. The back and forth check only looks for two options so it misses this. Watch the repeat check catch the cycle at step 7 when the first flight is held for the third time.

---

## 6. Common Mistakes

Loop protection is often added only after the first large bill.

### 6.1 Mistakes Teams Make

- Relying only on a high step limit.
- Comparing tool calls by name only so different arguments look like repeats.
- Stopping the loop without telling the user what happens next.
- Handing a stuck case to staff with no record of what was tried.
- Retrying a busy service instantly instead of waiting a little between tries.

> **Golden Rule**
> 
> Compare calls by tool name and arguments together. A search for a different date is progress while the same search again is a loop.

---

## 7. Interview Questions

Loop questions test whether you have run agents long enough to see them get stuck.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is a step limit not enough to stop loops? | It stops them only after many wasted steps. A loop guard catches them in a few. |
| How do you detect a repeated call? | Count signatures made from the tool name and its sorted arguments. |
| What is a back and forth loop? | The agent switches between two actions such as A then B then A then B. |
| How do you spot a run with no progress? | The results stay the same for several steps even though the calls change. |
| What should happen after a loop is detected? | Stop and tell the user what happens next and hand the case over with a summary. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Agents can get stuck even when each step looks sensible.
- Watch for repeats and swings between two options and runs that learn nothing.
- Build call signatures from the tool name and sorted arguments.
- Two identical tries are allowed and a third is not.
- Hand stuck runs to a person with a summary.
- Keep a step limit as the last safety net.

### 8.2 What Comes Next

Loops are one way an agent wastes steps and tokens. In the next lesson **Limiting Execution Steps and Tokens** you will set clear budgets for every run.

