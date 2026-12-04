# Retries and Timeouts

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-retries-and-timeouts

Outside services slow down and fail for short spells all the time. Retrying is the natural fix and it often works. Done badly it causes harm. Long timeouts leave users waiting for minutes. Instant retries from thousands of users pile onto a service that is already struggling. Retrying an action such as a seat hold can do it twice. This lesson shows how to retry with short timeouts and growing waits and how to stop calling a service that is clearly down.

![A tool call first checks the breaker. If the breaker is open it fails fast. If closed it tries with a two second timeout. On failure it waits with backoff and jitter and checks whether the deadline and tries allow another attempt. If not it gives up clearly](../images/aad-retries-and-timeouts/overview.png)

*Every retry passes through the breaker and respects a deadline.*

You will build a retry loop with a deadline and jitter and a circuit breaker and watch it handle a provider outage.

---

## 1. Understanding Retries and Timeouts

Timeouts decide how long to wait. Retries decide whether to try again. The two must be planned together.

- **Timeout per try:** The longest one attempt may take. Short enough that a stuck call does not hold the user.
- **Overall deadline:** The longest all attempts together may take. Retries stop when it is reached.
- **Backoff:** A wait between tries that grows each time so a struggling service gets room.
- **Jitter:** A random part of the wait so thousands of clients do not retry at the same moment.
- **Circuit breaker:** A switch that stops calls for a while after many failures in a row.

> 💡 **Think of It Like This**
> 
> Think of booking a gas cylinder by phone in Jammu during a shortage. The line is busy. A sensible person does not hang on for half an hour and does not redial every second either. They wait a minute and then two and then a few more before trying.
> 
> After many failed calls they decide the agency is overwhelmed and stop calling for half an hour. Then they try once. If someone answers they carry on as normal.
> 
> **Hanging up after a short ring is the timeout. The growing gaps between calls are backoff. Stopping for half an hour is the open circuit breaker. The single call after the break is the half open test.**

---

## 2. A Real Story: The Festival Rush

Pilgrim towns see huge peaks during festivals. Every booking service is under pressure at the same time.

### 2.1 The Setup

Vikram builds the agent for a helicopter shuttle booking desk in Katra near Jammu. Pilgrims ask for seats and the agent checks the provider's seat service. During festival weeks traffic jumps many times over.

### 2.2 What Went Wrong

The provider slowed down on the first day of the rush. Each call had a 30 second timeout and up to five tries with no wait between them so a pilgrim could wait two and a half minutes for an answer. Thousands of instant retries hit the provider together and kept it overloaded for longer. The seat hold tool was retried as well and some pilgrims got two holds.

### 2.3 Timeouts and Backoff and a Breaker

Vikram cut each try to 2 seconds with an 8 second deadline for all tries. Waits between tries now grow and include jitter. A circuit breaker opens after five failures and fails fast for 30 seconds before a single test call. Only safe lookups are retried. Seat holds are never retried blindly.

![Comparison of long timeouts and instant retries that made pilgrims wait minutes and overloaded the provider against short timeouts with backoff and jitter and a circuit breaker that failed fast and let the provider recover](../images/aad-retries-and-timeouts/retry-compare.png)

*The provider stayed down for some time. Pilgrims got quick answers and the provider got room to recover.*

> 💡 **Step by Step**
> 
> - The first pilgrim's check times out three times with random growing waits between tries. The agent gives up after about six seconds.
> - The second pilgrim's check fails twice more. That makes five failures so the breaker opens.
> - The next pilgrims get an instant answer that the service is busy without any call to the provider.
> - After 30 seconds one test call goes through. The provider is still down so the breaker opens again.
> - After the next 30 second cooldown another test call works because the provider has recovered.
> - The breaker closes and pilgrims get seat counts as normal.

---

## 3. Retrying Safely

Some calls are safe to retry and some are not. Decide before you retry.

