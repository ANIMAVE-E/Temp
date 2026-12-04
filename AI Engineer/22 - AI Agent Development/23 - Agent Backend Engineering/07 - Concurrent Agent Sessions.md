# Concurrent Agent Sessions

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-concurrent-agent-sessions

An agent backend rarely serves one person at a time. At a busy hour hundreds of sessions are open and most of their time is spent waiting for the model or a tool. A server that handles one session at a time leaves everyone in a queue. Running them all at once brings new problems. State kept in a shared variable leaks from one user's run into another's. Every session calling the model at once trips the provider's limit. Two messages from the same user can race and overwrite each other. **Concurrent agent sessions** need async handlers so waiting does not block. They need state passed along with each session and a shared cap on calls to the model. They also need a lock so one session handles one message at a time.

![Many users arrive at once. Async handlers serve each request. State travels with each session. A shared limit caps model calls. Each user gets the right answer](../images/aad-concurrent-agent-sessions/overview.png)

*Many sessions at once without cross talk.*

This lesson covers why agent work suits async code and how sessions leak into each other. It also covers the tools that keep them apart. A Python example then serves six traders at a market yard three ways.

---

## 1. Understanding Concurrency

These words describe serving many sessions at the same time.

- **Concurrency:** Making progress on many tasks by switching between them while they wait.
- **I/O bound work:** Work that mostly waits on networks such as model and tool calls.
- **Async handler:** A request handler that gives up control while it waits.
- **Shared state:** Data that many tasks can read and change at once.
- **Semaphore:** A counter that lets only a set number of tasks in at once.
- **Lock:** A guard that lets only one task at a time into a section.

> 💡 **Think of It Like This**
> 
> Think of a price enquiry counter at the market yard in Gondal. One clerk who serves one trader from start to finish while he waits on the phone for rates keeps a long line.
> 
> A better clerk takes several slips and calls for rates while noting each answer on the right slip. The rate office takes only three calls at once so she never dials a fourth. Two slips from the same trader are handled in order.
> 
> **Taking several slips is concurrency. Writing on the right slip is per session state. The cap of three is the semaphore. Handling one trader's slips in order is the lock.**

---

## 2. A Real Story: Cotton for Chilli

Gondal is a town in Rajkot district of Gujarat. Its agricultural market yard is one of the largest in the state for chilli and groundnut and cotton.

### 2.1 The Setup

A commission agents association in Gondal ran a price agent that traders asked about rates on their phones. Secretary Jayesh Vaghasiya wanted answers during the morning rush. Developer Pooja Ribadiya first served one request at a time and then moved to running all requests at once.

### 2.2 What Went Wrong

One at a time made traders wait over a minute at peak. When requests ran at once the code kept the current crop in one shared variable. A trader asking about chilli got the price of cotton because another request had changed the variable while his call waited. The model provider also rejected calls beyond its limit and half the replies were empty.

Traders sold at wrong prices that morning and stopped trusting the agent.

![It was peak hour at the market yard. A shared variable held the crop. Too many calls went to the provider. Wrong prices and missing replies followed](../images/aad-concurrent-agent-sessions/mixed.png)

*Speed without isolation gave wrong answers.*

### 2.3 Safe Concurrency

Pooja rebuilt the handler with a few rules.

> 💡 **Step by Step**
> 
> - Handlers became async so waiting on the model freed the server.
> - All session data was passed as arguments and never kept in globals.
> - A semaphore kept model calls at the provider's limit.
> - Each session got a lock so its messages ran in order.
> - Rejected calls were retried a few times.
> - A load test with many traders ran before each release.

---

## 3. Tools for Concurrency

Four tools cover most agent backends.

![Safe concurrency rests on async waiting and per session state and a semaphore for model calls and a lock per session](../images/aad-concurrent-agent-sessions/tools.png)

*Each tool solves one clash.*

| Tool | Solves |
|---|---|
| Async waiting | Server sitting idle during model calls |
| Per session state | One user's data leaking into another's run |
| Semaphore | Too many calls for the provider or a database |
| Lock per session | Two messages from one user racing |

> **Golden Rule**
> 
> Never keep request data in a global or module variable. In concurrent code another request will change it while yours is waiting.

