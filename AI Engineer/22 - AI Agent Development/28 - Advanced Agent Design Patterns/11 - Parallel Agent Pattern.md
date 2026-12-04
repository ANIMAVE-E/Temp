# Parallel Agent Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-parallel-agent-pattern

When subtasks do not depend on each other agents can work on them at the same time. Four agents can check four markets at once instead of one after another. Total time drops to about the time of the slowest one. Parallel agents bring their own problems though. Outside services often limit how many calls they accept at once. Agents writing to the same place can overwrite each other. Waiting for every agent means one slow agent holds back the rest. **The parallel agent pattern** handles this with a cap on how many agents call a service together. Each agent writes its own result and a join step combines them. The join rule decides whether to wait for all or the first or a quorum.

![From the start four agents for Faridkot and Kotkapura and Jaitu and Bathinda run together. Results join when 3 of 4 answer](../images/aad-parallel-agent-pattern/overview.png)

*Side by side work with a clear join.*

This lesson covers when agents can run in parallel and how to cap them. It also covers join rules and shared state. A Python example then gathers cotton prices from four mandis one by one and all at once and with a cap and quorum.

---

## 1. Understanding Parallel Agents

These words describe agents working at the same time.

- **Parallel agents:** Agents that run at the same time on separate subtasks.
- **Concurrency cap:** The most agents allowed to use one service at the same moment.
- **Rate limit:** A service rule on how many calls it accepts.
- **Join:** The step that waits for results and combines them.
- **Quorum:** Enough answers to decide such as 3 of 4.
- **Straggler:** An agent much slower than the rest.

> 💡 **Think of It Like This**
> 
> Think of a cotton trader in Faridkot who sends four boys on bikes to four mandis to ask the day's rate. The market office lets only two people at the window at a time. So the trader tells them to go two at a time.
> 
> He does not wait for the boy who went to far Bathinda. Once three rates are in he picks the best and starts loading.
> 
> **The boys are parallel agents. Two at the window is the concurrency cap. Deciding with three rates is the quorum.**

---

## 2. A Real Story: Half the Prices

Faridkot is a district in south west Punjab. Cotton and wheat from its fields are sold in mandis across the Malwa region.

### 2.1 The Setup

A cotton growers group in Faridkot used agents to find the best mandi rate each morning. One agent per mandi called a price service. Group head Baljit Brar wanted the answer before trucks left at seven. Developer Manpreet Sandhu first ran the agents one after another and it took close to a minute.

### 2.2 What Went Wrong

To speed it up Manpreet started all four agents at once. The price service allowed only two calls at a time and rejected the other two. Some mornings the best mandi was among the rejected ones and trucks went to a lower rate.

On other days the Bathinda call was slow and everyone waited for it even when three rates were already in.

![Four agents started together. The price service allowed two. Two calls were rejected. Half the prices were missing](../images/aad-parallel-agent-pattern/burst.png)

*Running all at once broke the service limit.*

### 2.3 Capped and Joined

Manpreet changed how the agents ran together.

> 💡 **Step by Step**
> 
> - A semaphore let only two agents call the service at a time.
> - Each agent returned its own result and wrote nothing shared.
> - The join collected results as they came in.
> - Once three rates arrived the best one was chosen.
> - The slow agent was cancelled.
> - Rejected calls were counted in the logs.

---

## 3. Join Rules

How you join decides speed and quality.

![Join rules include wait for all and first answer and quorum of 3 of 4 and majority vote. Pick by the task](../images/aad-parallel-agent-pattern/joins.png)

*Choose the join before you fan out.*

| Join Rule | Good For | Risk |
|---|---|---|
| Wait for all | Every part is needed | Slowest agent sets the time |
| First answer | Any answer is good enough | May miss a better one |
| Quorum | Enough answers to decide well | Ignores late good answers |
| Majority vote | Same task run several times | Costs several runs |

> **Golden Rule**
> 
> Decide the join rule before starting agents in parallel. Waiting for all by habit lets one slow agent hold back every answer.

---

## 4. When Agents Can Run Together

Not every set of tasks can be run side by side.

- **Independent:** No agent needs another agent's output.
- **No shared writes:** Each writes its own result or uses safe updates.
- **Within limits:** Services and budgets allow the extra calls.
- **Worth it:** The time saved matters to the user.

---

## 5. Shared State

Parallel writes cause quiet damage.

| Problem | Fix |
|---|---|
| Two agents update one sheet row | Each returns a result and the join writes once |
| Counters lose updates | Use atomic increments or a lock |
| Order of results changes | Sort in the join |
| Cancelled agents leave partial writes | Write only on success |

---

## 6. Parallel Agents in Python

This example gets cotton rates from four mandis. Bathinda takes thirty seconds and the others four to six. The price service allows only two calls at a time and rejects more. The code first runs them in turn and then all at once with no cap. Last it uses a semaphore of two and stops at three answers.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is scaled down so the whole run takes about three seconds. The times are shown in story seconds.