| Call | Safe to Retry? | Why |
|---|---|---|
| Check seats | Yes | Reading twice changes nothing |
| Hold a seat | Only with protection | A blind retry can make a second hold |
| Charge a card | Only with a key | Retrying without one can charge twice |
| Send an SMS | Only with a key | Without one the message can go out twice |

If a service sends a Retry-After value use that wait instead of your own backoff. It is the service telling you exactly when it can take more traffic. The next lesson shows how to make writes safe to retry.

Check what your client library already does before adding your own loop. The official OpenAI and Anthropic Python SDKs retry some failures such as connection errors and 429 and 5xx responses two times by default with backoff. Their default read timeout is ten minutes which is far too long for a tool call. Set `max_retries` and `timeout` on the client so its retries fit inside your deadline and do not stack on top of yours. Three SDK tries inside three tries of your own is nine calls.

> **Golden Rule**
> 
> Retry reads freely within the deadline. Retry writes only when the call is protected against running twice.

---

## 4. The Circuit Breaker

Retries help with short blips. When a service is down for minutes retries only add load. A circuit breaker notices this and stops the calls.

![The breaker starts closed and calls go through. After five failures it opens and calls fail fast. After 30 seconds it becomes half open and allows one test call. If the test works it closes and if it fails it opens again](../images/aad-retries-and-timeouts/breaker.png)

*Three states. Open is red because no calls reach the service.*

While the breaker is open the agent should still help the user. It can say the shuttle service is busy and suggest trying in a minute or booking at the counter. A fast honest answer is better than a long silence.

---

## 5. Build Retries and a Breaker in Python

Here is Vikram's retry loop with a fake clock so the run takes no real time. The provider is down for the first 60 seconds. Ten pilgrims arrive nine seconds apart.

### 5.1 The Full Code

```python
import random


class Clock:
    def __init__(self):
        self.now = 0.0

    def sleep(self, seconds):
        self.now += seconds


clock = Clock()
rng = random.Random(4)
TIMEOUT = 2.0


class Provider:
    def __init__(self, recovers_at):
        self.recovers_at = recovers_at
        self.calls = 0

    def check_seats(self, date):
        self.calls += 1
        if clock.now < self.recovers_at:
            clock.sleep(TIMEOUT)
            raise TimeoutError(f"no reply within {TIMEOUT} s")
        clock.sleep(0.3)
        return {"date": date, "seats_left": 14}


class CircuitBreaker:
    def __init__(self, threshold=5, cooldown=30):
        self.threshold = threshold
        self.cooldown = cooldown
        self.state = "closed"
        self.failures = 0
        self.opened_at = None

    def allow(self):
        if self.state == "open" and clock.now - self.opened_at >= self.cooldown:
            self.state = "half_open"
        return self.state != "open"

    def record(self, worked):
        if worked:
            self.failures, self.state = 0, "closed"
            return
        self.failures += 1
        if self.state == "half_open" or self.failures >= self.threshold:
            self.state, self.opened_at = "open", clock.now


def backoff(attempt, base=0.5, cap=4.0):
    return round(rng.uniform(0, min(cap, base * 2 ** attempt)), 2)


def check_with_retries(provider, breaker, date, max_tries=3, deadline=8.0):
    start = clock.now
    for attempt in range(max_tries):
        if not breaker.allow():
            if attempt == 0:
                return "failed fast because the circuit is open"
            return f"failed {attempt} {'try' if attempt == 1 else 'tries'} and then the circuit opened"
        if clock.now - start >= deadline:
            return f"stopped at the {deadline} s deadline"
        try:
            result = provider.check_seats(date)
            breaker.record(True)
            tries = "1 try" if attempt == 0 else f"{attempt + 1} tries"
            return f"{result['seats_left']} seats left after {tries}"
        except TimeoutError:
            breaker.record(False)
            if attempt < max_tries - 1:
                clock.sleep(backoff(attempt))
    return f"gave up after {max_tries} tries"


if __name__ == "__main__":
    provider = Provider(recovers_at=60)
    breaker = CircuitBreaker()
    for pilgrim in range(1, 11):
        clock.now = max(clock.now, (pilgrim - 1) * 9.0)
        outcome = check_with_retries(provider, breaker, "2026-11-02")
        print(f"t={clock.now:5.1f}s pilgrim {pilgrim:2}  {outcome:46} breaker {breaker.state:9} provider calls {provider.calls}")
```

