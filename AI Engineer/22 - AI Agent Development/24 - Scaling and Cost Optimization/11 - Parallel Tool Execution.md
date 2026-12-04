# Parallel Tool Execution

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-parallel-tool-execution-m24

Running independent tool calls at the same time makes one agent task faster. At scale the picture changes. Hundreds of tasks arrive together and each one fans out to several tools. The agent may now have thousands of calls in flight. Outside services have limits on how many calls they accept at once. Above that limit they reject calls with errors such as 429. Retries then pile on and make things worse. **Parallel tool execution at scale** means running calls together while keeping each tool within its limit. Each tool gets its own cap on calls in flight. Calls above the cap wait in a queue instead of being rejected. The result is nearly as fast as unlimited parallel work but with no rejected calls.

![Many claims arrive together. Tool calls fan out at once. Calls in flight are limited for each tool. Extra calls wait in a queue. Work is fast with no rejections](../images/aad-parallel-tool-execution-m24/overview.png)

*Parallel but within each tool's limit.*

This lesson covers why unlimited parallel calls fail at scale and how to set limits per tool. It also covers how to find the slowest part. A Python example then checks two hundred crop insurance claims four different ways.

---

## 1. Understanding Parallel Calls at Scale

These words describe many calls running together.

- **Concurrency:** How many calls are in flight at the same moment.
- **Fan out:** One task starting several tool calls at once.
- **Concurrency limit:** The most calls a client allows in flight for one tool.
- **Server limit:** The most calls a service accepts at once before rejecting.
- **Semaphore:** A counter that lets only a set number of calls run together.
- **Bottleneck:** The slowest tool that decides the total time.

> 💡 **Think of It Like This**
> 
> Think of a crop insurance camp at the tehsil office in Washim. Hundreds of farmers arrive at once. Each needs a land record check and a bank check and a weather check.
> 
> If everyone crowds the land record window the clerk turns people away. A volunteer gives tokens so only twenty stand at that window at a time while others wait their turn.
> 
> **The crowd is unlimited parallel calls. Each token counter works like a semaphore. Twenty at a window is the concurrency limit.**

---

## 2. A Real Story: The Claim Season Flood

Washim is a district in the Vidarbha region of Maharashtra. Soybean and cotton are its main crops and crop insurance claims rise after heavy rain.

### 2.1 The Setup

An insurance help centre in Washim ran an agent that checked crop loss claims. For each claim it called a weather service and the land record system and a bank check and a satellite crop service. Manager Ganesh Ingle wanted claims checked within minutes. Developer Pallavi Thakre made the agent run all calls for all claims at the same time to be as fast as possible.

### 2.2 What Went Wrong

After a week of heavy rain two hundred claims arrived in one hour. The agent fired eight hundred calls at once. The land record system allowed twenty at a time and the satellite service only ten. Most calls were rejected with 429 errors. Retries came back too soon and were rejected again. After four tries hundreds of calls were given up.

Many farmers were told their claims could not be checked.

![Every claim fired every call at once. The land record server rejected calls with 429. Retries piled on and then gave up. Hundreds of claims were left unchecked](../images/aad-parallel-tool-execution-m24/flood.png)

*Unlimited parallel work overloaded the services.*

### 2.3 Limits per Tool

Pallavi added a limit for each tool.

> 💡 **Step by Step**
> 
> - She found the limit of each outside service.
> - Each tool got a semaphore set to that limit.
> - Calls above the limit waited in a queue on the agent side.
> - Calls inside one claim still ran together.
> - She measured which tool decided the total time.
> - She asked the satellite service for a higher limit.

---

## 3. Setting Limits per Tool

Each outside service has its own capacity.

![Agent workers call weather up to 50 at once and land record up to 20 and bank check up to 30 and satellite up to 10](../images/aad-parallel-tool-execution-m24/limits.png)

*One cap per tool.*

| Tool | Limit | Where It Comes From |
|---|---|---|
| Weather | 50 | Provider plan |
| Land record | 20 | Government system rule |
| Bank check | 30 | Partner agreement |
| Satellite | 10 | Paid tier |
| Model API | Per minute tokens | Provider rate limits |

> **Golden Rule**
> 
> Keep calls in flight below each service's limit. Waiting in your own queue is faster than being rejected and retrying.

---

## 4. Finding the Bottleneck

The slowest tool for its limit decides the total time.

