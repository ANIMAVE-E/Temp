# Implementing Execution Steps

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-implementing-execution-steps

Every agent run is a chain of small pieces of work. A model call is one piece. Running a tool is another. These pieces are called execution steps. If each step is run carefully the whole agent becomes safer and easier to debug. If steps are run carelessly one bad argument or one slow API can stop everything.

![A tool call from the model is checked for valid arguments. Invalid calls are recorded and sent back to the model. Valid calls run with a timeout and every step is saved as a record with its status and output and time](../images/aad-implementing-execution-steps/overview.png)

*Check first and then run with a timeout and always write a record.*

This lesson builds a step executor that checks arguments and limits time and runs independent steps together and records every step.

---

## 1. Understanding Execution Steps

A step is the smallest unit of work the runtime runs and records.

### 1.1 Two Kinds of Steps

A model step sends the history to the model and gets a reply. A tool step runs one tool call that the model requested. Most of the risk sits in tool steps because they talk to outside systems.

### 1.2 What a Step Record Holds

| Field | Example |
|---|---|
| id | s3 |
| tool | supplier_status |
| status | ok or invalid or timeout or error |
| output | The result or the reason it failed |
| seconds | How long the step took |

> 💡 **Think of It Like This**
> 
> Think of the dispatch counter at a busy biryani kitchen in Hyderabad. Every order slip is checked before cooking starts. A slip that says fifty plates in words gets sent back to be written properly.
> 
> Each dish has a time limit. If the supplier does not deliver the rice in time the counter moves on and tells the manager. Raita and salad are made by different cooks at the same time. Every slip is filed with the time it was finished.
> 
> **Each order slip is a step. The checks at the counter are validation. The time limit is the timeout. Cooks working side by side are parallel steps. The filed slips are the step records.**

---

## 2. A Real Story: The Bulk Biryani Orders

Bulk food orders are time sensitive. A frozen chat can lose a wedding order.

### 2.1 The Setup

Sana builds an agent for a biryani kitchen in Hyderabad that takes bulk orders from offices and weddings. The agent quotes a price and checks kitchen capacity and finds a delivery slot. It also asks the rice supplier whether stock is available.

### 2.2 What Went Wrong

Three problems showed up in the first week. Once the model sent the number of plates as the word fifty and the pricing tool crashed with a confusing error. On another day the supplier API stopped replying and the chat froze for several minutes. Every reply was also slow because the kitchen check and the delivery check ran one after the other.

### 2.3 The Step Executor

Sana put a step executor between the loop and the tools. It checks arguments against a schema and stops any call that takes more than one second. It runs independent calls together and writes a record for every step.

![Comparison of tools called directly where a bad argument crashed and a slow API froze the chat against a step executor that catches bad arguments and stops slow calls and runs checks together and records every step](../images/aad-implementing-execution-steps/steps-compare.png)

*The same tools. The executor made each call safe and visible.*

> 💡 **Step by Step**
> 
> - The model asks for a quote with plates set to the word fifty. Validation fails and the model is told plates should be a number.
> - It tries again with 50. The step runs and returns ₹14,000.
> - Next the supplier check is sent. No reply comes within one second so the step ends as a timeout.
> - The model asks for the kitchen check and the delivery slot in one reply.
> - Both run at the same time and finish in about 0.3 seconds instead of 0.6.
> - Every one of these steps is saved with its status and output and time.

---

## 3. Running a Tool Step Safely

Each tool step goes through the same short pipeline. Skipping any stage brings back one of the problems from the story.

- **Look up the tool:** An unknown tool name ends the step as invalid with a clear message.
- **Validate the arguments:** Check that required fields are present and have the right type. Send any problem back to the model in plain words.
- **Run with a timeout:** Wait only as long as the tool deserves. A slow tool must never freeze the whole agent.
- **Catch every error:** An exception becomes an error status with a short message.
- **Write the record:** Save the status and output and time whether the step worked or not.

