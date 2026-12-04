# Rate-Limit Management

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-rate-limit-management

Model providers limit how much each account may send. A common pair of limits is requests per minute and tokens per minute. Go above either and the provider rejects calls with a 429 error until enough of the limit frees up again. An agent that sends everything at once and retries at once on every 429 creates a storm. Retries use up the limit and real work waits behind them. **Rate-limit management** means tracking your own use and staying under the limits on purpose. Requests wait in a queue on your side. Before sending you check how many requests and tokens the last minute used. Urgent work such as live chat goes first. Background work gets what is left. When a 429 still comes you wait as long as the provider asks.

![Requests arrive and wait in a queue on our side with live chat first. Requests and tokens used this minute are checked. Only what fits the limit is sent. The result is no 429 storms and short waits](../images/aad-rate-limit-management/overview.png)

*Stay under the limit on purpose.*

This lesson covers the kinds of limits and how to track them. It also covers how to share them between urgent and background work. A Python example then sends three minutes of chat and report traffic with and without a managed queue.

---

## 1. Understanding Rate Limits

These words describe the caps that providers place on use.

- **Rate limit:** A cap on how much an account may send in a period.
- **Requests per minute:** How many calls may start in one minute.
- **Tokens per minute:** How many tokens may be sent in one minute.
- **429 error:** The reply that says a limit was passed.
- **Retry after:** A header that says how long to wait before trying again.
- **Sliding window:** Counting use over the last sixty seconds at each moment.
- **Token bucket:** A common way providers enforce limits. Capacity refills a little every moment instead of resetting all at once when a minute ends.

> 💡 **Think of It Like This**
> 
> Think of the cash counter at a cooperative bank in Buldhana. The counter can serve sixty people an hour. When a crowd arrives the guard gives tokens and seats people instead of letting all push to the window.
> 
> Elderly members with urgent needs get called first. Bulk cheque deposits from shops are handled when the queue is short.
> 
> **The counter speed is the rate limit. The guard is the managed queue. Calling urgent members first is priority.**

---

## 2. A Real Story: The Morning Rush

Buldhana is a district in the Vidarbha region of Maharashtra. It is close to Lonar crater lake and grows cotton and soybean.

### 2.1 The Setup

A district cooperative bank in Buldhana ran an agent that answered members about loans and deposits on chat. The same agent also wrote branch reports in the background. Both used one model account with the same two caps. Branch head Vijay Gawande wanted chat replies within a few seconds. Developer Madhuri Chavan sent every call at once and retried at once on any error.

### 2.2 What Went Wrong

Each morning members rushed to chat as report jobs were running. Tokens per minute went over the limit. Every rejected call was retried within a second and was rejected again. Thousands of 429 errors filled the logs. Chat replies took minutes because they waited behind report jobs in the same storm.

Members phoned the branch to complain that the chat was dead.

![Report jobs and chat shared one limit. The morning rush passed tokens per minute. Instant retries added more load. Members waited minutes for replies](../images/aad-rate-limit-management/storm.png)

*Retrying at once made the limit worse.*

### 2.3 A Managed Queue

Madhuri put a queue in front of the model.

> 💡 **Step by Step**
> 
> - Every request waited in a queue inside the agent.
> - The agent counted what it had sent during the previous minute.
> - A request went out only if it fit both limits.
> - Live chat went before report jobs.
> - A quarter of the token limit was kept free for chat.
> - A 429 meant waiting as long as the retry after header said.

---

## 3. Kinds of Limits

Providers often set several limits at once. Some count input tokens and output tokens against separate limits. Limits usually rise as an account moves to higher usage tiers. Read your own provider dashboard for the real numbers because they differ by model and by account.

![Provider limits include request and token counts per minute along with tokens per day and calls in flight](../images/aad-rate-limit-management/limits.png)

*Track every limit that applies.*

| Limit | What Fills It | How to Stay Under |
|---|---|---|
| Requests per minute | Many small calls | Combine or cache calls |
| Tokens per minute | Long prompts and outputs | Trim prompts and cap outputs |
| Tokens per day | Total daily traffic | Batch work and budgets |
| Calls in flight | Many slow calls together | A concurrency cap |

> **Golden Rule**
> 
> Count both requests and tokens before every send. A few long prompts can pass the token limit while the request count still looks low.

---

## 4. Sharing a Limit

When several kinds of work share one account the limit must be divided.

- **Priority:** Live users first and background work after.
- **Reserve:** Keep part of the limit only for urgent work.
- **Separate accounts:** Give background jobs their own limits where allowed.
- **Batch service:** Move bulk work off live limits entirely.
- **Ask for more:** Providers raise limits for steady paying use.

---

## 5. Handling a 429

Even careful clients sometimes get rejected.

- **Read retry after:** Wait as long as the provider says.
- **Back off:** Wait longer after each rejection.
- **Add jitter:** Spread retries so they do not all return at once.
- **Cap tries:** Give up and report after a few attempts.
- **Read the limit headers:** Providers send headers with each reply that show how many requests and tokens remain. A client can slow down before it ever sees a 429.
- **Know your SDK:** The official OpenAI and Anthropic Python SDKs already retry a 429 a couple of times with backoff. The `max_retries` option controls this. Do not stack your own instant retry loop on top of it.
- **Never dodge limits:** Spreading traffic across many accounts to escape limits breaks provider terms.

---

## 6. Rate Limits in Python

