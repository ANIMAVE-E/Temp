# Parallel Workflow Pattern

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-parallel-workflow-pattern

Some steps in a workflow do not need each other's results. A GST check and a bank statement summary can start at the same moment. Running them one after another wastes time for no reason. The **parallel workflow pattern** starts such steps together and waits for them in a join step. The total time becomes the time of the slowest step instead of the sum of all of them.

![Parallel workflow. Each new buyer application fans out to four checks that run at the same time. These are a GST check tool and a dues lookup tool and a bank summary using the LLM and a court search using the LLM and the web. All four feed a join step that waits with a timeout and then writes a one page credit note](../images/aad-parallel-workflow-pattern/overview.png)

*Four checks start together. The join step waits for them with a timeout and builds one note.*

This lesson covers the two kinds of parallel work. You will see how the join step decides what to wait for and how to stay within rate limits. A Python example at the end runs the same checks both ways and times them.

---

## 1. Understanding the Parallel Pattern

These words describe the parts of a parallel workflow.

- **Fan out:** Starting several steps at the same moment from one input.
- **Fan in:** Bringing the results of those steps back together.
- **Join step:** The step that waits for the branches and merges their results.
- **Sectioning:** Splitting a job into different independent parts that run together.
- **Voting:** Asking for one answer more than once and combining what comes back.
- **Branch timeout:** The longest time the join step waits for one branch.
- **Partial result:** A joined result where some branches are marked as pending or failed.

> 💡 **Think of It Like This**
> 
> Think of a wedding in Shivamogga. The cooks and the decorators and the photographer all start work on the morning of the wedding. Nobody waits for the cooks to finish before the stage is decorated.
> 
> The ceremony starts when the main parts are ready. If the band is stuck on the road from Sagar the wedding does not wait all day. It goes ahead and the band joins later.
> 
> **Each team is a branch. The start of the ceremony is the join step. Going ahead without the late band is a timeout with a partial result.**

---

## 2. A Real Story: Forty Seconds a Buyer

Shivamogga sits at the heart of Karnataka's areca nut belt. During the harvest months traders buy large lots on credit and new buyers sign up every day.

### 2.1 The Setup

An areca trading firm in Shivamogga gave credit to new buyers only after four checks. The first two were a GST registration check and a lookup of old dues. The other two were an LLM summary of six months of bank statements and an LLM search of court records. Credit officer Shreya Bhat had a workflow built that ran these checks and produced a one page note.

### 2.2 What Went Wrong

The first version ran the four checks one after another. Each buyer took about 40 seconds and the harvest season brought 300 files a day. Clerks sat waiting at their screens. A second version started all four checks together but waited for every one of them with no limit. One morning the court records site slowed down and every file waited for minutes.

A third problem came from the risk label. The model read a file and wrote low or medium or high. Shreya ran one file twice by mistake and got low the first time and medium the second. Two buyers with the same kind of file got different credit limits.

![Comparison of two builds. One after another took about 40 seconds per buyer and clerks waited and one slow court site held every file and the same file got different risk labels. Side by side with limits finished the same checks in about 10 seconds and marked a slow court site pending after a timeout and used the majority of three risk votes with split votes sent to the credit officer](../images/aad-parallel-workflow-pattern/line-vs-side.png)

*The checks stayed the same. A timeout and a vote made the process faster and steadier.*

### 2.3 Fixing All Three

The team kept every check and changed only how they ran.

> 💡 **Step by Step**
> 
> - All four checks start together. The total time is now the slowest check instead of the sum.
> - Each check gets a 10 second timeout. A check that runs past it is marked pending in the note.
> - A file with a pending check still reaches Shreya with the gap clearly shown.
> - The risk label is asked for three times in parallel. Two matching votes decide the label.
> - When all three votes differ the file goes to Shreya with the three votes shown.

---

## 3. Two Kinds of Parallel Work

Parallel steps come in two forms. They solve different problems.