> **Golden Rule**
> 
> Validate arguments before running any tool. A clear message such as plates should be int lets the model fix its own mistake on the next attempt.

Many model APIs now offer a strict mode for tool calling that makes the model's arguments follow the tool's JSON schema. It helps a lot but keep your own check as well. Strict mode cannot know business rules such as plates must be more than zero and not every model or provider supports it.

---

## 4. Running Independent Steps Together

Models often ask for several tools in one reply. When those calls do not depend on each other there is no reason to wait for one before starting the next.

![The model asks for check_kitchen and get_delivery_slot together. Both run at the same time and the runtime waits for both so the total time is about the time of the slower one](../images/aad-implementing-execution-steps/parallel.png)

*Two independent steps side by side. The total wait is the slower step and not the sum.*

Only run steps together when neither needs the other's result. A delivery slot does not depend on kitchen capacity so they can run side by side. Booking a slot after checking capacity would need to wait.

| Calls | Run Them Together? |
|---|---|
| Kitchen check and delivery slot | Yes because neither needs the other |
| Price quote and then place the order | No because the order needs the quote |
| Two reads from different systems | Usually yes |
| Two writes to the same record | No because they can clash |

---

## 5. Build a Step Executor in Python

Here is Sana's step executor. It validates arguments with a small schema and runs each tool in a worker thread with a one second timeout. It also runs two independent steps together.

### 5.1 The Full Code

```python
import time
from concurrent.futures import ThreadPoolExecutor
from concurrent.futures import TimeoutError as StepTimeout

TIMEOUT_SECONDS = 1.0

SCHEMAS = {
    "quote_bulk_order": {"dish": str, "plates": int},
    "supplier_status": {"item": str},
    "check_kitchen": {"branch": str, "date": str},
    "get_delivery_slot": {"area": str, "date": str},
}


def quote_bulk_order(dish, plates):
    return {"dish": dish, "plates": plates, "price": plates * 280}


def supplier_status(item):
    time.sleep(2)
    return {"item": item, "available": True}


def check_kitchen(branch, date):
    time.sleep(0.3)
    return {"branch": branch, "free_plates": 400}


def get_delivery_slot(area, date):
    time.sleep(0.3)
    return {"area": area, "slot": "12:30 PM"}


TOOLS = {f.__name__: f for f in (quote_bulk_order, supplier_status, check_kitchen, get_delivery_slot)}
workers = ThreadPoolExecutor(max_workers=4)


def validate(name, args):
    schema = SCHEMAS.get(name)
    if schema is None:
        return f"unknown tool {name}"
    missing = [key for key in schema if key not in args]
    if missing:
        return "missing " + " and ".join(missing)
    wrong = [f"{key} should be {kind.__name__}" for key, kind in schema.items() if type(args[key]) is not kind]
    return " and ".join(wrong) or None


def run_step(step_id, name, args):
    start = time.perf_counter()
    record = {"id": step_id, "tool": name}
    problem = validate(name, args)
    if problem:
        record.update(status="invalid", output=problem)
    else:
        future = workers.submit(TOOLS[name], **args)
        try:
            record.update(status="ok", output=future.result(timeout=TIMEOUT_SECONDS))
        except StepTimeout:
            record.update(status="timeout", output=f"no reply within {TIMEOUT_SECONDS} s")
        except Exception as error:
            record.update(status="error", output=f"{type(error).__name__}: {error}")
    record["seconds"] = round(time.perf_counter() - start, 1)
    return record


def run_together(calls):
    start = time.perf_counter()
    with ThreadPoolExecutor() as group:
        records = list(group.map(lambda call: run_step(*call), calls))
    return records, round(time.perf_counter() - start, 1)


def show(record):
    print(f"  {record['id']}  {record['tool']:18} {record['status']:8} {record['seconds']:>4} s  {record['output']}")


if __name__ == "__main__":
    print("Steps one at a time:")
    show(run_step("s1", "quote_bulk_order", {"dish": "Hyderabadi dum biryani", "plates": "fifty"}))
    show(run_step("s2", "quote_bulk_order", {"dish": "Hyderabadi dum biryani", "plates": 50}))
    show(run_step("s3", "supplier_status", {"item": "basmati rice"}))

    print()
    print("Two independent steps together:")
    records, total = run_together([
        ("s4", "check_kitchen", {"branch": "Gachibowli", "date": "2026-11-14"}),
        ("s5", "get_delivery_slot", {"area": "HITEC City", "date": "2026-11-14"}),
    ])
    for record in records:
        show(record)
    print(f"  Together they took {total} s instead of {sum(r['seconds'] for r in records)} s")
    workers.shutdown(wait=False)
```

