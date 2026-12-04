# Handling Agent Errors

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-agent-errors

Things go wrong in every agent. A service is busy. A user types the wrong code. The model asks for a tool nobody built. A rule blocks an action. Treating all of these the same way is the most common error handling mistake. Retrying a wrong code wastes time. Giving up on a busy service too early fails the user. Good agents sort each error by its kind and pick the right next move.

![An error is sorted by kind. Temporary errors are retried with growing waits. Bad input goes back to the model as a tool result. Not allowed errors are explained to the user. Errors that keep failing stop the run gracefully and hand it over](../images/aad-handling-agent-errors/overview.png)

*The four main kinds of error and their next moves. Model mistakes are handled like bad input by telling the model what went wrong.*

This lesson shows how to sort errors and how to handle each kind so the user always gets a useful answer.

---

## 1. Understanding Agent Errors

Errors in an agent come from four places. Outside tools can fail. The model can ask for the wrong thing. Business rules can block an action. The runtime itself can hit a limit.

### 1.1 Where Errors Come From

| Source | Examples |
|---|---|
| Outside tools | Timeouts and busy services and records that do not exist |
| The model | An unknown tool or arguments with the wrong type |
| Business rules | An action the user is not allowed to take |
| The runtime | A budget or step limit that has been reached |

### 1.2 Why Kind Matters More Than Source

The right response depends on whether trying again could help. A busy service may answer in a second. A made up course code will stay made up no matter how often you ask. So the first job is always to decide which kind of error it is.

> 💡 **Think of It Like This**
> 
> Think of the admission office of a college in Mangaluru on result day. The printer jams. The clerk waits a minute and tries again. A student gives a roll number with a missing digit. The clerk does not keep typing it. He asks the student to check it.
> 
> A parent asks to skip the fee for now. The clerk explains the rule politely. If the university server stays down all afternoon he writes down the student's details and promises a call once it is back.
> 
> **The jammed printer is a temporary error. The wrong roll number is bad input. Skipping the fee is not allowed. The server that stays down is the case where the agent stops gracefully and hands over.**

---

## 2. A Real Story: Result Day Rush

Result day brings the heaviest traffic of the year. Every weak spot in error handling shows up at once.

### 2.1 The Setup

Prajwal built an admissions helper for a college in Mangaluru. Students like Shreya use it to check their marks and see seats left in a course and pay the application fee and ask about hostels.

### 2.2 What Went Wrong

The first version wrapped everything in one catch block. When the marks service was busy the agent gave up after one try and said something went wrong. When a student typed a wrong course code the agent retried the same call five times. Students saw the same vague message for every problem and the team could not tell which errors were common.

### 2.3 Errors Sorted by Kind

Prajwal sorted every error into a kind and gave each kind its own next move. Temporary errors are retried with growing waits. Bad input goes back to the model. Rules are explained. Errors that keep failing end in a saved request and a promised call back.

![Comparison of one catch block that gave up on busy services and retried wrong codes and showed a vague message against errors sorted by kind where each kind has its own next move](../images/aad-handling-agent-errors/errors-compare.png)

*The same errors happened. Each one now led somewhere useful.*

> 💡 **Step by Step**
> 
> - Shreya asks for her marks. The service replies 503 busy twice. The agent waits 0.1 seconds and then 0.2 seconds and the third try returns her marks.
> - She asks about a course coded BCA-X. No such course exists so the error goes back to the model which asks her to check the code.
> - She tries to pay the fee. A rule says payments need a parent's approval so the agent explains the rule.
> - The model asks for a tool called get_results by mistake. It is told the real tool names and tries again.
> - She asks about hostels. That system fails three times in a row so the agent saves the request and promises a call back.
> - Every error is logged with its kind so the team can see what failed most on result day.

---

## 3. Handling Each Kind of Error

Here is the next move for each kind of error. Write these rules into the runtime so every tool follows them.

- **Temporary:** Timeouts and busy services and rate limits. Retry a few times with a growing wait between tries.
- **Bad input:** Wrong codes and missing records and wrong argument types. Do not retry. Send the error to the model as a tool result so it can fix the input or ask the user.
- **Model mistake:** An unknown tool name or an answer in the wrong format. Tell the model exactly what was wrong and what is allowed.
- **Not allowed:** A business rule blocks the action. Explain the rule to the user and suggest the allowed way.
- **Keeps failing:** Retries are used up or a limit is reached. Stop gracefully and save the request and tell the user what happens next.

> **Golden Rule**
> 
> Never retry an error that cannot fix itself. A wrong code will be just as wrong on the fifth attempt.

