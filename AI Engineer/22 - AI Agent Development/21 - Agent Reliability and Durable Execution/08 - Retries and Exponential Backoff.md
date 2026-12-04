# Retries and Exponential Backoff

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-retries-and-exponential-backoff

Calls to tools and services fail now and then. A network blips or a server is briefly busy. Trying again often works. Retrying badly makes things worse. If every client retries at once and keeps retrying every second a struggling server never gets a chance to recover. **Retries with exponential backoff** retry only errors that may pass. Each wait is longer than the last such as 2 then 4 then 8 seconds. **Jitter** adds a random part to each wait so clients do not all return at the same moment. A cap on attempts and total time stops retries from going on forever.

![A call fails. If it is not worth retrying stop and report. If it is wait 2 then 4 then 8 seconds. Add random jitter. Try again up to a limit](../images/aad-retries-and-exponential-backoff/overview.png)

*Wait longer each time and spread out.*

This lesson covers which errors to retry and how to space retries. It also covers why jitter matters. A Python example then compares four retry plans after a server outage.

---

## 1. Understanding Retries

These words describe trying a failed call again.

- **Retry:** Making the same call again after a failure.
- **Transient error:** A failure that may pass such as a timeout or a busy server.
- **Permanent error:** A failure that will repeat such as a bad argument.
- **Exponential backoff:** Multiplying the wait after each failure. The factor is usually 2 so the wait doubles.
- **Jitter:** A random part added to the wait so clients spread out.
- **Retry storm:** Many clients retrying together and overloading a service.

> 💡 **Think of It Like This**
> 
> Think of fifty people at a bank branch in Daporijo when the server goes down. If everyone presses the counter bell every second the clerk cannot even restart the computer.
> 
> A sensible manager hands out tokens and asks people to come back in a few minutes and then a bit later. People drift back at different times and the counter clears quickly once the system is up.
> 
> **Coming back later each time is exponential backoff. Drifting back at different times is jitter. Everyone pressing the bell is a retry storm.**

---

## 2. A Real Story: The Retry Storm

Daporijo is the headquarters of Upper Subansiri district in Arunachal Pradesh on the banks of the Subansiri river. Network links in the district often drop in heavy rain.

### 2.1 The Setup

A cooperative bank in Daporijo used agents to check loan applicants with a credit bureau service. Manager Tamar Bagra wanted checks done while applicants waited. Developer Yomge Riba set each agent to retry a failed check every second until it worked.

### 2.2 What Went Wrong

One morning the bureau service went down for a few minutes. Every agent at every branch started retrying each second. When the service came back the flood of retries knocked it over again and again. The bureau blocked the bank's key for an hour.

Dozens of applicants waited all morning and some went to a moneylender instead.

![The bureau server went down. Every agent retried each second. The server stayed overloaded. The branch was blocked and loans were delayed](../images/aad-retries-and-exponential-backoff/storm.png)

*Retries made the outage longer.*

### 2.3 Backing Off

Yomge rewrote the retry rules.

> 💡 **Step by Step**
> 
> - Only timeouts and busy errors were retried.
> - Bad requests and refusals were reported at once.
> - Each wait doubled starting at two seconds up to one minute.
> - A random amount was added to every wait.
> - Each check stopped after eight tries.
> - A wait time sent by the service was always respected.

---

## 3. Which Errors to Retry

Retrying the wrong errors wastes time and money.

| Error | Retry? | Why |
|---|---|---|
| Timeout or dropped connection | Yes | The next try may be faster |
| Server busy or 503 and gateway errors 502 or 504 | Yes | Load may drop |
| Too many requests or 429 | Yes after the wait it gives | The service said when in its Retry-After header |
| Bad request or 400 | No | Same input fails again |
| Not allowed or 403 | No | Rights will not change |
| Payment declined | No | Needs the user |

> **Golden Rule**
> 
> Retry only errors that may pass on their own. Retrying a bad request just repeats the same failure and adds load.

---

## 4. Spacing Retries

Waits grow so a struggling service gets room to recover.

![After try 1 fails wait about 2 seconds then about 4 then about 8 then about 16 and then stop](../images/aad-retries-and-exponential-backoff/waits.png)