### 5.2 What You Will See

Save the file as `biryani_steps.py` and run `python biryani_steps.py`.

```text
Steps one at a time:
  s1  quote_bulk_order   invalid   0.0 s  plates should be int
  s2  quote_bulk_order   ok        0.0 s  {'dish': 'Hyderabadi dum biryani', 'plates': 50, 'price': 14000}
  s3  supplier_status    timeout   1.0 s  no reply within 1.0 s

Two independent steps together:
  s4  check_kitchen      ok        0.3 s  {'branch': 'Gachibowli', 'free_plates': 400}
  s5  get_delivery_slot  ok        0.3 s  {'area': 'HITEC City', 'slot': '12:30 PM'}
  Together they took 0.3 s instead of 0.6 s
```

### 5.3 How the Code Works

1. **SCHEMAS.** Lists the arguments each tool needs and their types.
2. **validate.** Returns a plain message for an unknown tool or a missing argument or a wrong type. It compares the exact type with `type(value) is not kind` because `isinstance(True, int)` is True in Python and would let a boolean slip through as a number of plates.
3. **run_step.** Validates and then runs the tool in a worker thread and waits at most one second. It always returns a record. Note that the timeout only stops the waiting. Python cannot kill a running thread so the slow supplier call carries on in the background until it finishes. For real network tools also set the timeout on the HTTP client itself so the call really ends.
4. **run_together.** Runs several steps at the same time and reports the total time.
5. **show.** Prints each record as one line so the step log is easy to read.

### 5.4 Try These Changes Yourself

1. Raise the timeout to 3 seconds and see the supplier step finish as ok.
2. Call `check_kitchen` without a date and read the validation message.
3. Make `get_delivery_slot` raise an error and see the error status in the record.

---

## 6. Common Mistakes

Step bugs often look like model bugs. Good records show the real cause.

### 6.1 Mistakes Teams Make

- Passing model arguments straight into tools without checking them.
- Calling outside APIs with no timeout.
- Running independent calls one after another and making users wait.
- Running dependent calls at the same time so one reads data that is not ready.
- Recording only failed steps so normal behaviour cannot be compared.

> **Golden Rule**
> 
> Record every step including the ones that worked. You need the normal timings to notice when something becomes slow.

---

## 7. Interview Questions

Step execution questions test practical engineering more than model knowledge.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an execution step? | The smallest unit of work the runtime runs and records such as one model call or one tool call. |
| Why validate tool arguments? | Models sometimes send wrong types or miss fields and a clear message lets them fix it. |
| Why does every tool call need a timeout? | So one slow outside system cannot freeze the whole agent. |
| When can two tool calls run together? | When neither needs the result of the other. |
| What goes in a step record? | An ID and the tool and the status and the output and the time taken. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A step is one model call or one tool call.
- Validate arguments before running a tool.
- Run every tool with a timeout.
- Turn every error into a status and a short message.
- Run independent steps at the same time.
- Write a record for every step.

### 8.2 What Comes Next

Some steps return far more data than the model can read. In the next lesson **Handling Intermediate Results** you will learn to keep big results useful without flooding the context.