- **Work per tool:** Calls times seconds per call.
- **Divide by the limit:** That gives the least time the tool needs.
- **Largest wins:** The tool with the largest result is the bottleneck.
- **Raise the right limit:** More room on other tools will not help.
- **Cache where possible:** Fewer calls to the bottleneck save the most time.

---

## 5. Good Habits for Parallel Calls

A few habits keep fan out safe.

- **Timeouts on every call:** A stuck call holds a slot forever otherwise.
- **Backoff on 429:** Wait longer after each rejection.
- **Honour retry after:** Many services say how long to wait.
- **Share limits across workers:** Ten workers each with a limit of 20 make 200 calls in flight. Keep one shared counter for each tool in a store such as Redis or give each worker its share of the limit.
- **Watch queue length:** A growing queue means more capacity is needed.

In real Python code the token counter from the Washim camp is `asyncio.Semaphore`. Each tool gets its own semaphore. A call enters with `async with` and waits there when all slots are taken. The slot is freed even when the call fails or times out. The sketch below runs the four tools for 200 claims with sleeps in place of real network calls. Time runs 20 times faster than real seconds so it finishes in about three seconds.

```python
import asyncio
import time

LIMITS = {"weather": 50, "land record": 20, "bank check": 30, "satellite": 10}
SECONDS = {"weather": 1.0, "land record": 2.0, "bank check": 1.5, "satellite": 3.0}
SPEED = 20
SLOTS = {name: asyncio.Semaphore(n) for name, n in LIMITS.items()}
peak = {name: 0 for name in LIMITS}
busy = {name: 0 for name in LIMITS}


async def call_tool(name, claim_id):
    async with SLOTS[name]:
        busy[name] += 1
        peak[name] = max(peak[name], busy[name])
        try:
            await asyncio.wait_for(asyncio.sleep(SECONDS[name] / SPEED), timeout=10)
        finally:
            busy[name] -= 1
    return name, claim_id


async def check_claim(claim_id):
    results = await asyncio.gather(*(call_tool(name, claim_id) for name in LIMITS))
    return len(results)


async def main():
    start = time.perf_counter()
    done = await asyncio.gather(*(check_claim(i) for i in range(200)))
    took = (time.perf_counter() - start) * SPEED
    print(f"claims checked {len(done)}")
    print(f"simulated seconds about {round(took, -1):.0f}")
    for name in LIMITS:
        print(f"  {name:<12} peak in flight {peak[name]:>3}  limit {LIMITS[name]}")


asyncio.run(main())
```

```text
claims checked 200
simulated seconds about 60
  weather      peak in flight  50  limit 50
  land record  peak in flight  20  limit 20
  bank check   peak in flight  30  limit 30
  satellite    peak in flight  10  limit 10
```

All 800 calls were started at once with `asyncio.gather` yet no tool ever had more calls in flight than its limit. The job took about 60 seconds which is the satellite bottleneck worked out in section 4. The semaphores only protect one process. Several worker processes still need the shared counter described above.

---

## 6. Limited Fan Out in Python

This example checks 200 claims that each need four tool calls. Each tool has a time per call and a server limit. A small simulation steps through time in half second ticks. It compares four plans. These are one claim at a time with tools in turn and one claim at a time with tools together. Then come all claims at once with no limit and all claims with a limit per tool.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is simulated so the output is the same on every run.

