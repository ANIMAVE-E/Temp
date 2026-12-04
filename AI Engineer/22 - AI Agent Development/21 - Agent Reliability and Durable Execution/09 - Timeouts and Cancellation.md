# Timeouts and Cancellation

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-timeouts-and-cancellation

Failures that return an error are easy to handle. Calls that never return are worse. A slow hotel search can hang for minutes while the user stares at a frozen chat. The agent cannot retry or move on because it is still waiting. **Timeouts** put a limit on every wait. Each call gets its own limit and the whole task gets a deadline. **Cancellation** stops work that is no longer wanted such as when a user leaves or changes their mind. Cancelled work must clean up after itself and release any holds. A timeout does not mean the call failed. It means the outcome is unknown and may need checking.

![Set a deadline for the task. Give each call its own timeout. Run calls in parallel. Cancel when the user leaves. Release holds and report](../images/aad-timeouts-and-cancellation/overview.png)

*Never wait forever.*

This lesson covers how to set timeouts and deadlines and how to cancel work cleanly. It also covers what a timeout really tells you. A Python example then plans a trip with and without limits and then cancels one plan midway.

---

## 1. Understanding Timeouts and Cancellation

These words describe limits on waiting and stopping unwanted work.

- **Timeout:** The longest time to wait for one call.
- **Deadline:** The time by which the whole task must finish.
- **Deadline budget:** The time left for later calls after earlier ones used some.
- **Cancellation:** Stopping work that is no longer needed.
- **Cleanup:** Undoing holds and closing resources when work stops.
- **Unknown outcome:** A call that timed out may or may not have done its work.

> 💡 **Think of It Like This**
> 
> Think of a tour desk in Roing planning a snow trip to Mayudia pass. The clerk phones three lodges. If one lodge does not answer in two minutes she moves on. She tells the visitor she will have an answer within ten minutes.
> 
> If the visitor walks off she stops calling and phones back any lodge where she had held a room. If a lodge hung up mid call she calls back later to check whether the room was booked.
> 
> **Two minutes per lodge is the timeout. Ten minutes for the visitor is the deadline. Phoning back to release a room is cleanup.**

---

## 2. A Real Story: The Frozen Chat

Roing is the headquarters of Lower Dibang Valley in Arunachal Pradesh. In winter visitors drive up to Mayudia pass to see snow.

### 2.1 The Setup

A tour company in Roing used an agent to plan snow trips with weather and permit checks and hotel holds. Owner Jibi Pulu wanted plans in under a minute. Developer Mito Linggi called each tool one after another with no time limits.

### 2.2 What Went Wrong

In peak season the hotel search service often hung for several minutes. The chat froze and many users closed it. Their plans kept running in the background. Rooms were held for people who had already left.

Lodges complained that rooms were blocked on busy weekends with no guest.

![The hotel search hung. The chat froze for minutes. Users left but the work continued. Rooms were held for nobody](../images/aad-timeouts-and-cancellation/hang.png)

*No limit and no way to stop.*

### 2.3 Limits and Clean Stops

Mito added timeouts and cancellation.

> 💡 **Step by Step**
> 
> - Each plan got a deadline of one minute.
> - Weather and permit calls got ten seconds and hotel search thirty.
> - Independent calls ran in parallel.
> - A timed out search was reported as unknown and checked later.
> - When a user left the chat the plan was cancelled.
> - Cancelled plans released every room they had held.

---

## 3. Choosing Limits

Limits come from what users can bear and what services usually take.

| Call | Usual Time | Timeout |
|---|---|---|
| Weather | 1 to 2 s | 10 s |
| Permit check | 3 to 5 s | 10 s |
| Hotel search | 10 to 20 s | 30 s |
| Whole plan | About 30 s | 60 s deadline |

- **Look at real timings:** Set limits a little above the slow end.
- **Pass the budget down:** Later calls get only the time left.
- **Parallel where possible:** Calls that do not depend on each other run together.

---

## 4. Three Ways a Call Ends