| Kind | What Runs Together | What It Gives You | Example From the Story |
|---|---|---|---|
| Sectioning | Different parts of one job | Speed because the parts overlap | GST and dues and bank and court checks |
| Voting | One task repeated a few times | Steadier answers and a sign of doubt | Three risk labels for one file |

Voting needs a rule for combining answers. A majority works for labels. For numbers you can take the middle value. When the votes disagree that disagreement is useful in itself. It tells you the model is unsure and a person should look.

![Voting on a label. The same buyer file goes to three LLM votes. When two or more agree the majority label is used. When none agree the credit officer decides](../images/aad-parallel-workflow-pattern/voting.png)

*Three votes on one file. Agreement is used and disagreement goes to a person.*

Voting costs more because every vote is a model call. Use it where a wrong answer is costly and the task has a short answer that can be compared.

---

## 4. Designing the Join Step

The join step decides how long to wait and what to do with what came back. This choice matters more than the branches themselves.

| Join Policy | How It Works | Good For |
|---|---|---|
| Wait for all | Waits until every branch returns | Small jobs where every part is required |
| Wait with timeout | Waits up to a limit and marks late branches pending | Reports that are useful even with a gap |
| First good answer | Uses the first branch that returns a valid result | Asking two providers and keeping the faster one |
| Enough answers | Stops once a set number of branches agree | Voting where two of three is enough |

Whatever the policy the join step should also check that branches did not clash. Two branches should never write the same field in the shared state. Give each branch its own key and let only the join step combine them.

> **Golden Rule**
> 
> Give every branch its own timeout and its own place to write. The join step alone decides how the results come together.

---

## 5. Limits on Parallel Work

Starting everything at once has costs that a sequential workflow never faces.

- **Rate limits:** Ten files with four branches each means forty calls at the same moment. Model providers cap both requests per minute and tokens per minute for each account.
- **Concurrency caps:** A semaphore or a worker pool keeps the number of calls in flight below the limit.
- **Cost spikes:** Voting multiplies the model bill by the number of votes.
- **Wasted work:** When one branch fails early the others may keep running. Cancel them when the result is no longer useful.
- **Harder debugging:** Log lines from branches mix together. Tag every line with the branch name and the run ID.

---

## 6. Run the Checks Both Ways in Python

This example runs the four buyer checks one after another and then side by side. Time is scaled down so the program finishes quickly. The printed seconds are the scaled back values. The risk vote runs three calls in parallel.

### 6.1 The Full Code

The code uses only the standard library and needs Python 3.9 or newer.

```python
import asyncio
import time
from collections import Counter

SCALE = 0.05
TIMEOUT = 10

APPLICANTS = {
    "Sri Ganesh Traders": {"court_seconds": 8, "votes": ["low", "low", "low"]},
    "Malnad Agro Exports": {"court_seconds": 30, "votes": ["low", "medium", "high"]},
}


def checks(name):
    return {
        "gst_check": (3, "GST active since 2019"),
        "dues_lookup": (2, "no overdue amount"),
        "bank_summary": (6, "steady deposits of Rs 4 to 6 lakh a month"),
        "court_search": (APPLICANTS[name]["court_seconds"], "no cases found"),
    }


def seconds_since(start):
    return round((time.perf_counter() - start) / SCALE)


async def branch(seconds, result):
    await asyncio.sleep(seconds * SCALE)
    return result


async def run_sequential(name):
    start = time.perf_counter()
    for seconds, result in checks(name).values():
        await branch(seconds, result)
    return seconds_since(start)


async def run_parallel(name):
    start = time.perf_counter()
    jobs = {c: asyncio.wait_for(branch(s, r), TIMEOUT * SCALE) for c, (s, r) in checks(name).items()}
    results = await asyncio.gather(*jobs.values(), return_exceptions=True)
    out = {}
    for check, r in zip(jobs, results):
        out[check] = f"PENDING after the {TIMEOUT} s timeout" if isinstance(r, asyncio.TimeoutError) else r
    return out, seconds_since(start)


async def vote(name, i):
    await asyncio.sleep(4 * SCALE)
    return APPLICANTS[name]["votes"][i]


async def risk_label(name):
    votes = await asyncio.gather(*(vote(name, i) for i in range(3)))
    label, count = Counter(votes).most_common(1)[0]
    return votes, label if count >= 2 else "no majority so the credit officer decides"


async def main():
    for name in APPLICANTS:
        print(f"== {name}")
        seq = await run_sequential(name)
        results, par = await run_parallel(name)
        votes, label = await risk_label(name)
        for check, text in results.items():
            print(f"  {check:<13} {text}")
        print(f"  risk votes    {' '.join(votes)}  ->  {label}")
        print(f"  time  one after another {seq} s   side by side {par} s")
        pending = [c for c, t in results.items() if t.startswith("PENDING")]
        print(f"  note  {'ready' if not pending else 'sent with ' + pending[0] + ' marked pending'}")
        print()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as `parallel_checks.py` and run `python parallel_checks.py`.

```text
== Sri Ganesh Traders
  gst_check     GST active since 2019
  dues_lookup   no overdue amount
  bank_summary  steady deposits of Rs 4 to 6 lakh a month
  court_search  no cases found
  risk votes    low low low  ->  low
  time  one after another 19 s   side by side 8 s
  note  ready