---

## 4. Retrying With Growing Waits

When a service is busy every client retrying at once makes it busier. Waiting a little longer after each failure gives the service room to recover.

![Try 1 fails with 503 busy and the agent waits 0.1 seconds. Try 2 fails and it waits 0.2 seconds. Try 3 returns the marks](../images/aad-handling-agent-errors/backoff.png)

*Each wait is double the one before. Three tries is usually enough.*

This pattern is called exponential backoff. Real systems also add a small random amount to each wait called jitter. Jitter stops thousands of clients from retrying at exactly the same moment. Always cap the number of tries so a broken service cannot hold the agent forever.

```python
import random


def backoff_waits(tries, first_wait=0.5, cap=8.0):
    waits = []
    for attempt in range(tries):
        ceiling = min(cap, first_wait * 2 ** attempt)
        waits.append(round(random.uniform(0, ceiling), 2))
    return waits


random.seed(7)
print("plain doubling:", [min(8.0, 0.5 * 2 ** n) for n in range(5)])
print("with jitter:   ", backoff_waits(5))
```

```text
plain doubling: [0.5, 1.0, 2.0, 4.0, 8.0]
with jitter:    [0.16, 0.15, 1.3, 0.29, 4.29]
```

This style is called full jitter. Each wait is a random value between zero and the doubled ceiling. The cap stops the waits from growing without end. When a service replies 429 with a `Retry-After` header use that value instead of your own guess because the service is telling you exactly when to come back.

> **Two Things to Know**
> 
> The official OpenAI and Anthropic Python SDKs already retry connection errors and rate limits and server errors twice by default with backoff. You can change this with the `max_retries` setting on the client. Your own retry loop is for your tools. Also never blindly retry an action that changes something such as a payment. A timeout does not tell you whether the payment went through. The lesson **Idempotency in Tool Execution** later in this course shows how to retry such actions safely.

---

## 5. Build Error Handling in Python

Here is Prajwal's error handling with five fake tools that fail in different ways. The output shows how each kind is handled.

### 5.1 The Full Code

```python
import time


class TemporaryError(Exception):
    pass


class NotFoundError(Exception):
    pass


class NotAllowedError(Exception):
    pass


calls = {"get_result": 0}


def get_result(roll_no):
    calls["get_result"] += 1
    if calls["get_result"] < 3:
        raise TemporaryError("503 marks service busy")
    return {"roll_no": roll_no, "percent": 87.4, "rank": 412}


def get_course(code):
    courses = {"BCA": {"seats_left": 18}, "BCOM": {"seats_left": 6}}
    if code not in courses:
        raise NotFoundError(f"no course with code {code}")
    return courses[code]


def pay_fee(student, amount):
    raise NotAllowedError("fee payments need a parent's approval in the app")


def get_hostel(student):
    raise TimeoutError("hostel system did not reply")


TOOLS = {"get_result": get_result, "get_course": get_course, "pay_fee": pay_fee, "get_hostel": get_hostel}


def kind_of(error):
    if isinstance(error, (TemporaryError, TimeoutError, ConnectionError)):
        return "temporary"
    if isinstance(error, (NotFoundError, ValueError, TypeError)):
        return "bad_input"
    if isinstance(error, NotAllowedError):
        return "not_allowed"
    return "unknown"


def run_tool(name, args, max_tries=3, first_wait=0.1):
    if name not in TOOLS:
        return {"error": f"There is no tool named {name}. Available tools are {', '.join(TOOLS)}.", "kind": "model_mistake"}
    wait = first_wait
    for attempt in range(1, max_tries + 1):
        try:
            return {"ok": TOOLS[name](**args)}
        except Exception as error:
            kind = kind_of(error)
            if kind == "temporary" and attempt < max_tries:
                print(f"    try {attempt} failed with {error}. Waiting {wait} s")
                time.sleep(wait)
                wait = round(wait * 2, 2)
                continue
            if kind == "temporary":
                return {"error": f"{error} after {max_tries} tries", "kind": "gave_up"}
            return {"error": str(error), "kind": kind}


NEXT_MOVE = {
    "bad_input": "send the error to the model so it can ask the student",
    "not_allowed": "explain the rule to the student",
    "model_mistake": "tell the model the correct tool names",
    "gave_up": "save the request and promise a call back",
    "unknown": "log it for the team and give the student a safe general reply",
}


if __name__ == "__main__":
    cases = [
        ("get_result", {"roll_no": "MNG-24-1187"}),
        ("get_course", {"code": "BCA-X"}),
        ("pay_fee", {"student": "Shreya", "amount": 1500}),
        ("get_results", {"roll_no": "MNG-24-1187"}),
        ("get_hostel", {"student": "Shreya"}),
    ]
    for name, args in cases:
        print(f"{name}({args})")
        outcome = run_tool(name, args)
        if "ok" in outcome:
            print(f"    ok -> {outcome['ok']}")
        else:
            print(f"    {outcome['kind']}: {outcome['error']}")
            print(f"    next move: {NEXT_MOVE[outcome['kind']]}")
        print()
```

