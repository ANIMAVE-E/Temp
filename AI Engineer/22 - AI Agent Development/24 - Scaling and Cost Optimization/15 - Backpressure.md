# Backpressure

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-backpressure

Sometimes work arrives faster than an agent can finish it. A queue absorbs short bursts. During a long rush a queue with no limit just keeps growing. Waits stretch from seconds to hours. Memory fills up. Senders who hear nothing assume their work was lost and send it again so the load grows further. **Backpressure** means the system tells senders to slow down when it is full. The queue gets a fixed limit. Work beyond the limit gets a quick busy reply with a time to try again. Senders wait and come back later instead of piling on. Work that is accepted is handled quickly and nothing is silently stuck for hours.

![Work arrives faster than it can be done. The queue has a fixed limit. When full the system replies busy with a retry time. Senders slow down and come back later. Accepted work gets short waits](../images/aad-backpressure/overview.png)

*Push back instead of piling up.*

This lesson covers why unbounded queues fail and the ways to push back. It also covers how to choose a queue limit. A Python example then runs a harvest rush of weighment slips with and without a queue limit.

---

## 1. Understanding Backpressure

These words describe a system protecting itself from overload.

- **Backpressure:** A full system signalling that it cannot take more for now.
- **Unbounded queue:** A queue with no size limit.
- **Bounded queue:** A queue that accepts only up to a set number of items.
- **Load shedding:** Dropping some work on purpose to protect the rest.
- **Busy reply:** A fast answer such as 503 or 429 that says try later.
- **Retry storm:** Senders repeating work because they heard nothing.

> 💡 **Think of It Like This**
> 
> Think of a paddy procurement centre in Bhandara at harvest time. The yard can weigh only so many tractors an hour. If every tractor drives in the yard jams and nobody moves.
> 
> The gatekeeper lets in only as many as the yard can hold. Others get a token with a time to come back. Farmers wait at home instead of in a jam.
> 
> **The yard limit is the bounded queue. The token with a time is the busy reply with retry after. Waiting at home is senders slowing down.**

---

## 2. A Real Story: The Endless Queue

Bhandara is a district in eastern Vidarbha in Maharashtra. It is known for its many lakes and its rice crop.

### 2.1 The Setup

A rice procurement society in Bhandara used an agent to read weighment slips uploaded from collection centres and record each farmer's paddy. Society president Dilip Bhoyar wanted payments to start on the same day. Developer Rashmi Meshram put every upload into a queue with no limit so that nothing would be refused.

### 2.2 What Went Wrong

At the peak of harvest slips came at fifty a minute while the agent read twenty. The queue grew for an hour. Slips waited over a hundred minutes. Centres that saw no result after fifteen minutes uploaded the same slip again. The agent spent much of its time reading duplicates and the queue grew even faster.

Farmers waited at centres until late evening for a record of their paddy.

![A harvest rush sent slips at 50 a minute. The queue grew with no limit. Centres uploaded again after long waits. The result was hours of delay and wasted duplicate work](../images/aad-backpressure/pileup.png)

*Accepting everything made everything slow.*

### 2.3 Pushing Back

Rashmi limited the queue and gave centres a time to try again.

> 💡 **Step by Step**
> 
> - The queue was capped at one hundred slips.
> - A full queue replied at once with busy and a time to retry.
> - Centre apps waited for that time before sending again.
> - Accepted slips were read within minutes.
> - Each slip carried an id so a repeat upload was ignored.
> - Queue length was shown on the society dashboard.

---

## 3. Ways to Push Back

A full system has a few choices.

![When the system is full it can reject with retry after or slow the senders or drop low priority work or add capacity if possible](../images/aad-backpressure/options.png)

*Choose before the rush comes.*

| Option | When It Fits |
|---|---|
| Reject with retry after | Senders can try again later |
| Slow the senders | You control the sending apps |
| Drop low priority work | Some work matters less such as reports |
| Add capacity | Load will stay high and money allows |
| Accept everything | Never during a long rush |

> **Golden Rule**
> 
> Give every queue a limit. A queue that can grow forever turns a short overload into hours of delay for everyone.

---

## 4. Choosing the Limit

The limit links queue size to the longest wait you accept.

- **Longest wait:** Decide how long accepted work may wait.
- **Rate of work:** How many items are finished per minute.
- **Limit:** Longest wait times rate. Five minutes at twenty a minute is one hundred.
- **Memory:** Check that the limit fits in memory with room to spare.
- **Review:** Change the limit when the rate of work changes.

---

## 5. Making Senders Cooperate

Backpressure works only if senders listen.

- **Fast busy replies:** Answer at once and never make the sender wait to be refused.
- **Retry after:** Tell senders when to come back.
- **Jitter:** Spread return times so they do not all arrive together.
- **Ids on work:** Repeats can be spotted and ignored.
- **Clear messages:** Tell people the system is busy and when to try again.

Here is how a real upload endpoint can push back. It uses FastAPI and an `asyncio.Queue` with `maxsize` set. `put_nowait` raises `QueueFull` at once when the queue is full. The endpoint turns that into a 503 reply with a `Retry-After` header of twenty minutes in seconds. A set of seen ids makes a repeat upload harmless. The queue limit is three here so the demo stays short. Workers that read from the queue are left out.

```python
import asyncio

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient

app = FastAPI()
queue = asyncio.Queue(maxsize=3)
seen = set()


@app.post("/slips/{slip_id}")
async def upload(slip_id: str):
    if slip_id in seen:
        return {"status": "already accepted"}
    try:
        queue.put_nowait(slip_id)
    except asyncio.QueueFull:
        return JSONResponse(
            status_code=503,
            content={"status": "busy"},
            headers={"Retry-After": "1200"},
        )
    seen.add(slip_id)
    return {"status": "accepted", "position": queue.qsize()}


client = TestClient(app)
for slip in ["S1", "S2", "S3", "S4", "S2"]:
    r = client.post(f"/slips/{slip}")
    print(slip, r.status_code, r.json(), r.headers.get("retry-after"))
```