== Malnad Agro Exports
  gst_check     GST active since 2019
  dues_lookup   no overdue amount
  bank_summary  steady deposits of Rs 4 to 6 lakh a month
  court_search  PENDING after the 10 s timeout
  risk votes    low medium high  ->  no majority so the credit officer decides
  time  one after another 41 s   side by side 10 s
  note  sent with court_search marked pending
```

### 6.3 How the Code Works

1. **branch.** Stands in for a tool or model call. It sleeps for the scaled time and returns its result.
2. **run_sequential.** Awaits each check in turn. Its time is the sum of all four.
3. **run_parallel.** Wraps each check in `asyncio.wait_for` with the timeout and starts them together with `asyncio.gather`.
4. **return_exceptions.** Makes a timed out branch come back as an error object. The join step turns it into a pending mark.
5. **risk_label.** Runs three votes at once and keeps the label with two or more votes.

Look at the second buyer. The court search would have taken 30 seconds. Side by side the file was ready in 10 seconds with that check marked pending. The split vote went to the officer.

### 6.4 Try These Changes Yourself

1. Set `TIMEOUT` to 40 and see the second buyer wait for the full court search.
2. Add an `asyncio.Semaphore(2)` around `branch` and watch the side by side time grow.
3. Change the second buyer's votes so two of them say medium and check the label.

---

## 7. Common Mistakes

Parallel workflows fail in ways that are easy to miss in testing.

### 7.1 Mistakes Teams Make

- Running steps in parallel that secretly need each other's output.
- Waiting for every branch with no timeout so one slow service blocks everything.
- Letting two branches write the same field and losing one result.
- Starting hundreds of calls at once and hitting the provider's rate limit.
- Using voting on long free text where answers cannot be compared.
- Hiding pending branches so the reader thinks the report is complete.

> **Golden Rule**
> 
> Show every gap in the joined result. A report that hides a timed out check is more dangerous than a slow report.

---

## 8. Interview Questions

These questions check whether you can design parallel steps that hold up under load.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When can steps run in parallel? | When none of them needs the output of another. |
| What is the total time of a parallel run? | About the time of the slowest branch plus the join. |
| What is the difference between sectioning and voting? | Sectioning runs different parts together. Voting runs the same task several times. |
| Why add a timeout per branch? | So one slow service cannot hold up the whole workflow. |
| What does disagreement in votes tell you? | The model is unsure and a person should check. |
| How do you stay under rate limits? | Cap the calls in flight with a semaphore or worker pool. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Independent steps can start together and meet in a join step.
- Sectioning splits a job. Voting repeats a task for steadier answers.
- Every branch needs its own timeout and its own place to write.
- Pending branches must be shown clearly in the joined result.
- Cap the calls in flight to stay under rate limits and budgets.

### 9.2 What Comes Next

Some workflows need to take a different branch based on a value. The next lesson **Conditional Workflow Pattern** shows how to add branches without losing control.