This example sends three minutes of traffic to a model with limits of 60 requests and 60000 tokens per minute. Live chat requests arrive often in the middle minute. Report jobs with long prompts arrive every two seconds. The first plan sends everything as soon as it can and retries every second after each 429. The second keeps a queue and puts live chat first and saves a quarter of the token limit for chat. Both count requests and tokens in a sliding window of sixty seconds.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time moves in one second steps so the output is the same on every run.

```python
import random

RPM = 60
TPM = 60000
SECONDS = 180


def arrivals(rng):
    out = []
    for s in range(SECONDS):
        rush = 60 <= s < 120
        for _ in range(rng.choice([0, 1, 1, 2] if rush else [0, 0, 1])):
            out.append({"t": s, "kind": "live", "tokens": rng.randint(800, 1500)})
        if s % 2 == 0:
            out.append({"t": s, "kind": "report", "tokens": rng.randint(3000, 5000)})
    return out


class Window:
    def __init__(self):
        self.sent = []

    def used(self, now):
        self.sent = [(t, k) for t, k in self.sent if t > now - 60]
        return len(self.sent), sum(k for _, k in self.sent)

    def fits(self, now, tokens):
        r, k = self.used(now)
        return r + 1 <= RPM and k + tokens <= TPM

    def add(self, now, tokens):
        self.sent.append((now, tokens))


def naive(reqs):
    w = Window()
    waiting = list(reqs)
    errors = 0
    waits = []
    for now in range(SECONDS * 4):
        still = []
        for r in waiting:
            if r["t"] > now:
                still.append(r)
                continue
            if w.fits(now, r["tokens"]):
                w.add(now, r["tokens"])
                if r["kind"] == "live":
                    waits.append(now - r["t"])
            else:
                errors += 1
                still.append(r)
        waiting = still
    return errors, waits


def managed(reqs):
    w = Window()
    waiting = list(reqs)
    errors = 0
    waits = []
    for now in range(SECONDS * 4):
        ready = sorted([r for r in waiting if r["t"] <= now], key=lambda r: (r["kind"] != "live", r["t"]))
        later = [r for r in waiting if r["t"] > now]
        held = []
        for r in ready:
            reserve = 0 if r["kind"] == "live" else TPM // 4
            r_used, k_used = w.used(now)
            if r_used + 1 <= RPM and k_used + r["tokens"] + reserve <= TPM:
                w.add(now, r["tokens"])
                if r["kind"] == "live":
                    waits.append(now - r["t"])
            else:
                held.append(r)
        waiting = later + held
    return errors, waits


def main():
    rng = random.Random(6)
    reqs = arrivals(rng)
    live = sum(r["kind"] == "live" for r in reqs)
    print(f"Limits {RPM} requests and {TPM} tokens per minute")
    print(f"{len(reqs)} requests in {SECONDS} s  live chat {live}  report jobs {len(reqs) - live}")
    print()
    print("plan             429 errors  live avg wait s  live max wait s")
    for name, fn in (("send and retry", naive), ("managed queue", managed)):
        errors, waits = fn(reqs)
        print(f"{name:<16} {errors:>10}  {sum(waits) / len(waits):>15.1f}  {max(waits):>15}")


main()
```

### 6.2 What You Will See

Save the file as rate_limits.py and run `python rate_limits.py`.

```text
Limits 60 requests and 60000 tokens per minute
193 requests in 180 s  live chat 103  report jobs 90

plan             429 errors  live avg wait s  live max wait s
send and retry        24322            107.0              245
managed queue             0              3.4               19
```

### 6.3 How the Code Works

1. **arrivals.** Makes live chat and report requests with token sizes.
2. **Window.** Keeps a rolling count of recent requests and tokens.
3. **naive.** Tries every waiting request each second and counts each rejection.
4. **managed.** Sorts live chat first and holds back reports when the reserve would be used.
5. **main.** Prints errors and live chat waits for both plans.

Look at the two plans. Sending and retrying caused over twenty four thousand 429 errors. Live chat waited 107 seconds on average and up to four minutes. The managed queue caused no errors. Live chat waited 3.4 seconds on average and at most 19 seconds while reports finished later.

### 6.4 Try These Changes Yourself

1. Remove the reserve for chat and compare live waits.
2. Halve the token limit and see which plan copes.
3. Add a retry after wait of five seconds to the naive plan.

---

## 7. Common Mistakes

These mistakes turn limits into outages.

### 7.1 Mistakes Teams Make

- Retrying 429 errors at once.
- Counting requests but not tokens.
- Background jobs and live chat with equal priority.
- Ignoring the retry after header.
- Several workers each assuming they own the whole limit.
- Trying to escape limits with extra accounts.

> **Golden Rule**
> 
> Keep part of the limit for live users. Background work can always wait a minute but a person on chat cannot.

---

## 8. Interview Questions

These questions check whether you can manage rate limits.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a 429 mean? | A rate limit was passed. |
| Which two limits are most common? | Requests and tokens per minute. |
| Why do instant retries hurt? | They use the limit and cause more rejections. |
| What is a sliding window? | Counting use over the last sixty seconds. |
| How do you protect live users? | Priority and a reserved share of the limit. |
| What should a client do on 429? | Wait as told and back off with jitter. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Track requests and tokens yourself.
- Queue on your side.
- Live work first with a reserve.
- Honour retry after and back off.
- Move bulk work off live limits.

### 9.2 What Comes Next

Queued work needs something to process it. The next lesson **Worker Pools** covers running a set of workers that pull from the queue.

