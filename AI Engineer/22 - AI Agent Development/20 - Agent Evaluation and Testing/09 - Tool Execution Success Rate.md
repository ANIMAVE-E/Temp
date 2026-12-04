# Tool Execution Success Rate

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-execution-success-rate

Choosing the right tool is only half the job. The call must also work. Tools time out and servers break and the agent sometimes sends the wrong fields. Some failures are silent. A tool can answer with an ok status and an empty result. **Tool execution success rate** is the share of tool calls that really did their intended job. Every call is logged. Success is judged by checking the result and not just the status code. Failures are sorted by kind because each kind has a different owner. Rates are counted with and without retries so flaky tools show up even when retries hide them from users.

![Log every tool call. Look inside the result and never trust the status alone. Group failures by kind. Count first try and after retry. Send each kind to its owner](../images/aad-tool-execution-success-rate/overview.png)

*A call only counts when the result is real.*

This lesson covers how to judge a tool call and how to sort failures. It also covers what retries hide. A Python example then studies two hundred tool calls from a truck permit agent.

---

## 1. Understanding Tool Execution

These words describe measuring whether tool calls work.

- **Tool execution success rate:** The share of tool calls that produced a valid result.
- **Silent failure:** A call that reports ok but returns nothing useful.
- **Retryable error:** A failure such as a timeout that may pass when tried again.
- **Bad arguments:** A failure caused by the agent sending wrong or missing fields.
- **First try rate:** The share of calls that worked without any retry.
- **p95 latency:** The time within which 95 percent of calls finished.

> 💡 **Think of It Like This**
> 
> Think of a transport office in Rangpo that gets entry permits for trucks going into Sikkim. A clerk fills each form and hands it to the counter. The counter stamps it received.
> 
> The office head does not count stamped forms as done. She counts permits that came back with a number. When a form fails she notes why. Wrong details are the clerk's fault and a slow counter is not.
> 
> **A permit with a number is a real result. A stamp with no permit is a silent failure. Noting why each one failed is sorting failures by kind.**

---

## 2. A Real Story: The Empty Permit

Rangpo is the border town where the main highway enters Sikkim from Bengal. Trucks carrying goods into the state stop at its check post.

### 2.1 The Setup

A transport company in Rangpo used an agent to arrange entry permits and GST checks and driver SMS for its trucks. Owner Suresh Agarwal wanted trucks to roll straight through the check post. Developer Tenzing Bhutia counted a tool call as failed only when it raised an error.

### 2.2 What Went Wrong

The dashboard showed the permit tool working three times out of four. Drivers kept reaching the check post without a valid permit. The permit server often replied with an ok status and an empty permit number. The agent took that as success and told the driver to go.

Trucks waited for hours at Rangpo while permits were redone by hand. Perishable loads were lost on a few trips.

![The tool returned an ok status with no permit number. It was counted as success. Trucks reached the check post without permits. The result was hours of waiting at Rangpo](../images/aad-tool-execution-success-rate/empty-permit.png)

*Status ok is not the same as a real result.*

### 2.3 Measuring Real Success

Tenzing changed what counted as a working call.

> 💡 **Step by Step**
> 
> - Every tool call was logged with its status and result and time.
> - A permit call counted only if it returned a permit number.
> - Failures were sorted into bad arguments and timeouts and server errors and empty results.
> - Rates were counted with and without retries.
> - Bad argument failures went to the agent team and server failures to the permit provider.
> - Empty results triggered a retry and then a handoff to staff.

---

## 3. Kinds of Tool Failure

Each kind of failure needs a different response.

![A failed call may have bad arguments which means fixing the agent. It may time out and need a retry. A server error needs a retry and an alert. An empty result must be treated as a failure](../images/aad-tool-execution-success-rate/kinds.png)

*Sort first and then fix.*

| Kind | Owner | Response |
|---|---|---|
| Bad arguments | Agent team | Return the error to the model and fix the prompt or the schema |
| Timeout | Tool provider | Retry with a wait |
| Server error | Tool provider | Retry and alert |
| Empty result | Both | Treat as failure and check |
| Auth error | Ops team | Renew keys and alert |

> **Golden Rule**
> 
> Judge success by checking the result and not the status code. An ok status with an empty result is a failure that users will feel.

---

## 4. What Retries Hide

Retries help users but can hide a weak tool from the team.