```python
TOOLS = {
    "weather": {"seconds": 1.0, "limit": 50},
    "land record": {"seconds": 2.0, "limit": 20},
    "bank check": {"seconds": 1.5, "limit": 30},
    "satellite": {"seconds": 3.0, "limit": 10},
}
CLAIMS = 200
TICK = 0.5
RETRY_AFTER = 1.0
MAX_TRIES = 4


def one_claim_at_a_time(parallel_tools):
    per_claim = max(t["seconds"] for t in TOOLS.values()) if parallel_tools else sum(t["seconds"] for t in TOOLS.values())
    return CLAIMS * per_claim, 0, 0


def simulate(bounded):
    queue = {name: [(0.0, 1)] * CLAIMS for name in TOOLS}
    running = {name: [] for name in TOOLS}
    errors = 0
    gave_up = 0
    now = 0.0
    while any(queue.values()) or any(running.values()):
        for name, tool in TOOLS.items():
            running[name] = [end for end in running[name] if end > now]
            ready = [c for c in queue[name] if c[0] <= now]
            later = [c for c in queue[name] if c[0] > now]
            free = tool["limit"] - len(running[name])
            if bounded:
                send, rest = ready[:free], ready[free:]
                queue[name] = later + rest
                running[name] += [now + tool["seconds"]] * len(send)
                continue
            accepted, rejected = ready[:free], ready[free:]
            running[name] += [now + tool["seconds"]] * len(accepted)
            errors += len(rejected)
            retry = []
            for _, tries in rejected:
                if tries >= MAX_TRIES:
                    gave_up += 1
                else:
                    retry.append((now + RETRY_AFTER, tries + 1))
            queue[name] = later + retry
        now += TICK
    return now - TICK, errors, gave_up


def main():
    print(f"{CLAIMS} crop insurance claims each needing 4 tool calls")
    for name, t in TOOLS.items():
        print(f"  {name:<12} {t['seconds']} s per call  server allows {t['limit']} at once")
    print(f"  a rejected call is tried at most {MAX_TRIES} times")
    print()
    print("plan                                   seconds   429 errors   calls given up")
    rows = [
        ("one claim at a time tools in turn", one_claim_at_a_time(False)),
        ("one claim at a time tools together", one_claim_at_a_time(True)),
        ("all claims at once no limit", simulate(bounded=False)),
        ("all claims with a limit per tool", simulate(bounded=True)),
    ]
    for label, (secs, errs, lost) in rows:
        print(f"{label:<38} {secs:>7.0f}   {errs:>10}   {lost:>14}")


main()
```

### 6.2 What You Will See

Save the file as parallel_at_scale.py and run `python parallel_at_scale.py`.

```text
200 crop insurance claims each needing 4 tool calls
  weather      1.0 s per call  server allows 50 at once
  land record  2.0 s per call  server allows 20 at once
  bank check   1.5 s per call  server allows 30 at once
  satellite    3.0 s per call  server allows 10 at once
  a rejected call is tried at most 4 times

plan                                   seconds   429 errors   calls given up
one claim at a time tools in turn         1500            0                0
one claim at a time tools together         600            0                0
all claims at once no limit                  6         2350              480
all claims with a limit per tool            60            0                0
```

### 6.3 How the Code Works

1. **TOOLS.** Seconds per call and the server limit for each tool.
2. **one_claim_at_a_time.** Adds up times for claims handled one after another.
3. **simulate.** Steps through time and starts calls while slots are free.
4. **bounded.** Keeps extra calls in the agent queue instead of sending them.
5. **MAX_TRIES.** A rejected call gives up after four tries.

Look at the table. Handling claims one at a time took 1500 or 600 seconds. Sending everything at once looked fast at six seconds. Yet it caused 2350 rejections and 480 calls were given up so many claims were never checked. With a limit per tool all claims finished in 60 seconds with no errors. The satellite service with ten slots and three seconds per call was the bottleneck.

### 6.4 Try These Changes Yourself

1. Raise the satellite limit to 20 and find the new bottleneck.
2. Set MAX_TRIES to 10 and compare the errors.
3. Add a fifth tool with a limit of 5 and see the total time.

---

## 7. Common Mistakes

These mistakes turn speed into failures.

### 7.1 Mistakes Teams Make

- Unlimited parallel calls to outside services.
- One limit for all tools instead of one per tool.
- Retrying 429 errors at once with no wait.
- Limits per worker that add up past the service limit.
- No timeout so stuck calls hold slots.
- Raising limits on tools that are not the bottleneck.

> **Golden Rule**
> 
> Find the bottleneck tool before adding capacity anywhere. Only more room on that tool makes the whole job faster.

---

## 8. Interview Questions

These questions check whether you can run many tool calls together safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why does unlimited parallel work fail at scale? | Services reject calls above their limits. |
| What is a semaphore used for here? | Capping calls in flight for one tool. |
| Why queue instead of retry? | Waiting in a queue avoids rejection and wasted tries. |
| How do you find the bottleneck? | Work per tool divided by its limit. |
| Why must limits be shared across workers? | Each worker's calls add up at the service. |
| What should 429 retries do? | Back off and honour retry after. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Parallel calls need limits at scale.
- One cap per tool at its service limit.
- Queue extra calls on your side.
- Find and grow the bottleneck.
- Back off on rejections.

### 9.2 What Comes Next

Model providers also limit how much you can send. The next lesson **Rate-Limit Management** covers staying within those limits.