### 5.2 What You Will See

Save the file as `admission_errors.py` and run `python admission_errors.py`.

```text
get_result({'roll_no': 'MNG-24-1187'})
    try 1 failed with 503 marks service busy. Waiting 0.1 s
    try 2 failed with 503 marks service busy. Waiting 0.2 s
    ok -> {'roll_no': 'MNG-24-1187', 'percent': 87.4, 'rank': 412}

get_course({'code': 'BCA-X'})
    bad_input: no course with code BCA-X
    next move: send the error to the model so it can ask the student

pay_fee({'student': 'Shreya', 'amount': 1500})
    not_allowed: fee payments need a parent's approval in the app
    next move: explain the rule to the student

get_results({'roll_no': 'MNG-24-1187'})
    model_mistake: There is no tool named get_results. Available tools are get_result, get_course, pay_fee, get_hostel.
    next move: tell the model the correct tool names

get_hostel({'student': 'Shreya'})
    try 1 failed with hostel system did not reply. Waiting 0.1 s
    try 2 failed with hostel system did not reply. Waiting 0.2 s
    gave_up: hostel system did not reply after 3 tries
    next move: save the request and promise a call back
```

### 5.3 How the Code Works

1. **The error classes.** TemporaryError and NotFoundError and NotAllowedError give each problem a clear type.
2. **kind_of.** Sorts any exception into temporary or bad input or not allowed. Anything it does not recognise becomes unknown.
3. **run_tool.** Checks the tool name first. It retries only temporary errors and doubles the wait each time.
4. **The outcome.** Every call ends with either a result or an error with a kind. Nothing crashes.
5. **NEXT_MOVE.** Maps each kind to what the agent should do next. It includes unknown so a surprise exception still gets a safe reply instead of a crash.

### 5.4 Try These Changes Yourself

1. Make the marks service fail four times. The agent should give up after three tries and promise a call back.
2. Add a small random jitter to each wait and print it.
3. Change `pay_fee` so it first checks that `amount` is an int and raises `TypeError` if not. Call it with `"1500"` as text and see it sorted as bad input before the rule is even checked.
4. Make `get_course` raise `KeyError` instead of `NotFoundError` and check that it is handled as unknown.

---

## 6. Common Mistakes

Error handling is often written last and in a hurry. These mistakes follow.

### 6.1 Mistakes Teams Make

- Catching every error in one place and showing the same vague message.
- Retrying errors that cannot fix themselves such as a missing record.
- Retrying instantly with no wait so a busy service gets even busier.
- Showing raw technical error text to users.
- Not logging the kind of each error so patterns stay hidden.

> **Golden Rule**
> 
> Log every error with its kind and its tool. After one busy day the log will show exactly where to improve.

---

## 7. Interview Questions

Error handling questions separate people who have run agents in production from people who have only built demos.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why sort errors by kind? | Because the right response depends on whether trying again can help. |
| Which errors should be retried? | Temporary ones such as a slow reply or a busy server or a rate limit. |
| What is exponential backoff? | Waiting longer after each failed try such as 0.1 then 0.2 then 0.4 seconds. |
| Is it safe to retry a payment that timed out? | Not blindly. The first try may have succeeded so the retry must use an idempotency key or check the status first. |
| What is jitter? | A random amount added to each wait so many clients do not retry at the same moment. |
| Why send bad input errors to the model? | So it can fix the input or ask the user instead of the run failing. |
| What should happen when retries run out? | Stop gracefully and save the request and tell the user what happens next. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Errors come from tools and the model and business rules and the runtime.
- Sort each error by kind before choosing the next move.
- Retry only temporary errors with growing waits.
- Send bad input and model mistakes back to the model.
- Explain rules to the user in plain words.
- When retries run out stop gracefully and hand over.

### 8.2 What Comes Next

You now have every piece of a solid agent runtime. In the last lesson of this module **Building a Reusable Agent Engine** you will put them all together into one engine that any agent can use.

