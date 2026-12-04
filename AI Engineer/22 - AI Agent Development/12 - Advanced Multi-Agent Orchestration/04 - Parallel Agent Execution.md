# Parallel Agent Execution

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-parallel-agent-execution

When several agents do work that does not depend on each other there is no reason to wait for one before starting the next. **Parallel agent execution** starts them together and joins their results. The reply then takes as long as the slowest agent instead of the sum of all of them. Running agents together brings new problems. One slow agent can hold the whole reply. A burst of calls can hit the model provider's rate limit. A failure in one branch must not sink the others. Good parallel execution sets a time limit per agent and caps how many calls run at once. It also replies with what arrived and names what did not.

![A cement enquiry fans out to four plant agents. Plants A and B and D answer and Plant C gives no answer. A join waits at most 15 seconds and the reply names the gap](../images/aad-parallel-agent-execution/overview.png)

*Start together and join with a time limit. A missing branch becomes a named gap.*

This lesson covers fan out and join and the limits that keep parallel runs safe. A Python example checks four cement plants one after another and in parallel with and without a timeout. It then shows a cap on calls.

---

## 1. Understanding Parallel Execution

These words describe running agents at the same time.

- **Fan out:** Starting several agents at once on independent parts of a job.
- **Join:** Waiting for the agents and collecting their results.
- **Timeout:** The most time one agent may take before it is treated as no answer.
- **Partial result:** A reply built from the agents that answered in time.
- **Concurrency cap:** The most calls allowed to run at the same moment.
- **Rate limit:** The provider's limit on requests in a short time.
- **Error isolation:** Keeping one agent's failure from stopping the others.

> 💡 **Think of It Like This**
> 
> Think of a cement dealer in Satna with four phones on his desk. A contractor asks how many bags he can get by Friday. One slow dealer calls each plant in turn. A quick dealer dials all four and listens to whoever answers.
> 
> If one plant keeps him on hold he does not make the contractor wait. After a few minutes he gives the total from the three that answered and says he will confirm the fourth.
> 
> **Dialling all four is fan out and adding up the answers is the join. Giving up on hold after a few minutes is the timeout. Answering with three plants and naming the fourth is a partial result.**

---

## 2. A Real Story: The Contractor Who Hung Up

Satna in Madhya Pradesh is known as a cement city. Several large plants around it supply builders across central India.

### 2.1 The Setup

A cement dealer in Satna took bulk enquiries on the phone with an assistant listening in. Owner Rajendra Singh Baghel wanted stock from four plants confirmed during the call. Developer Ankita Soni built an agent for each plant that checked its stock system. The assistant asked the four agents one after another.

### 2.2 What Went Wrong

A bridge contractor asked for 3,000 bags. The four checks took 88 seconds in total and he hung up before the answer came. Ankita switched to running the four agents together. Now Plant C's system was slow and every reply still waited a full minute for it.

On a busy morning three enquiries came in together. Twelve calls hit the model provider at once and several failed with a rate limit error. Those enquiries got no reply at all.

![Four plant checks run three ways. One after another took 88 seconds. Parallel took 60 seconds because it waited for Plant C. Parallel with a timeout took 15 seconds with Plant C marked](../images/aad-parallel-agent-execution/three-runs.png)

*Parallel cut the wait. A timeout cut it again.*

### 2.3 Running Agents Together Safely

Ankita kept the parallel design and added limits.

> 💡 **Step by Step**
> 
> - All four plant agents started at the same time.
> - Each agent had 15 seconds. A plant that did not answer was marked as no answer.
> - The reply gave the bags confirmed and named any plant still to confirm.
> - A cap allowed at most six model calls at once across all enquiries.
> - An error in one agent was caught and treated like a missing answer.

---

## 3. Fan Out and Join

Parallel execution suits parts of a job that need nothing from each other.

- **Check independence:** An agent that needs another agent's result must wait for it. See **Managing Agent Dependencies** next.
- **Start together:** Use async calls or a thread pool so all agents begin at once.
- **Join with a limit:** Wait for results until the timeout and no longer.
- **Keep results labelled:** Each result carries the agent that produced it.

| Approach | Time Taken | Result |
|---|---|---|
| One after another | Sum of all agents | Complete but slow |
| Parallel with no timeout | Slowest agent | Complete but held by one slow agent |
| Parallel with a timeout | At most the timeout | Partial with gaps named |

Plain `asyncio.gather` stops at the first exception unless you pass `return_exceptions=True` or catch errors inside each branch as the example in section 6 does. On Python 3.11 or newer `asyncio.TaskGroup` with `asyncio.timeout` gives the same fan out and join. A TaskGroup cancels the remaining agents when one fails. That suits an all or nothing job. For partial replies catch errors inside each agent wrapper so the other agents keep running.

---

## 4. Limits That Keep Parallel Runs Safe

More calls at once means more ways to fail. These limits keep it under control.

- **Timeouts per agent:** Set them from how long a useful answer should take.
- **Concurrency cap:** Keep the number of live calls under the provider's limit.
- **Catch errors per branch:** One failed agent becomes a gap and not a crash.
- **Cancel what is not needed:** If one result makes others pointless stop them.
- **Same cost:** Parallel runs save time and not money. Every agent still makes its calls.

![Three enquiries need 12 calls. A cap allows 6 calls at a time so the model provider stays within its limit](../images/aad-parallel-agent-execution/cap.png)

*A cap trades a little waiting for no failed calls.*

> **Golden Rule**
> 
> Give every parallel agent a timeout. Without one the slowest agent decides how long every user waits.

---

## 5. Replying With Partial Results

A partial answer is useful only if it is honest.

