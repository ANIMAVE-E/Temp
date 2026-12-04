# Parallel Tool Execution

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-parallel-tool-execution

When an agent needs answers from several independent tools it can ask them all at the same time. Six calls that each take half a second can finish in about half a second together instead of three seconds one after another. Parallel execution is a big speed win. It also brings new risks. Too many calls at once can break a provider's limits and one failed call can spoil the whole answer if it is not handled well.

![A buyer asks for the best second flush price. The agent starts the calls at most three at a time to several gardens. One garden Sukna Estate times out and is shown in red. All results are gathered and the agent keeps what worked](../images/aad-parallel-tool-execution/overview.png)

*Many calls start together. A failure is noted and the rest still count.*

This lesson builds parallel tool calls with a limit on how many run at once and a timeout and an error catch for each call.

---

## 1. Understanding Parallel Execution

Parallel execution means starting several tool calls without waiting for each one to finish first.

### 1.1 When Calls Can Run Together

Calls can run together when none of them needs another's result. Six price lookups from six tea gardens are fully independent. Placing an order after reading the price is not because the order needs the price first.

### 1.2 How Python Runs Them

Most tool calls spend their time waiting for a network reply. Python's asyncio can wait on many replies at once. The gather function starts a group of calls and returns all their results together in the same order as the calls. A semaphore limits how many calls are active at the same moment.

### 1.3 When the Model Asks for Several Tools

Current models can ask for several tools in a single reply. With the OpenAI API the reply holds a list of tool calls and the `parallel_tool_calls` setting controls this. With the Anthropic API the reply holds several tool_use blocks. The runtime can run these calls together. It must then send back one result for every call ID. OpenAI expects one tool message per tool_call_id and Anthropic expects all the tool_result blocks together in the next user message. A missing result makes the API reject the next request so even a failed call must return a result.

> 💡 **Think of It Like This**
> 
> Think of a tea tasting room in Siliguri. The taster has samples from six gardens to judge. Brewing them one cup at a time would take all morning. So the assistants brew several cups at once.
> 
> The room has only three kettles so at most three cups brew together. Each cup brews for a fixed time and no longer. If one sample turns out spoilt the taster notes it and judges the other five.
> 
> **Brewing together is parallel execution. Three kettles is the concurrency limit. The fixed brewing time is the timeout. Noting the spoilt sample and carrying on is catching each error on its own.**

---

## 2. A Real Story: The Tea Auction Prices

Tea auctions move fast. A buyer who waits too long for prices can miss the best lots.

### 2.1 The Setup

Ritika works for a tea broker in Siliguri. Buyers ask the broker's agent which of six gardens offers the highest second flush rate. Each garden has its own price service. The auction platform allows a broker at most three requests at the same time.

### 2.2 What Went Wrong

The first version asked the six gardens one by one. At peak time that took about 12 seconds and once a garden's server hung and it took 40. The team then fired all six calls at once. That broke the three request limit and the platform blocked the broker for an hour. On another day one garden's error stopped the whole gather and the buyer got no prices at all.

### 2.3 Parallel With Guards

Ritika rebuilt the calls with three guards. A semaphore keeps at most three calls active. Each call has a one second timeout. Each call catches its own errors and returns a failure result instead of raising. The agent then picks the best price from the gardens that answered.

![Comparison of asking gardens one by one which was slow and then all at once which broke the request limit and lost every answer on one error against parallel calls with a limit and timeout and error catch on every call](../images/aad-parallel-tool-execution/parallel-compare.png)

*Parallel calls saved time. The guards kept that speed from breaking rules or answers.*

> 💡 **Step by Step**
> 
> - A buyer wants to know where second flush tea sells highest today.
> - The agent starts six price calls. The semaphore lets Kurseong Hills and Mirik Valley and Teesta Garden run and makes the other three wait for a free slot.
> - Kurseong Hills and Teesta Garden reply in 0.4 seconds so Sukna Estate and Rohini Slopes start.
> - Rohini Slopes refuses the connection. Its error is caught and returned as a failure result.
> - Sukna Estate does not reply within one second so its call times out on its own.
> - After about 1.4 seconds the agent has four prices and reports ₹640 per kg at Teesta Garden as the best.

---

## 3. Three Guards for Every Parallel Call

Speed without guards causes new problems. Give every parallel call these three protections.

![Each parallel call has a concurrency limit of at most three at once and its own timeout of one second and its own error catch so one failure stays local which is shown in red](../images/aad-parallel-tool-execution/guards.png)

*Three guards on every call. The error catch keeps one failure from spoiling the rest.*

Here is what each guard prevents.

- **Concurrency limit:** Stops the agent from breaking a provider's rate limit or overloading a small server.
- **Timeout per call:** One slow garden cannot hold up the whole answer.
- **Error catch per call:** A failed call becomes a failure result. The other results are kept.

Python also has built in choices. `gather` with `return_exceptions=True` puts each exception in the result list instead of raising it. `asyncio.TaskGroup` does the opposite. When one task fails it cancels the others which suits work that is all or nothing. For tool calls a try block inside each call as in this lesson gives the clearest result for the model.

> **Golden Rule**
> 
> Catch errors inside each parallel call. If one call is allowed to raise it can take every other result down with it.

---

## 4. Using Partial Results

With parallel calls some answers will often be missing. Decide in advance how the agent responds.

| Situation | Good Response |
|---|---|
| Most calls worked | Answer from what arrived and say which sources were missing |
| A required call failed | Retry it once or tell the user that part is unavailable |
| Every call failed | Say the service is down and offer to try again shortly |