### 5.2 What You Will See

Save the file as `shuttle_retries.py` and run `python shuttle_retries.py`.

```text
t=  6.2s pilgrim  1  gave up after 3 tries                          breaker closed    provider calls 3
t= 13.3s pilgrim  2  failed 2 tries and then the circuit opened     breaker open      provider calls 5
t= 18.0s pilgrim  3  failed fast because the circuit is open        breaker open      provider calls 5
t= 27.0s pilgrim  4  failed fast because the circuit is open        breaker open      provider calls 5
t= 36.0s pilgrim  5  failed fast because the circuit is open        breaker open      provider calls 5
t= 47.0s pilgrim  6  failed 1 try and then the circuit opened       breaker open      provider calls 6
t= 54.0s pilgrim  7  failed fast because the circuit is open        breaker open      provider calls 6
t= 63.0s pilgrim  8  failed fast because the circuit is open        breaker open      provider calls 6
t= 72.0s pilgrim  9  failed fast because the circuit is open        breaker open      provider calls 6
t= 81.3s pilgrim 10  14 seats left after 1 try                      breaker closed    provider calls 7
```

### 5.3 How the Code Works

1. **Clock.** A fake clock that moves forward on sleep so the example is quick and always gives the same output.
2. **Provider.** Times out until it recovers at 60 seconds. Each timeout costs 2 seconds on the clock.
3. **backoff.** Picks a random wait between zero and a growing cap. This is called full jitter.
4. **CircuitBreaker.** Opens after five failures and allows one test call after 30 seconds.
5. **check_with_retries.** Checks the breaker and the deadline before every try and stops after three tries.

### 5.4 Try These Changes Yourself

1. Remove the breaker and count how many more provider calls the ten pilgrims make.
2. Change recovers_at to 20 and see when the breaker closes.
3. Add a Retry-After value to the timeout error and use it instead of backoff.

---

## 6. Common Mistakes

Retry mistakes turn a small outage into a big one.

### 6.1 Mistakes Teams Make

- Using very long timeouts so users wait for minutes.
- Retrying instantly with no wait and no jitter.
- Having a limit on tries but no overall deadline.
- Retrying writes such as holds and payments without protection.
- Calling a service that is clearly down again and again instead of failing fast.

> **Golden Rule**
> 
> Add a circuit breaker to every outside service your agent depends on. When the service is down it protects both your users and the service.

---

## 7. Interview Questions

Retry questions are standard in backend interviews and matter even more for agents.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why have both a timeout and a deadline? | The timeout limits one try and the deadline limits all tries together. |
| What is jitter and why use it? | A random part of the wait so many clients do not retry at the same moment. |
| Which calls are safe to retry? | Reads freely. Writes only when protected against running twice. |
| What does a circuit breaker do? | Stops calls to a failing service for a while and then tests it with one call. |
| What should the agent tell users while the breaker is open? | That the service is busy with a fast honest answer and another option. |
| Why set max_retries and timeout on an SDK client? | Its built in retries and long default timeout otherwise stack on top of your own retry loop. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Use a short timeout per try and a deadline for all tries.
- Wait longer between tries and add jitter.
- Use Retry-After when a service gives it.
- Retry reads freely and protect writes before retrying them.
- Open a circuit breaker after repeated failures.
- Fail fast with an honest message while it is open.

### 8.2 What Comes Next

Writes need protection before they can be retried. In the next lesson **Idempotency in Tool Execution** you will make actions safe to run more than once.