---

## 4. Where Leaks Hide

Shared state is not always obvious. The crop variable in the story looked harmless because it worked perfectly with one tester.

- **Globals and class attributes:** Changed by every request.
- **Reused client objects:** Some keep the last user or prompt inside.
- **Caches keyed too loosely:** A cache by question alone may return another user's private answer.
- **Mutable defaults:** A default list shared by every call.
- **Blocking calls in async code:** One slow sync call such as `time.sleep` or a sync HTTP client stalls every session on that event loop. Use the async client or wrap the call in `asyncio.to_thread`.
- **Request scoped values:** When a value such as the user id must be visible deep in the code without passing it everywhere use `contextvars`. Each asyncio task gets its own copy so one request cannot see another's value.

---

## 5. Setting Limits

Limits protect outside services and your own budget.

- **Model calls:** Providers usually limit requests per minute and tokens per minute. Cap calls below that and on a 429 error wait for the time in the Retry-After header or back off before trying again.
- **Database connections:** Stay under the pool size.
- **Sessions per server:** Shed or queue load beyond what memory allows.
- **Per user:** One active run per session avoids races and abuse.
- **Limits across servers:** An `asyncio.Semaphore` or `asyncio.Lock` works only inside one process. With four servers each allowing three calls you send twelve. A shared counter in Redis or a queue in front of the model is needed for a true global cap and the coming lessons build that.

---

## 6. Concurrent Sessions in Python

This example serves six traders who send two price questions each. Every model call takes one second and the provider allows three at once. First the server handles one session at a time. Then all sessions run at once with the crop kept in a shared global. Last they run at once with per session state and a semaphore of three and a lock per session and a small retry.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is scaled by SCALE so one second in the story is 50 milliseconds.

```python
import asyncio
import time

SCALE = 0.05
TRADERS = {
    "T1": "chilli", "T2": "groundnut", "T3": "cotton",
    "T4": "onion", "T5": "cumin", "T6": "wheat",
}
PRICES = {"chilli": 21500, "groundnut": 6400, "cotton": 7100, "onion": 1800, "cumin": 24800, "wheat": 2450}
PROVIDER_LIMIT = 3


class Model:
    def __init__(self):
        self.in_flight = 0
        self.peak = 0
        self.rejected = 0

    async def call(self, crop):
        self.in_flight += 1
        self.peak = max(self.peak, self.in_flight)
        try:
            if self.in_flight > PROVIDER_LIMIT:
                self.rejected += 1
                await asyncio.sleep(0.1 * SCALE)
                return None
            await asyncio.sleep(1 * SCALE)
            return f"{crop} at Rs {PRICES[crop]} a quintal"
        finally:
            self.in_flight -= 1


def blocking_model(crop, until):
    time.sleep(max(0, until - time.perf_counter()))
    return f"{crop} at Rs {PRICES[crop]} a quintal"


def elapsed(start):
    return round((time.perf_counter() - start) / SCALE)


def one_at_a_time():
    start = time.perf_counter()
    calls = 0
    for trader, crop in TRADERS.items():
        for _ in range(2):
            calls += 1
            blocking_model(crop, start + calls * SCALE)
    return elapsed(start)


CURRENT = {"crop": None}


async def shared_global(model, trader, crop, out):
    for _ in range(2):
        CURRENT["crop"] = crop
        await asyncio.sleep(0.05 * SCALE)
        answer = await model.call(CURRENT["crop"])
        out.append((trader, crop, answer))


async def careful(model, gate, locks, trader, crop, out):
    for turn in range(2):
        async with locks[trader]:
            answer = None
            for attempt in range(3):
                async with gate:
                    answer = await model.call(crop)
                if answer:
                    break
            out.append((trader, crop, answer))


def mixups(out):
    return sum(1 for trader, crop, answer in out if answer and not answer.startswith(crop))


async def main():
    print(f"{len(TRADERS)} traders send 2 messages each and every model call takes 1 s")
    print(f"The model provider allows {PROVIDER_LIMIT} calls at once")
    print()
    print(f"One session at a time: done in {one_at_a_time()} s")
    print()

    model = Model()
    out = []
    start = time.perf_counter()
    await asyncio.gather(*(shared_global(model, t, c, out) for t, c in TRADERS.items()))
    print(f"All at once with a shared global: done in {elapsed(start)} s")
    print(f"  peak calls {model.peak}  rejected by provider {model.rejected}")
    print(f"  answers about the wrong crop {mixups(out)}  missing answers {sum(a is None for _, _, a in out)}")
    for trader, crop, answer in sorted(o for o in out if o[2] and not o[2].startswith(o[1]))[:2]:
        print(f"    {trader} asked about {crop} and got: {answer}")
    print()

    model = Model()
    out = []
    gate = asyncio.Semaphore(PROVIDER_LIMIT)
    locks = {t: asyncio.Lock() for t in TRADERS}
    start = time.perf_counter()
    await asyncio.gather(*(careful(model, gate, locks, t, c, out) for t, c in TRADERS.items()))
    print(f"All at once with per session state and a limit of {PROVIDER_LIMIT}: done in {elapsed(start)} s")
    print(f"  peak calls {model.peak}  rejected by provider {model.rejected}")
    print(f"  answers about the wrong crop {mixups(out)}  missing answers {sum(a is None for _, _, a in out)}")
    for trader, crop, answer in sorted(out)[:2]:
        print(f"    {trader} asked about {crop} and got: {answer}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as concurrent_sessions.py and run `python concurrent_sessions.py`.

```text
6 traders send 2 messages each and every model call takes 1 s
The model provider allows 3 calls at once