Each ending needs its own handling.

![A call can finish in time or time out with an unknown outcome or be cancelled and clean up](../images/aad-timeouts-and-cancellation/outcomes.png)

*Plan for all three endings.*

- **Finished:** Use the result.
- **Timed out:** The work may still have happened so check before redoing it.
- **Cancelled:** Release holds and close connections in a cleanup block.

> **Golden Rule**
> 
> Treat a timeout as an unknown outcome and not as a failure. A booking call that timed out may have booked the room anyway.

---

## 5. Cancelling Cleanly

Stopping work is only safe if it leaves nothing behind.

- **Listen for cancel:** User left or changed request or the deadline passed.
- **Stop child calls:** Cancel every call the task started.
- **Cleanup always runs:** Use finally blocks to release holds.
- **Record it:** Mark the task cancelled with the reason.
- **Tell the other side:** Cancelling a local task only stops your own waiting. A hold already made on the lodge's server stays there until you call its release or cancel API from the cleanup block.

### 5.1 Passing the Deadline Down

A per call timeout alone is not enough. Three calls with thirty second limits can still take ninety seconds in a row. Store the task deadline once and give each call the smaller of its own limit and the time left. The sketch below uses `asyncio.timeout` which needs Python 3.11 or newer. On Python 3.11 and later `asyncio.TimeoutError` is the same as the built in `TimeoutError`.

```python
import asyncio
import time

SCALE = 0.01


async def tool(name, seconds):
    await asyncio.sleep(seconds * SCALE)
    return f"{name} ok"


async def step(name, seconds, own_limit, deadline):
    left = (deadline - time.monotonic()) / SCALE
    limit = min(own_limit, left)
    if limit <= 0:
        return f"{name} skipped because the deadline has passed"
    try:
        async with asyncio.timeout(limit * SCALE):
            return await tool(name, seconds)
    except TimeoutError:
        return f"{name} stopped after {round(limit)} s so outcome unknown"


async def main():
    deadline = time.monotonic() + 60 * SCALE
    for name, seconds, own_limit in [("permit check", 25, 30), ("hotel search", 28, 30), ("taxi quote", 10, 30)]:
        print(" ", await step(name, seconds, own_limit, deadline))


if __name__ == "__main__":
    asyncio.run(main())
```

Running it prints this.

```text
  permit check ok
  hotel search ok
  taxi quote stopped after 7 s so outcome unknown
```

The first two calls used 53 of the 60 seconds. So the taxi quote got only the 7 seconds that were left even though its own limit was 30.

### 5.2 Defaults That Wait Too Long

Many libraries do not protect you by default. The `requests` library has no timeout unless you pass `timeout=` on each call. So a stuck server can hang it forever. The official OpenAI and Anthropic Python SDKs wait up to ten minutes for a response by default. That is far longer than any chat user will sit. Set `timeout` on the client or on each call to match your budget. For HTTP calls set a short connect timeout and a separate read timeout.

---

## 6. Timeouts and Cancellation in Python

This example plans a trip with three calls. Without limits it calls them one after another and waits the full 300 seconds for a slow hotel search. With limits it runs the calls in parallel and gives up on the hotel search at 30 seconds. Last a plan that holds a room is cancelled when the user leaves after 40 seconds and its cleanup releases the room.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including asyncio. One simulated second is ten real milliseconds and printed times are rounded to the nearest ten.