- **First try rate:** Shows how healthy the tool really is.
- **After retry rate:** Shows what users actually receive in the end.
- **Gap between them:** A big gap means slow and costly retries.
- **Never repeat bad arguments unchanged:** The same wrong call fails the same way. Send the error back to the model so it can correct the fields and try once more.
- **Latency:** Timeouts add seconds that users feel even when a retry works.
- **Retry only safe calls:** A timeout does not prove the call did nothing. Retrying a call that sends an SMS or files a permit can do the job twice unless the tool accepts an idempotency key that lets the server ignore a repeat.
- **Wait between tries:** Wait a little longer before each retry and add a small random delay so many trips do not hit a struggling server at the same moment.

---

## 5. Watching Over Time

Tool health changes when providers or prompts change.

- **Per tool rates:** One weak tool can hide in a combined number.
- **Alerts on drops:** A sudden fall points to a provider problem.
- **Watch bad arguments after prompt changes:** They show the agent got worse.
- **Track p95 latency:** Slow calls often come before failed ones.

---

## 6. Catching Bad Arguments Early

Bad arguments are the one failure kind the agent team fully owns. The cheapest fix is to check the arguments in your own code before the request ever leaves for the permit server. A Pydantic model describes the fields once. The same model can produce the JSON schema you pass to the model as the tool's parameters through `model_json_schema()`. Many providers also offer a strict mode that makes the model follow that schema closely. A local check is still worth keeping because a value can fit the schema and still be wrong.

```python
from datetime import date

from pydantic import BaseModel, Field, ValidationError


class PermitRequest(BaseModel):
    vehicle_number: str = Field(pattern=r"^[A-Z]{2}\d{2}[A-Z]{1,2}\d{4}$")
    gstin: str = Field(min_length=15, max_length=15)
    entry_date: date


def check_args(raw):
    try:
        return "ok", PermitRequest.model_validate(raw)
    except ValidationError as e:
        problems = [f"{err['loc'][0]}: {err['msg']}" for err in e.errors()]
        return "bad_args", problems


good = {"vehicle_number": "WB74AB1234", "gstin": "11AAACR5055K1Z5", "entry_date": "2026-12-02"}
bad = {"vehicle_number": "wb 74 ab 1234", "gstin": "11AAACR5055K", "entry_date": "2 December"}

for raw in (good, bad):
    status, detail = check_args(raw)
    print(status)
    if status == "bad_args":
        for line in detail:
            print("  " + line)
```

```text
ok
bad_args
  vehicle_number: String should match pattern '^[A-Z]{2}\d{2}[A-Z]{1,2}\d{4}$'
  gstin: String should have at least 15 characters
  entry_date: Input should be a valid date or datetime, invalid character in year
```

The bad call is now stopped in a few microseconds instead of costing a round trip and a failed permit. Log it as `bad_args` so it counts in the failure table. Then send the list of problems back to the model as the tool result. A clear message such as *gstin: String should have at least 15 characters* lets the model fix its own call on the next step. Count how often that second attempt works because it tells you whether the tool schema and descriptions are clear enough.

---

## 7. Measure Tool Execution in Python

This example simulates sixty truck trips. Each trip calls three tools with retries up to three times when a call is slow or the server breaks. Each tool has its own chance of each failure. The permit tool sometimes returns an ok status with an empty result. The code compares the reported rate with the true rate. It shows rates with and without retries and p95 latency and sorts permit failures by kind.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed so the output stays the same.