*Each wait doubles with a random part.*

- **Start small:** One or two seconds catches short blips.
- **Double each time:** Load from retries falls quickly.
- **Cap the wait:** A minute or so is usually enough.
- **Add jitter:** Pick a random wait up to the current limit.
- **Limit the tries:** Then give up and report.

---

## 5. Retries in Agents

Agents add a few special concerns.

- **One layer only:** If the tool and the agent both retry the attempts multiply. Three tries at two layers means up to nine calls to the service.
- **Safe to repeat:** Only retry actions that cannot double charge or double book.
- **Model calls too:** Rate limits on models need the same backoff.
- **Tell the user:** Say the service is slow instead of silently waiting.

### 5.1 Retries Already Built Into SDKs

Many client libraries already retry for you. The official OpenAI and Anthropic Python SDKs retry connection errors and timeouts and 408 and 409 and 429 and 5xx responses twice by default with exponential backoff. They also respect a Retry-After header. You change this with `max_retries` on the client such as `OpenAI(max_retries=5)` or per call with `client.with_options(max_retries=0)`. If your agent loop also wraps the call in its own retry then the layers multiply. Pick one layer and turn the other off.

### 5.2 A Small Retry Helper

For tools that have no built in retry a small helper is enough. It retries only transient errors. It uses the wait the service asks for when one is given and full jitter otherwise. It raises the last error once the tries run out. The demo fakes a credit bureau and skips real sleeping so it runs at once.

```python
import random
import time


class TransientError(Exception):
    def __init__(self, message, retry_after=None):
        super().__init__(message)
        self.retry_after = retry_after


class PermanentError(Exception):
    pass


def call_with_retry(fn, max_tries=5, base=1.0, cap=60.0, sleep=time.sleep, rng=None):
    rng = rng or random.Random()
    for attempt in range(1, max_tries + 1):
        try:
            return fn()
        except PermanentError:
            raise
        except TransientError as err:
            if attempt == max_tries:
                raise
            if err.retry_after is not None:
                wait = err.retry_after
            else:
                wait = rng.uniform(0, min(cap, base * 2 ** attempt))
            print(f"  try {attempt} failed with {err}  waiting {wait:.2f} s")
            sleep(wait)


def flaky_bureau(replies):
    def check():
        reply = replies.pop(0)
        if reply == "ok":
            return "credit score 742"
        if reply == "429":
            raise TransientError("429 too many requests", retry_after=5)
        if reply == "503":
            raise TransientError("503 service busy")
        raise PermanentError("400 bad PAN number")
    return check


def main():
    rng = random.Random(7)
    no_sleep = lambda seconds: None
    print("Busy then rate limited then fine")
    print(" ", call_with_retry(flaky_bureau(["503", "429", "ok"]), sleep=no_sleep, rng=rng))
    print("Bad input")
    try:
        call_with_retry(flaky_bureau(["400"]), sleep=no_sleep, rng=rng)
    except PermanentError as err:
        print(f"  not retried  {err}")


if __name__ == "__main__":
    main()
```

Running it prints this.

```text
Busy then rate limited then fine
  try 1 failed with 503 service busy  waiting 0.65 s
  try 2 failed with 429 too many requests  waiting 5.00 s
  credit score 742
Bad input
  not retried  400 bad PAN number
```

The 503 got a random wait under two seconds. The 429 used the five seconds the service asked for. The bad PAN number failed at once with no retry. Libraries such as tenacity give the same features with decorators if you prefer not to write your own.

---

## 6. Compare Retry Plans in Python

This example has fifty clients whose first call fails because the server is down for ten seconds. After that the server serves eight calls per second. Four plans are compared. One retries every second and one waits a fixed two seconds. One uses exponential backoff and one adds full jitter to it. Each client gets at most eight tries.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is simulated in whole seconds and the seed is fixed.