```python
import asyncio

SCALE = 0.05
MANDIS = {"Faridkot": (5, 7120), "Kotkapura": (6, 7085), "Jaitu": (4, 7150), "Bathinda": (30, 7060)}
API_LIMIT = 2


class PriceApi:
    def __init__(self):
        self.active = 0
        self.rejected = 0

    async def price(self, mandi):
        self.active += 1
        try:
            if self.active > API_LIMIT:
                self.rejected += 1
                raise RuntimeError("429 too many requests")
            seconds, rate = MANDIS[mandi]
            await asyncio.sleep(seconds * SCALE)
            return rate
        finally:
            self.active -= 1


async def agent(api, mandi, sem=None):
    if sem is None:
        return mandi, await api.price(mandi)
    async with sem:
        return mandi, await api.price(mandi)


def elapsed(start, loop):
    return round((loop.time() - start) / SCALE)


async def sequential():
    api, loop = PriceApi(), asyncio.get_running_loop()
    start = loop.time()
    out = [await agent(api, m) for m in MANDIS]
    return out, elapsed(start, loop), api.rejected


async def parallel_uncapped():
    api, loop = PriceApi(), asyncio.get_running_loop()
    start = loop.time()
    res = await asyncio.gather(*(agent(api, m) for m in MANDIS), return_exceptions=True)
    out = [r for r in res if not isinstance(r, Exception)]
    return out, elapsed(start, loop), api.rejected


async def parallel_capped_quorum(need=3):
    api, loop = PriceApi(), asyncio.get_running_loop()
    sem = asyncio.Semaphore(API_LIMIT)
    start = loop.time()
    tasks = [asyncio.create_task(agent(api, m, sem)) for m in MANDIS]
    out = []
    for fut in asyncio.as_completed(tasks):
        out.append(await fut)
        if len(out) >= need:
            break
    took = elapsed(start, loop)
    for t in tasks:
        t.cancel()
    await asyncio.gather(*tasks, return_exceptions=True)
    return out, took, api.rejected


def show(name, result):
    out, secs, rejected = result
    best = max(out, key=lambda x: x[1]) if out else None
    print(f"{name:<26} {secs:>3} s  answers {len(out)}  rejected {rejected}  best {best}")


def main():
    show("one after another", asyncio.run(sequential()))
    show("all at once no cap", asyncio.run(parallel_uncapped()))
    show("cap 2 and stop at 3 of 4", asyncio.run(parallel_capped_quorum()))


main()
```

### 6.2 What You Will See

Save the file as parallel_agents.py and run `python parallel_agents.py`.

```text
one after another           45 s  answers 4  rejected 0  best ('Jaitu', 7150)
all at once no cap           6 s  answers 2  rejected 2  best ('Faridkot', 7120)
cap 2 and stop at 3 of 4     9 s  answers 3  rejected 0  best ('Jaitu', 7150)
```

### 6.3 How the Code Works

1. **PriceApi.** Counts active calls and rejects any beyond two.
2. **agent.** Gets one mandi rate and waits on the semaphore when given one.
3. **sequential.** Runs each agent only after the previous one finishes.
4. **parallel_uncapped.** Starts all four and keeps only successes.
5. **parallel_capped_quorum.** Caps at two and stops after three answers.

Look at the three rows. One after another took 45 seconds which is the sum of all four calls. All at once took 6 seconds but two calls were rejected so the best rate from Jaitu was lost. The capped run took 9 seconds with no rejections. It found the Jaitu rate of 7150 without waiting for slow Bathinda.

### 6.4 Try These Changes Yourself

1. Raise API_LIMIT to 4 and see the capped time.
2. Change the quorum to 4 and see the wait for Bathinda.
3. Make Faridkot fail and keep the quorum at 3.

---

## 7. Common Mistakes

These mistakes turn parallel speed into new failures.

### 7.1 Mistakes Teams Make

- Starting every agent with no cap.
- Waiting for all when a quorum is enough.
- Agents writing to the same record.
- Not cancelling agents after the join decides.
- Running dependent tasks in parallel.
- Ignoring rejected calls in the results.

> **Golden Rule**
> 
> Cap how many agents call a service together. Uncapped bursts hit rate limits and lose exactly the answers you wanted faster.

---

## 8. Interview Questions

These questions check whether you understand parallel agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When can agents run in parallel? | When their tasks do not depend on each other. |
| What does a concurrency cap prevent? | Breaking rate limits with bursts of calls. |
| What is a quorum join? | Deciding once enough answers have arrived. |
| What is a straggler? | An agent much slower than the others. |
| How do you avoid write conflicts? | Each agent returns a result and the join writes once. |
| What sets the time when waiting for all? | The slowest agent. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run independent agents side by side.
- Cap calls per service.
- Pick the join rule first.
- Avoid shared writes.
- Cancel agents no longer needed.

### 9.2 What Comes Next

Some agents should wake only when something happens. The next lesson **Event-Driven Agent Pattern** covers agents triggered by events.