- **Name the gap:** Say which part did not arrive.
- **Promise a follow up:** Tell the user when the missing part will be confirmed.
- **Hold risky actions:** Do not book or charge based on a partial result.
- **Record the slow agent:** Repeated timeouts point to a system that needs fixing.

---

## 6. Run Agents in Parallel in Python

This example asks four plant agents for stock. Plant C takes 60 seconds. It runs them one after another and then together and then together with a 15 second timeout. It then counts the peak number of calls with and without a cap. Delays are scaled down so the run finishes in under ten seconds.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import asyncio
import time

SCALE = 0.05
TIMEOUT = 15
CAP = 6
PLANTS = {"Plant A": (8, 1200), "Plant B": (11, 800), "Plant C": (60, 900), "Plant D": (9, 650)}


async def plant_agent(name):
    seconds, bags = PLANTS[name]
    await asyncio.sleep(seconds * SCALE)
    return bags


async def sequential():
    return {name: await plant_agent(name) for name in PLANTS}


async def parallel():
    found = await asyncio.gather(*(plant_agent(n) for n in PLANTS))
    return dict(zip(PLANTS, found))


async def parallel_with_timeout():
    async def one(name):
        try:
            return await asyncio.wait_for(plant_agent(name), TIMEOUT * SCALE)
        except asyncio.TimeoutError:
            return "no answer"
        except Exception as exc:
            return f"error {type(exc).__name__}"
    found = await asyncio.gather(*(one(n) for n in PLANTS))
    return dict(zip(PLANTS, found))


def timed(make):
    start = time.perf_counter()
    result = asyncio.run(make())
    return result, int((time.perf_counter() - start) / SCALE)


async def peak_calls(limit, enquiries=3):
    sem, state = asyncio.Semaphore(limit), {"now": 0, "peak": 0}

    async def call():
        async with sem:
            state["now"] += 1
            state["peak"] = max(state["peak"], state["now"])
            await asyncio.sleep(SCALE)
            state["now"] -= 1

    await asyncio.gather(*(call() for _ in range(enquiries * len(PLANTS))))
    return state["peak"]


for name, make in [("one after another", sequential), ("parallel", parallel), ("parallel with a timeout", parallel_with_timeout)]:
    result, seconds = timed(make)
    total = sum(v for v in result.values() if isinstance(v, int))
    print(f"{name:<24} {seconds:>3} s  {result}")
    print(f"{'':<24}       bags confirmed {total:,}")
print()
print(f"3 enquiries at once with no cap  peak model calls {asyncio.run(peak_calls(1000))}")
print(f"3 enquiries at once with a cap   peak model calls {asyncio.run(peak_calls(CAP))}")
```

### 6.2 What You Will See

Save the file as cement_parallel.py and run `python cement_parallel.py`.

```text
one after another         88 s  {'Plant A': 1200, 'Plant B': 800, 'Plant C': 900, 'Plant D': 650}
                               bags confirmed 3,550
parallel                  60 s  {'Plant A': 1200, 'Plant B': 800, 'Plant C': 900, 'Plant D': 650}
                               bags confirmed 3,550
parallel with a timeout   15 s  {'Plant A': 1200, 'Plant B': 800, 'Plant C': 'no answer', 'Plant D': 650}
                               bags confirmed 2,650

3 enquiries at once with no cap  peak model calls 12
3 enquiries at once with a cap   peak model calls 6
```

### 6.3 How the Code Works

1. **PLANTS.** Each plant's delay in seconds and its bags in stock.
2. **plant_agent.** Waits for the plant's delay and returns its stock.
3. **sequential and parallel.** Run the agents one after another or all together with gather.
4. **parallel_with_timeout.** Wraps each agent in wait_for. A timeout becomes no answer and any other exception becomes an error label so one broken plant cannot sink the others.
5. **peak_calls.** Runs twelve calls through a semaphore and records the most running at once.

Look at the three timings. Parallel cut 88 seconds to 60 and the timeout cut it to 15. The last run confirmed 2,650 bags and marked Plant C instead of making the contractor wait. The cap kept the peak at six calls where it would have been twelve.

### 6.4 Try These Changes Yourself

1. Set Plant C's delay to 12 and see all four plants answer within the timeout.
2. Make plant_agent raise a ConnectionError for Plant B and see it reported as a gap while the other plants still answer.
3. Add a fifth plant and see how the sequential and parallel times change.

---

## 7. Common Mistakes

Parallel runs fail in ways that one after another runs do not.

### 7.1 Mistakes Teams Make

- Running agents in parallel when one needs another's result.
- Joining with no timeout.
- Letting one agent's error cancel the whole reply.
- Firing every call at once and hitting rate limits.
- Replying with partial results and not saying what is missing.
- Expecting parallel runs to cost less.

> **Golden Rule**
> 
> Keep the number of live calls under your provider's limit. A burst of failures is worse than a short wait.

---

## 8. Interview Questions

These questions check whether you can run agents together safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When can agents run in parallel? | When no part needs another part's result. |
| How long does a parallel run take? | As long as the slowest agent unless a timeout cuts it. |
| Why add a timeout per agent? | So one slow agent cannot hold every reply. |
| What is a concurrency cap for? | To stay below the provider's rate limit. |
| Does parallel execution save money? | No. It saves time. |
| What should a partial reply include? | What arrived and what is missing and when it will be confirmed. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run independent agents together and join their results.
- Give each agent a timeout.
- Cap calls running at once.
- Turn errors into named gaps.
- Reply honestly with partial results.

### 9.2 What Comes Next

Many agents do depend on each other's results. The next lesson **Managing Agent Dependencies** shows how to run them in the right order.

