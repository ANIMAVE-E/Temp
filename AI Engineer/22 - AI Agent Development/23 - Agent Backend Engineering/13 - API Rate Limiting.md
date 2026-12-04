# API Rate Limiting

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-api-rate-limiting

An agent API is costly to serve. Every run calls a model and maybe several tools. A single client stuck in a loop can spend a day's model budget in an hour and slow every other customer. Well meaning clients send bursts at the start of each minute. **API rate limiting** caps how much each caller can use in a period of time. Limits are set per API key or per user and not per IP address because many users share one office network. A token bucket allows short bursts and holds a steady average. Requests that cost more such as starting an agent run take more tokens than cheap reads. A caller over the limit gets status 429 with a Retry-After header so a good client knows exactly when to try again.

![A request arrives with an API key. Its cost is worked out. Tokens are taken from the key's bucket. With enough tokens it is served. With too few it gets 429 with Retry-After](../images/aad-api-rate-limiting/overview.png)

*Fair use measured in tokens.*

This lesson covers the common limiting methods and how to pick limits. It also covers what to tell clients. A Python example then compares a fixed window with a token bucket and stops a runaway script.

---

## 1. Understanding Rate Limits

These words describe capping how much a caller can use.

- **Rate limit:** The most a caller may use in a period of time.
- **Fixed window:** A count that resets at the start of each minute or hour.
- **Token bucket:** A bucket that refills at a steady rate and allows bursts up to its size.
- **Weighted cost:** Charging more tokens for heavier requests.
- **429 Too Many Requests:** The status code for a caller over its limit.
- **RateLimit headers:** Headers that tell the client its limit and what is left.

> 💡 **Think of It Like This**
> 
> Think of a cement dealer's depot in Beawar that gives each contractor a token card. Each card holds up to twenty tokens and gains one token every few minutes. A bag of cement costs one token and a full truck costs ten.
> 
> A contractor with an empty card is told to come back in twenty minutes. A card is given per contractor and not per village so one busy village does not block another.
> 
> **The card is the token bucket. Truck and bag costs are weighted costs. Come back in twenty minutes is Retry-After.**

---

## 2. A Real Story: The Looping Script

Beawar is a town in central Rajasthan between Ajmer and Pali. It is an old trading centre for wool and cotton and now cement.

### 2.1 The Setup

A cement company with its depot network near Beawar offered an agent API to its dealers. Dealers checked orders and started agent runs that planned deliveries. Sales head Mahendra Jain wanted dealers to plug the API into their own billing software. Developer Pallavi Mathur limited each IP address to 20 requests a minute with a simple counter.

### 2.2 What Went Wrong

A dealer's billing script had a bug and started an agent run ten times a second. The counter reset each minute and the script came from many IP addresses through a cloud service. The model budget for the day was gone in an hour. Meanwhile a large dealer office whose staff shared one IP address was blocked all morning.

Every dealer saw errors and the company paid for thousands of useless runs.

![A partner script was stuck in a loop. It started ten agent runs every second. The model budget was gone in an hour. Every dealer saw errors](../images/aad-api-rate-limiting/loop.png)

*A limit on the wrong thing protects nothing.*

### 2.3 Fair Limits

Pallavi redesigned the limits.

> 💡 **Step by Step**
> 
> - Limits were set per API key instead of per IP address.
> - A token bucket replaced the fixed minute counter.
> - Starting a run cost ten tokens and reading a result cost one.
> - Over limit callers were told when to try again.
> - Every reply carried RateLimit headers with what was left.
> - A global cap protected the model budget across all keys.

---

## 3. Limiting Methods

Each method trades simplicity against fairness.

![Tokens refill at a steady rate into a bucket up to a set size. Each request takes its cost. When the bucket is empty the reply is 429 and the client waits for Retry-After](../images/aad-api-rate-limiting/bucket.png)

*Bursts allowed and the average held.*

| Method | Strength | Weakness |
|---|---|---|
| Fixed window | Simple to build | Double bursts at window edges |
| Sliding window | Smooth counts with no edge bursts | A log of every request time per key uses memory and the counter version is only approximate |
| Token bucket | Bursts with a steady average | Two numbers to tune |
| Concurrency limit | Caps runs in progress | Does not cap total use |

> **Golden Rule**
> 
> Limit by API key or user and not by IP address. Offices and mobile networks put many people behind one address and one bad script can use many addresses.

---

## 4. Picking Limits

Limits should match cost and plans.

- **Start from cost:** Work out the model spend a key can cause per hour.
- **Weight heavy calls:** Agent runs cost more tokens than reads.
- **Tie to plans:** Higher plans get bigger buckets.
- **Add a global cap:** Protect the total budget when many keys are busy.
- **Share state:** Keep buckets in a shared store so every server agrees.

---

## 5. Telling Clients

Good responses let clients slow down on their own.

- **Status 429:** Never a 500 or a silent drop.
- **Retry-After:** Seconds until enough tokens are back in the bucket.
- **RateLimit headers:** The limit and what remains on every reply. Many APIs send X-RateLimit-Limit and X-RateLimit-Remaining. The example below uses the older IETF draft names RateLimit-Limit and RateLimit-Remaining. Newer drafts of that standard use two fields named RateLimit and RateLimit-Policy so publish which names you send.
- **Clear error code:** A stable code like rate_limited.
- **Docs:** Publish limits so partners can plan.

---

## 6. Rate Limiting in Python

This example builds a fixed window limiter and a token bucket. A partner sends twenty requests at the end of one minute and twenty at the start of the next. A buggy script then loops at ten requests a second for a minute. Last a dealer mixes cheap reads and costly runs on one weighted bucket and the reply headers are printed.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is passed in as numbers so the results are exact.

```python
import math


class FixedWindow:
    def __init__(self, limit, window):
        self.limit, self.window = limit, window
        self.counts = {}

    def allow(self, key, now, cost=1):
        slot = (key, int(now // self.window))
        used = self.counts.get(slot, 0)
        if used + cost > self.limit:
            return False, self.window - now % self.window
        self.counts[slot] = used + cost
        return True, 0


class TokenBucket:
    def __init__(self, capacity, refill_per_s):
        self.capacity, self.rate = capacity, refill_per_s
        self.state = {}

    def allow(self, key, now, cost=1):
        tokens, last = self.state.get(key, (self.capacity, now))
        tokens = min(self.capacity, tokens + (now - last) * self.rate)
        if tokens >= cost:
            self.state[key] = (tokens - cost, now)
            return True, 0
        self.state[key] = (tokens, now)
        return False, math.ceil((cost - tokens) / self.rate)


def edge_burst(limiter):
    times = [59.0 + i * 0.05 for i in range(20)] + [60.0 + i * 0.05 for i in range(20)]
    ok = sum(limiter.allow("partner-key", t)[0] for t in times)
    return ok


def runaway_script(limiter):
    allowed = 0
    spent = 0
    for i in range(600):
        t = i * 0.1
        ok, _ = limiter.allow("buggy-script", t)
        if ok:
            allowed += 1
            spent += 1800
    return allowed, spent


def headers(limiter, key, now, cost, limit):
    ok, retry = limiter.allow(key, now, cost)
    tokens = limiter.state[key][0]
    h = {"RateLimit-Limit": limit, "RateLimit-Remaining": int(tokens)}
    if not ok:
        h["Retry-After"] = retry
        return 429, h
    return 200, h


def main():
    print("Limit 20 requests a minute for one API key")
    print("A partner sends 20 requests in the last second of a minute and 20 in the first second of the next")
    print(f"  fixed window lets through {edge_burst(FixedWindow(20, 60))} of 40")
    print(f"  token bucket of 20 refilling 20 a minute lets through {edge_burst(TokenBucket(20, 20 / 60))} of 40")
    print()

    print("A buggy script loops for one minute at 10 requests a second")
    allowed, spent = runaway_script(FixedWindow(10_000, 60))
    print(f"  no real limit: {allowed} agent runs and about {spent:,} model tokens")
    allowed, spent = runaway_script(TokenBucket(20, 20 / 60))
    print(f"  token bucket per key: {allowed} agent runs and about {spent:,} model tokens")
    print()

    print("Weighted costs so cheap reads and costly runs share one bucket")
    bucket = TokenBucket(30, 30 / 60)
    calls = [("GET /v1/runs/id", 1)] * 5 + [("POST /v1/runs", 10)] * 3 + [("GET /v1/runs/id", 1)] * 2
    for i, (name, cost) in enumerate(calls):
        code, h = headers(bucket, "dealer-ajmer", i * 0.5, cost, 30)
        print(f"  t={i * 0.5:>3.1f}s {name:<16} cost {cost:>2} -> {code} {h}")


main()
```

### 6.2 What You Will See

Save the file as rate_limits.py and run `python rate_limits.py`.

```text
Limit 20 requests a minute for one API key
A partner sends 20 requests in the last second of a minute and 20 in the first second of the next
  fixed window lets through 40 of 40
  token bucket of 20 refilling 20 a minute lets through 20 of 40

A buggy script loops for one minute at 10 requests a second
  no real limit: 600 agent runs and about 1,080,000 model tokens
  token bucket per key: 39 agent runs and about 70,200 model tokens

Weighted costs so cheap reads and costly runs share one bucket
  t=0.0s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 29}
  t=0.5s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 28}
  t=1.0s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 27}
  t=1.5s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 26}
  t=2.0s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 26}
  t=2.5s POST /v1/runs    cost 10 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 16}
  t=3.0s POST /v1/runs    cost 10 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 6}
  t=3.5s POST /v1/runs    cost 10 -> 429 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 6, 'Retry-After': 7}
  t=4.0s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 6}
  t=4.5s GET /v1/runs/id  cost  1 -> 200 {'RateLimit-Limit': 30, 'RateLimit-Remaining': 5}
```

### 6.3 How the Code Works

1. **FixedWindow.** Counts use per key in each window and resets at the boundary.
2. **TokenBucket.** Refills by elapsed time and takes the cost or gives a retry time.
3. **edge_burst.** Sends forty requests across a minute boundary.
4. **runaway_script.** Sends 600 requests in a minute and adds up model tokens.
5. **headers.** Builds the reply code and RateLimit and Retry-After headers.

Look at the edge burst. The fixed window let all forty through in two seconds which is double the limit. Its token bucket rival let through twenty. A runaway script would have started 600 runs and used over a million model tokens. The bucket held it to 39 runs. In the weighted part the third run was refused with Retry-After 7 while cheap reads still passed.

### 6.4 Try These Changes Yourself

1. Give a premium key a bucket of 60 and compare.
2. Add a global bucket shared by all keys.
3. Print the remaining tokens after each runaway request.

---

## 7. Common Mistakes

These mistakes leave the API open or block the wrong people.

### 7.1 Mistakes Teams Make

- Limiting by IP address alone.
- Fixed windows that allow double bursts.
- The same cost for reads and agent runs.
- Returning 500 instead of 429.
- No Retry-After so clients retry at once.
- Limits kept in one server's memory.

> **Golden Rule**
> 
> Weight requests by what they cost you. Twenty reads and twenty agent runs are very different loads.

---

## 8. Interview Questions

These questions check whether you understand rate limiting.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not limit by IP address? | Many users share addresses and one script can use many. |
| What is the flaw of a fixed window? | Bursts at the edge can double the limit. |
| How does a token bucket work? | It refills steadily and each request takes tokens. |
| What is a weighted cost? | Heavier requests take more tokens. |
| What should an over limit reply include? | Status 429 and Retry-After. |
| Where should bucket state live? | In a shared store such as Redis. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Limit per key or user.
- Prefer token buckets.
- Weight costly calls.
- Reply 429 and say when to retry.
- Keep a global cap.

### 9.2 What Comes Next

Databases have limits of their own. The next lesson **Database Connection Management** covers sharing a small number of connections among many requests.