```python
import random
from collections import Counter, defaultdict

PROFILE = {
    "entry_permit": {"timeout": 0.10, "server_error": 0.05, "bad_args": 0.08, "empty": 0.12},
    "gst_check": {"timeout": 0.04, "server_error": 0.02, "bad_args": 0.02, "empty": 0.0},
    "send_sms": {"timeout": 0.02, "server_error": 0.06, "bad_args": 0.0, "empty": 0.0},
}
RETRYABLE = {"timeout", "server_error"}
MAX_TRIES = 3


def call_tool(tool, rng):
    roll = rng.random()
    edge = 0.0
    for outcome, chance in PROFILE[tool].items():
        edge += chance
        if roll < edge:
            ms = 8000 if outcome == "timeout" else rng.randint(200, 900)
            return {"status": outcome, "ms": ms, "result": {} if outcome == "empty" else None}
    return {"status": "ok", "ms": rng.randint(150, 700), "result": {"id": rng.randint(10000, 99999)}}


def run_calls(n_tasks, seed=5):
    rng = random.Random(seed)
    log = []
    for task in range(n_tasks):
        for tool in PROFILE:
            for attempt in range(1, MAX_TRIES + 1):
                rec = call_tool(tool, rng)
                rec.update(task=task, tool=tool, attempt=attempt)
                if rec["status"] == "empty":
                    rec["reported"] = "ok"
                else:
                    rec["reported"] = rec["status"]
                log.append(rec)
                if rec["status"] not in RETRYABLE:
                    break
    return log


def p95(values):
    values = sorted(values)
    return values[int(0.95 * (len(values) - 1))]


def main():
    log = run_calls(60)
    print(f"Tool calls logged {len(log)}")
    print()
    print(f"{'tool':<14}{'reported':>9}{'true':>6}{'first try':>11}{'after retry':>13}{'p95 ms':>8}")
    for tool in PROFILE:
        calls = [r for r in log if r["tool"] == tool]
        naive = sum(r["reported"] == "ok" for r in calls) / len(calls)
        true = sum(r["status"] == "ok" for r in calls) / len(calls)
        firsts = [r for r in calls if r["attempt"] == 1]
        first_ok = sum(r["status"] == "ok" for r in firsts) / len(firsts)
        final = {}
        for r in calls:
            final[r["task"]] = r["status"]
        final_ok = sum(s == "ok" for s in final.values()) / len(final)
        print(f"{tool:<14}{100 * naive:>8.0f}%{100 * true:>5.0f}%{100 * first_ok:>10.0f}%{100 * final_ok:>12.0f}%{p95([r['ms'] for r in calls]):>8}")
    print()
    print("Failures of entry_permit by kind")
    kinds = Counter(r["status"] for r in log if r["tool"] == "entry_permit" and r["status"] != "ok")
    owner = {"timeout": "permit server slow", "server_error": "permit server broken",
             "bad_args": "agent sent wrong fields", "empty": "ok status but no permit number"}
    for kind, n in kinds.most_common():
        print(f"  {kind:<14}{n:>3}  {owner[kind]}")


if __name__ == "__main__":
    main()
```

### 7.2 What You Will See

Save the file as tool_execution.py and run `python tool_execution.py`.

```text
Tool calls logged 200

tool           reported  true  first try  after retry  p95 ms
entry_permit        75%   59%        60%          68%    8000
gst_check           95%   95%        95%         100%     687
send_sms            88%   88%        87%         100%     694

Failures of entry_permit by kind
  empty          11  ok status but no permit number
  bad_args        8  agent sent wrong fields
  timeout         5  permit server slow
  server_error    4  permit server broken
```

### 7.3 How the Code Works

1. **PROFILE.** The chance of each failure kind for each tool.
2. **call_tool.** Returns one call result with status and time and result.
3. **run_calls.** Runs every tool per trip and retries only retryable errors.
4. **reported.** What the old code saw where an empty result looked like ok.
5. **main.** Prints rates per tool and the permit failures by kind with their owner.

Look at entry_permit. The reported rate was 75 percent but only 59 percent of calls truly worked. Even after retries only 68 percent of trips got a permit. Empty results were the largest failure kind followed by bad arguments from the agent. The other tools reached 100 percent after retries.

### 7.4 Try These Changes Yourself

1. Set the empty chance to zero and compare the reported and true rates.
2. Allow retries on empty results and see the after retry rate.
3. Halve the bad_args chance and think about which team that helps.

---

## 8. Common Mistakes

These mistakes make tools look healthier than they are.

### 8.1 Mistakes Teams Make

- Counting only raised errors as failures.
- Trusting the status code over the result.
- Reporting only the after retry rate.
- Retrying bad arguments.
- Mixing all tools into one number.
- Sending every failure to the same team.

> **Golden Rule**
> 
> Sort failures by kind before fixing anything. Bad arguments belong to the agent team while timeouts belong to the tool provider.

---

## 9. Interview Questions

These questions check whether you can measure tool execution.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does this success rate measure? | How many tool calls gave a valid result. |
| What is a silent failure? | An ok status with no useful result. |
| Which errors should be retried? | Timeouts and server errors but not bad arguments. |
| Why track the first try rate? | Retries can hide a weak tool. |
| Who owns bad argument failures? | The agent team. |
| Why track p95 latency? | Slow calls hurt users and often come before failures. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Log every tool call.
- Read the result before calling it a success.
- Group failures by kind and owner.
- Track first try and after retry rates.
- Watch latency per tool.

### 10.2 What Comes Next

Many agents depend on finding the right documents. The next lesson **Retrieval Quality** covers measuring how well that search works.