Keep results linked to the call that produced them. In the code each result is returned with its garden name so nothing gets mixed up when calls finish in a different order.

---

## 5. Build Parallel Calls in Python

Here is Ritika's code with six fake garden services. One is slow and one refuses connections. The program times the one by one version and the guarded parallel version.

### 5.1 The Full Code

```python
import asyncio
import time

DELAY_SECONDS = {"Kurseong Hills": 0.4, "Mirik Valley": 0.5, "Teesta Garden": 0.4,
                 "Sukna Estate": 3.0, "Rohini Slopes": 0.5, "Dudhia Garden": 0.4}
PRICES = {"Kurseong Hills": 612, "Mirik Valley": 588, "Teesta Garden": 640,
          "Sukna Estate": 700, "Rohini Slopes": 655, "Dudhia Garden": 571}
CALL_TIMEOUT = 1.0
MAX_AT_ONCE = 3


async def fetch_price(estate):
    await asyncio.sleep(DELAY_SECONDS[estate])
    if estate == "Rohini Slopes":
        raise ConnectionError("estate server refused the connection")
    return {"estate": estate, "price_per_kg": PRICES[estate]}


async def guarded(estate, limit):
    async with limit:
        try:
            data = await asyncio.wait_for(fetch_price(estate), CALL_TIMEOUT)
            return estate, {"ok": True, "data": data}
        except asyncio.TimeoutError:
            return estate, {"ok": False, "error": f"no reply within {CALL_TIMEOUT} s"}
        except Exception as error:
            return estate, {"ok": False, "error": str(error)}


async def one_by_one():
    limit = asyncio.Semaphore(1)
    return [await guarded(estate, limit) for estate in DELAY_SECONDS]


async def in_parallel():
    limit = asyncio.Semaphore(MAX_AT_ONCE)
    return await asyncio.gather(*(guarded(estate, limit) for estate in DELAY_SECONDS))


def timed(label, runner):
    start = time.perf_counter()
    results = asyncio.run(runner())
    print(f"{label}: {time.perf_counter() - start:.1f} s")
    return results


if __name__ == "__main__":
    timed("One by one", one_by_one)
    results = timed(f"In parallel with at most {MAX_AT_ONCE} at once", in_parallel)
    print()
    for estate, outcome in results:
        shown = f"₹{outcome['data']['price_per_kg']} per kg" if outcome["ok"] else f"failed: {outcome['error']}"
        print(f"  {estate:15} {shown}")
    good = [o["data"] for _, o in results if o["ok"]]
    best = max(good, key=lambda d: d["price_per_kg"])
    print()
    print(f"Agent: Best second flush price from {len(good)} of {len(results)} gardens is "
          f"₹{best['price_per_kg']} per kg at {best['estate']}. The other {len(results) - len(good)} could not be reached.")
```

### 5.2 What You Will See

Save the file as `tea_prices.py` and run `python tea_prices.py`.

```text
One by one: 3.2 s
In parallel with at most 3 at once: 1.4 s

  Kurseong Hills  ₹612 per kg
  Mirik Valley    ₹588 per kg
  Teesta Garden   ₹640 per kg
  Sukna Estate    failed: no reply within 1.0 s
  Rohini Slopes   failed: estate server refused the connection
  Dudhia Garden   ₹571 per kg

Agent: Best second flush price from 4 of 6 gardens is ₹640 per kg at Teesta Garden. The other 2 could not be reached.
```

### 5.3 How the Code Works

1. **fetch_price.** A fake garden service that waits a little and then returns a price or raises an error.
2. **guarded.** Holds a semaphore slot and applies the timeout and catches every error. It always returns the garden name with a result.
3. **one_by_one.** Uses a semaphore of one so calls run strictly in turn.
4. **in_parallel.** Uses gather with a semaphore of three so calls overlap safely.
5. **The answer.** Picks the best price from the gardens that worked and says how many were missing.

### 5.4 Try These Changes Yourself

1. Raise MAX_AT_ONCE to 6 and see the total time drop. Think about what the platform would say.
2. Lower CALL_TIMEOUT to 0.45 and count how many gardens still answer.
3. Remove the error catch from guarded and watch one failure break the whole gather.

---

## 6. Common Mistakes

Parallel bugs often appear only under real load.

### 6.1 Mistakes Teams Make

- Running independent calls one after another and making users wait.
- Firing every call at once with no limit and breaking provider rules.
- Giving the whole group one timeout but none for each call.
- Letting one exception throw away every other result.
- Running dependent calls together so one reads data that is not ready.

> **Golden Rule**
> 
> Match your concurrency limit to the strictest provider you call. Breaking a rate limit can block every user of your agent.

---

## 7. Interview Questions

Parallel execution questions test practical backend skills inside agent systems.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When can tool calls run in parallel? | When none of them needs another's result. |
| How do you limit how many calls run at once? | Use a semaphore that only lets a set number of calls hold a slot. |
| Why give each call its own timeout? | So one slow tool cannot hold up the whole answer. |
| Why catch errors inside each call? | So one failure becomes a result and does not cancel the others. |
| What should the agent do with partial results? | Answer from what arrived and say clearly what is missing. |
| The model asked for three tools in one reply. What must the runtime send back? | One result for every call ID even when a call failed. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Independent calls can run at the same time.
- asyncio gather waits on many calls together.
- A semaphore limits how many calls run at once.
- Each call needs its own timeout and its own error handling.
- Keep each result linked to its call.
- Answer from partial results and name what is missing.

### 8.2 What Comes Next

Results from many tools arrive in many formats and qualities. In the next lesson **Tool Result Processing** you will clean and check results before the model reads them.