```text
S1 200 {'status': 'accepted', 'position': 1} None
S2 200 {'status': 'accepted', 'position': 2} None
S3 200 {'status': 'accepted', 'position': 3} None
S4 503 {'status': 'busy'} 1200
S2 200 {'status': 'already accepted'} None
```

---

## 6. Backpressure in Python

This example runs three hours of weighment slips. The agent reads twenty slips a minute. Slips arrive at twelve a minute except during a one hour rush at fifty. Without backpressure every slip joins the queue and any slip waiting fifteen minutes is uploaded once more. With backpressure the queue holds at most one hundred slips. Extra slips get a reply to retry after twenty minutes.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time moves in one minute steps.

```python
from collections import deque

SERVICE_PER_MIN = 20
MINUTES = 180
GIVE_UP_AFTER = 15


def arrivals(minute):
    return 50 if 30 <= minute < 90 else 12


def unbounded():
    q = deque()
    done = dupes = wasted = 0
    max_wait = 0
    max_len = 0
    for m in range(MINUTES):
        for _ in range(arrivals(m)):
            q.append([m, False, False])
        for item in list(q):
            if not item[1] and m - item[0] == GIVE_UP_AFTER:
                item[1] = True
                dupes += 1
                q.append([m, True, True])
        for _ in range(min(SERVICE_PER_MIN, len(q))):
            t, _, copy = q.popleft()
            max_wait = max(max_wait, m - t)
            done += 1
            wasted += copy
        max_len = max(max_len, len(q))
    return done - wasted, dupes, 0, max_wait, max_len, len(q)


def bounded(limit=100, retry_after=20):
    q = deque()
    later = {}
    done = rejected = 0
    max_wait = 0
    max_len = 0
    for m in range(MINUTES):
        incoming = arrivals(m) + later.pop(m, 0)
        for _ in range(incoming):
            if len(q) < limit:
                q.append(m)
            else:
                rejected += 1
                later[m + retry_after] = later.get(m + retry_after, 0) + 1
        for _ in range(min(SERVICE_PER_MIN, len(q))):
            t = q.popleft()
            max_wait = max(max_wait, m - t)
            done += 1
        max_len = max(max_len, len(q))
    waiting = len(q) + sum(later.values())
    return done, 0, rejected, max_wait, max_len, waiting


def main():
    total = sum(arrivals(m) for m in range(MINUTES))
    print(f"{total} weighment slips over {MINUTES} minutes  agent handles {SERVICE_PER_MIN} a minute")
    print("harvest rush from minute 30 to 90 at 50 a minute")
    print()
    print("plan              real slips done  duplicate uploads  retry replies  max wait min  max queue  left at end")
    for name, (done, dupes, rej, wait, qlen, left) in (
        ("no backpressure", unbounded()),
        ("queue limit 100", bounded()),
    ):
        print(f"{name:<17} {done:>15}  {dupes:>17}  {rej:>13}  {wait:>12}  {qlen:>9}  {left:>11}")


main()
```

### 6.2 What You Will See

Save the file as backpressure.py and run `python backpressure.py`.

```text
4440 weighment slips over 180 minutes  agent handles 20 a minute
harvest rush from minute 30 to 90 at 50 a minute

plan              real slips done  duplicate uploads  retry replies  max wait min  max queue  left at end
no backpressure              2490               3420              0           107       4500         4500
queue limit 100              3360                  0           9060             4         80         1080
```

### 6.3 How the Code Works

1. **arrivals.** Slips per minute with a rush from minute 30 to 90.
2. **unbounded.** Accepts every slip and adds a repeat upload after fifteen minutes of waiting.
3. **bounded.** Accepts up to one hundred and tells the rest to return later.
4. **wasted.** Counts reading time spent on repeat uploads.
5. **main.** Prints real slips done and duplicates and waits and queue size.

Look at the two plans. With no limit the queue reached 4500 and slips waited up to 107 minutes. Centres uploaded 3420 duplicates and so only 2490 real slips were read. With a limit of one hundred the longest wait was four minutes. All 3360 slips read were real. The retry replies spread the rush over a longer time and 1080 slips were still waiting to return at the end.

### 6.4 Try These Changes Yourself

1. Set the limit to 40 and see the waits and retries.
2. Change retry after to five minutes and compare.
3. Add a second agent so twenty more slips are read each minute.

---

## 7. Common Mistakes

These mistakes let overload spread.

### 7.1 Mistakes Teams Make

- Queues with no limit.
- Busy replies that are slow to arrive.
- No retry time in busy replies.
- Senders that retry at once.
- No ids so repeats are processed again.
- Treating backpressure as an error instead of normal behaviour.

> **Golden Rule**
> 
> Reply busy quickly and say when to come back. A slow refusal holds a connection and a worker that real work needs.

---

## 8. Interview Questions

These questions check whether you understand backpressure.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is backpressure? | A full system asking senders to wait. |
| Why are unbounded queues dangerous? | Waits and memory grow without end. |
| How do you pick a queue limit? | Longest accepted wait times rate of work. |
| What should a busy reply include? | A time to retry. |
| What is load shedding? | Dropping some work on purpose to protect the rest. |
| How are repeat uploads handled? | Ids let the system ignore them. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every queue needs a limit.
- Reply busy fast with retry after.
- Senders must wait and jitter.
- Use ids to ignore repeats.
- Watch queue length.

### 9.2 What Comes Next

Overload often comes from one heavy user. The next lesson **Tenant-Level Usage Quotas** covers limits for each customer.