One session at a time: done in 12 s

All at once with a shared global: done in 2 s
  peak calls 6  rejected by provider 6
  answers about the wrong crop 5  missing answers 6
    T1 asked about chilli and got: cotton at Rs 7100 a quintal
    T1 asked about chilli and got: wheat at Rs 2450 a quintal

All at once with per session state and a limit of 3: done in 4 s
  peak calls 3  rejected by provider 0
  answers about the wrong crop 0  missing answers 0
    T1 asked about chilli and got: chilli at Rs 21500 a quintal
    T1 asked about chilli and got: chilli at Rs 21500 a quintal
```

### 6.3 How the Code Works

1. **Model.call.** Counts calls in flight and rejects any beyond the provider limit.
2. **one_at_a_time.** Serves every message in turn with a blocking call.
3. **shared_global.** Stores the crop in a global and reads it after a wait.
4. **careful.** Passes the crop as an argument and uses the semaphore and session lock.
5. **mixups.** Counts answers about a crop the trader did not ask about.

Look at the timings. One at a time took 12 seconds. The shared global version finished in 2 seconds but six calls were rejected and five answers were about the wrong crop. Trader T1 asked about chilli and got cotton. The careful version took 4 seconds and its peak stayed at the provider limit. Every trader got the right crop.

### 6.4 Try These Changes Yourself

1. Raise the semaphore to 6 and count rejected calls.
2. Remove the session lock and send both messages at once.
3. Add twelve traders and see how the time grows.

---

## 7. Common Mistakes

These mistakes appear only under real load.

### 7.1 Mistakes Teams Make

- Serving one session at a time.
- Request data in globals.
- No cap on concurrent model calls.
- Blocking calls inside async handlers.
- Two messages from one user running together.
- Testing only with one user.

> **Golden Rule**
> 
> Load test with many sessions before launch. Cross talk and rate limit errors rarely show up with a single tester.

---

## 8. Interview Questions

These questions check whether you understand concurrent sessions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why does agent work suit async code? | Most time is spent waiting on networks. |
| What causes cross talk? | Request data kept in shared state. |
| What does a semaphore do here? | Caps how many model calls run at once. |
| Why lock per session? | So one user's messages run in order. |
| What harm does a blocking call do in async code? | It stalls every other session. |
| How do you find these bugs? | Load tests with many sessions. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use async for waiting work.
- Pass state with each session.
- Cap model calls with a semaphore.
- Lock each session.
- Load test before launch.

### 9.2 What Comes Next

Some work should not run inside the request at all. The next lesson **Background Workers** covers moving long jobs to separate processes.