```python
import asyncio
import time

SCALE = 0.01
HELD = []


def secs(start):
    return int(round((time.monotonic() - start) / SCALE, -1))


async def tool(name, seconds, hold=False):
    if hold:
        HELD.append(name)
    try:
        await asyncio.sleep(seconds * SCALE)
        return f"{name} ok"
    finally:
        if hold and name in HELD:
            HELD.remove(name)


async def plan_no_limits():
    start = time.monotonic()
    weather = await tool("weather", 2)
    permit = await tool("permit check", 5)
    hotel = await tool("hotel search", 300)
    return [weather, permit, hotel], secs(start)


async def call(name, seconds, limit, hold=False):
    try:
        return await asyncio.wait_for(tool(name, seconds, hold), timeout=limit * SCALE)
    except asyncio.TimeoutError:
        return f"{name} timed out after {limit} s so outcome unknown"


async def plan_with_limits():
    start = time.monotonic()
    results = await asyncio.gather(
        call("weather", 2, 10),
        call("permit check", 5, 10),
        call("hotel search", 300, 30),
    )
    return list(results), secs(start)


async def plan_cancelled(cancel_at):
    start = time.monotonic()
    task = asyncio.ensure_future(asyncio.gather(
        tool("room hold", 120, hold=True),
        tool("permit check", 5),
    ))
    await asyncio.sleep(cancel_at * SCALE)
    held_before = list(HELD)
    task.cancel()
    try:
        await task
    except asyncio.CancelledError:
        pass
    return held_before, list(HELD), secs(start)


async def main():
    results, took = await plan_no_limits()
    print(f"No timeouts  reply after about {took} s")
    for r in results:
        print(f"  {r}")
    print()
    results, took = await plan_with_limits()
    print(f"Timeouts and parallel calls  reply after about {took} s")
    for r in results:
        print(f"  {r}")
    print()
    before, after, took = await plan_cancelled(40)
    print(f"User left the chat  cancelled after about {took} s")
    print(f"  held before cancel {before}")
    print(f"  held after cleanup {after}")


if __name__ == "__main__":
    asyncio.run(main())
```

### 6.2 What You Will See

Save the file as timeouts.py and run `python timeouts.py`.

```text
No timeouts  reply after about 310 s
  weather ok
  permit check ok
  hotel search ok

Timeouts and parallel calls  reply after about 30 s
  weather ok
  permit check ok
  hotel search timed out after 30 s so outcome unknown

User left the chat  cancelled after about 40 s
  held before cancel ['room hold']
  held after cleanup []
```

### 6.3 How the Code Works

1. **tool.** Sleeps for a set time and records a hold that its finally block releases.
2. **plan_no_limits.** Calls each tool in turn with no time limit.
3. **call.** Wraps a tool in asyncio.wait_for and reports a timeout as unknown.
4. **plan_with_limits.** Runs the three calls together with their own limits.
5. **plan_cancelled.** Cancels a running plan and checks the holds after cleanup.

Look at the first plan. The reply took about 310 seconds because the slow search was awaited in full. With limits the reply came after about 30 seconds and the search was marked as unknown. In the last part a room was held before the cancel and released after cleanup.

### 6.4 Try These Changes Yourself

1. Give the whole plan a 20 second deadline and see what is reported.
2. Remove the finally block and watch the hold stay after cancel.
3. Make the permit check slow and see which results arrive.

---

## 7. Common Mistakes

These mistakes leave agents hanging or leaking holds.

### 7.1 Mistakes Teams Make

- Calls with no timeout.
- One timeout for every kind of call.
- No deadline for the whole task.
- Treating a timeout as a clear failure.
- Cancelling without cleanup.
- Letting work run after the user has gone.

> **Golden Rule**
> 
> Release holds in a cleanup block that runs on every exit. Cancelled work that keeps its holds blocks real customers.

---

## 8. Interview Questions

These questions check whether you can use timeouts and cancellation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use timeouts? | So no call can hang the agent forever. |
| What is a deadline? | The time by which the whole task must finish. |
| What does a timeout tell you? | The outcome is unknown. |
| When should work be cancelled? | Once nobody needs it or time is up. |
| What must cancelled work do? | Clean up and release holds. |
| How do you shorten total time? | Run independent calls in parallel. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Give every call a timeout.
- Give every task a deadline.
- Treat timeouts as unknown outcomes.
- Cancel unwanted work.
- Clean up on every exit.

### 9.2 What Comes Next

Retries and unknown outcomes mean a call may run twice. The next lesson **Idempotent Tool Execution** makes repeats harmless.