```python
import random
from collections import defaultdict

CLIENTS = 50
OUTAGE_UNTIL = 10
CAPACITY = 8
MAX_TRIES = 8
HORIZON = 400


def delay(strategy, attempt, rng):
    if strategy == "immediate":
        return 1
    if strategy == "fixed 2 s":
        return 2
    base = min(60, 2 ** attempt)
    if strategy == "exponential":
        return base
    return rng.randint(1, base)


def simulate(strategy, seed=4):
    rng = random.Random(seed)
    due = defaultdict(list)
    for c in range(CLIENTS):
        due[0].append((c, 1))
    sent = 0
    peak = 0
    done_at = {}
    gave_up = 0
    for t in range(HORIZON):
        arrivals = due.pop(t, [])
        if not arrivals:
            continue
        sent += len(arrivals)
        if t > 0:
            peak = max(peak, len(arrivals))
        served = 0 if t < OUTAGE_UNTIL else CAPACITY
        for i, (c, attempt) in enumerate(arrivals):
            if i < served:
                done_at[c] = t
            elif attempt >= MAX_TRIES:
                gave_up += 1
            else:
                due[t + delay(strategy, attempt, rng)].append((c, attempt + 1))
    last = max(done_at.values()) if done_at else None
    return sent, peak, len(done_at), gave_up, last


def main():
    print(f"{CLIENTS} clients  server down for {OUTAGE_UNTIL} s then serves {CAPACITY} per second  at most {MAX_TRIES} tries")
    print()
    print(f"{'strategy':<26}{'requests':>9}{'retry peak':>12}{'served':>8}{'gave up':>9}{'last done':>11}")
    for s in ("immediate", "fixed 2 s", "exponential", "exponential with jitter"):
        sent, peak, ok, gave_up, last = simulate(s)
        print(f"{s:<26}{sent:>9}{peak:>12}{ok:>8}{gave_up:>9}{(str(last) + ' s') if last is not None else 'never':>11}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as backoff.py and run `python backoff.py`.

```text
50 clients  server down for 10 s then serves 8 per second  at most 8 tries

strategy                   requests  retry peak  served  gave up  last done
immediate                       400          50       0       50      never
fixed 2 s                       376          50      24       26       14 s
exponential                     320          50      40       10      182 s
exponential with jitter         237          33      50        0       42 s
```

### 6.3 How the Code Works

1. **delay.** Returns the wait for each plan and attempt.
2. **simulate.** Moves second by second and serves up to CAPACITY calls after the outage.
3. **retry peak.** The most calls arriving in one second after the first.
4. **gave up.** Clients that used all eight tries without success.
5. **last done.** When the final client was served.

Look at the immediate plan. It sent 400 calls and served nobody because all tries were used during the outage. Fixed waits served only 24. Plain exponential backoff served 40 but clients came back in lockstep so the last finished at 182 seconds. Jitter served all fifty by 42 seconds with the fewest calls and a lower peak.

### 6.4 Try These Changes Yourself

1. Raise CAPACITY to 20 and compare the plans.
2. Lengthen the outage to 40 seconds.
3. Cap the exponential wait at 8 seconds and see what changes.

---

## 7. Common Mistakes

These mistakes turn a short outage into a long one.

### 7.1 Mistakes Teams Make

- Retrying immediately in a tight loop.
- Retrying permanent errors.
- No jitter so clients return together.
- No limit on attempts or time.
- Retrying at several layers at once.
- Retrying actions that are unsafe to repeat.

> **Golden Rule**
> 
> Add jitter to every backoff. Without it every client wakes at the same moment and hits the service together.

---

## 8. Interview Questions

These questions check whether you can design retries.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Which errors should be retried? | Transient ones such as timeouts and busy errors. |
| What is exponential backoff? | Doubling the wait after each failure. |
| What does jitter do? | Spreads clients out so they do not return together. |
| What is a retry storm? | Many clients retrying at once and overloading a service. |
| Why cap attempts? | So failures end and get reported. |
| Why retry at one layer only? | Retries at many layers multiply. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Retry only transient errors.
- Double the wait each time.
- Add jitter to every wait.
- Set a limit on tries and on time spent.
- Retry at one layer only.

### 9.2 What Comes Next

Some calls never fail and never return either. The next lesson **Timeouts and Cancellation** covers putting limits on waiting.

