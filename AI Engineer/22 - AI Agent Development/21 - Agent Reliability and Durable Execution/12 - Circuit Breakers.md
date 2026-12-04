# Circuit Breakers

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-circuit-breakers

When a service goes down every call to it fails. If each call waits for a timeout before failing the agent wastes seconds on every request. Work piles up behind it and the struggling service gets no rest. **A circuit breaker** watches calls to one service. While things are fine it is closed and calls pass through. After a set number of failures it opens. Calls then fail at once without waiting and the agent uses a fallback such as a second provider. After a cooldown it goes half open and lets one trial call through. If that works it closes again. If it fails the breaker opens for another cooldown.

![A closed breaker lets calls pass. When failures reach the limit it opens and fails fast. When the cooldown ends it goes half open and allows one trial call. If the trial works it closes. If it fails it opens again](../images/aad-circuit-breakers/overview.png)

*Give a broken service time to recover.*

This lesson covers the three states of a breaker and how to pick its settings. It also covers fallbacks. A Python example then sends sixty alerts through an outage with and without a breaker.

---

## 1. Understanding Circuit Breakers

These words describe protecting an agent from a failing service.

- **Circuit breaker:** A guard that stops calls to a service after repeated failures.
- **Closed:** Calls pass through as normal.
- **Open:** Calls fail at once without reaching the service.
- **Half open:** One trial call is allowed to test whether the service is back.
- **Failure threshold:** How many failures open the breaker.
- **Cooldown:** How long the breaker stays open before a trial.

> 💡 **Think of It Like This**
> 
> Think of the control room at a district office in Siaha sending warnings by phone. When the phone line to one tower stops working the operator does not keep dialling and waiting each time.
> 
> After three dead calls she switches to the wireless radio. Every ten minutes she tries the phone line once. When a call goes through she goes back to the phone.
> 
> **Switching after three dead calls is the breaker opening. The wireless radio is the fallback. Trying the line every ten minutes is the half open trial.**

---

## 2. A Real Story: The Late Warning

Siaha is the southernmost district headquarters of Mizoram and home to the Mara people. Heavy monsoon rain there often brings landslides.

### 2.1 The Setup

The disaster management office in Siaha used an agent to send weather and landslide alerts by SMS to village leaders. Officer Beizy Hlychho wanted warnings out within a minute. Developer Lalmalsawma Khiangte sent each alert to one SMS gateway with an eight second timeout.

### 2.2 What Went Wrong

During a storm the SMS gateway went down. Every alert waited eight seconds and then failed. Alerts piled up in the queue behind each other. A landslide warning for two villages went out half an hour late through a phone call made by hand.

Luckily families had already moved to higher ground after hearing the rain. The office knew it could not count on luck.

![The SMS gateway went down. Every alert waited 8 seconds to fail. Alerts piled up in the queue. The landslide warning reached villages late](../images/aad-circuit-breakers/pileup.png)

*Waiting on a dead service cost precious time.*

### 2.3 Adding a Breaker

Lalmalsawma added a circuit breaker and a second provider.

> 💡 **Step by Step**
> 
> - Calls to the gateway passed through a breaker.
> - Three failures in a row opened it.
> - While open alerts went at once through a second SMS provider.
> - After ten seconds one trial alert went to the main gateway.
> - A working trial closed the breaker and a failed one opened it again.
> - Every change of state was logged and shown on the control screen.

---

## 3. Choosing Settings

Settings balance quick protection against false alarms.

| Setting | Too Low | Too High |
|---|---|---|
| Failure threshold | Opens on a single blip | Keeps waiting on a dead service |
| Cooldown | Hammers a sick service | Stays on fallback too long |
| Timeout per call | Normal slow calls fail | Each failure costs too much |

- **One breaker per service:** A dead SMS gateway should not block email.
- **Count the right failures:** Timeouts and server errors count. Bad requests do not because the service is fine and the request is wrong.
- **Treat rate limits apart:** A 429 reply means slow down. Wait for the time in its Retry-After header instead of treating it as an outage.
- **Few trials at a time:** Half open lets a small fixed number of calls through. This lesson uses one.

The simple breaker in this lesson counts failures in a row. Libraries such as pybreaker for Python and Resilience4j for Java offer this. Resilience4j and similar tools can also open on a failure rate over a sliding window of recent calls such as half of the last hundred. A rate works better for a busy service that fails some calls but not all. When many copies of the agent run on different machines keep the breaker state in a shared store such as Redis or accept that each copy learns about the outage on its own.

> **Golden Rule**
> 
> Keep a separate breaker for each service. One failing service should not stop calls to the healthy ones.

---

## 4. Fallbacks

An open breaker is only useful if there is another path for the work.

![When the breaker is open the agent can use a second provider or queue the work for later. It can use a cached answer or give a clear message to the user](../images/aad-circuit-breakers/fallbacks.png)

*Fail fast and then do something useful.*

- **Second provider:** Best for urgent work such as alerts.
- **Queue for later:** Fine for work that can wait.
- **Cached answer:** Good for lookups like weather that change slowly.
- **Tell the user:** Say the service is down and when to try again.
- **Tell the model:** When a tool's breaker is open return a short result such as tool unavailable for ten minutes. The agent can then plan around it instead of calling the tool again and again.

Model calls need breakers too. If the main LLM provider starts timing out a breaker can switch the agent to a second model at once. Check that the fallback model can handle the same prompt and tools before you rely on it.

---

## 5. Breakers and Retries Together

Retries and breakers work as a pair.

- **Retries for blips:** Short failures pass after a backoff.
- **Breaker for outages:** Long failures stop the retries.
- **Retries respect the breaker:** No retry while it is open.
- **Watch state changes:** An open breaker is a clear alarm for the team.

---

## 6. A Circuit Breaker in Python

This example sends one alert per second for sixty seconds. The SMS gateway is down from second 10 to second 40. A failed call waits eight seconds and a good one takes one second. Without a breaker every alert tries the gateway. With a breaker three failures open it and alerts go to a fallback at once. Every ten seconds a trial call checks the gateway. Each alert has its own worker so a slow call does not delay the next alert. The waiting time is added up separately to show how much time was lost.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is simulated in seconds.

```python
DOWN_FROM, DOWN_UNTIL = 10, 40
CALLS = 60
TIMEOUT_S = 8
OK_S = 1


def gateway_up(t):
    return not (DOWN_FROM <= t < DOWN_UNTIL)


class Breaker:
    def __init__(self, threshold=3, cooldown=10):
        self.threshold = threshold
        self.cooldown = cooldown
        self.state = "closed"
        self.failures = 0
        self.opened_at = None
        self.log = []

    def allow(self, t):
        if self.state == "open" and t - self.opened_at >= self.cooldown:
            self.set(t, "half open")
        return self.state != "open"

    def record(self, t, ok):
        if ok:
            if self.state != "closed":
                self.set(t, "closed")
            self.failures = 0
            return
        self.failures += 1
        if self.state == "half open" or self.failures >= self.threshold:
            self.opened_at = t
            self.set(t, "open")

    def set(self, t, state):
        self.state = state
        self.log.append(f"t={t:>2}  breaker {state}")


def run(use_breaker):
    breaker = Breaker()
    sent = fallback = gateway_calls = 0
    waited = 0
    for t in range(CALLS):
        if use_breaker and not breaker.allow(t):
            fallback += 1
            continue
        gateway_calls += 1
        ok = gateway_up(t)
        waited += OK_S if ok else TIMEOUT_S
        if ok:
            sent += 1
        else:
            fallback += 1
        if use_breaker:
            breaker.record(t, ok)
    return sent, fallback, gateway_calls, waited, breaker.log


def main():
    print(f"SMS gateway down from t={DOWN_FROM} to t={DOWN_UNTIL}  one alert per second  failed calls wait {TIMEOUT_S} s")
    print()
    for use in (False, True):
        sent, fallback, calls, waited, log = run(use)
        print("With a circuit breaker" if use else "No circuit breaker")
        for line in log:
            print(f"  {line}")
        print(f"  sent by SMS {sent}  sent by fallback {fallback}  calls to the gateway {calls}  seconds spent waiting {waited}")
        print()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as circuit_breaker.py and run `python circuit_breaker.py`.

```text
SMS gateway down from t=10 to t=40  one alert per second  failed calls wait 8 s

No circuit breaker
  sent by SMS 30  sent by fallback 30  calls to the gateway 60  seconds spent waiting 270

With a circuit breaker
  t=12  breaker open
  t=22  breaker half open
  t=22  breaker open
  t=32  breaker half open
  t=32  breaker open
  t=42  breaker half open
  t=42  breaker closed
  sent by SMS 28  sent by fallback 32  calls to the gateway 33  seconds spent waiting 68
```

### 6.3 How the Code Works

1. **gateway_up.** Says whether the gateway works at a given second.
2. **Breaker.allow.** Moves from open to half open after the cooldown and blocks calls while open.
3. **Breaker.record.** Counts failures and opens or closes the breaker.
4. **run.** Sends every alert and counts SMS and fallback sends and waiting time.
5. **main.** Runs with and without the breaker and prints the state log.

Look at the run with no breaker. All sixty alerts hit the gateway and 270 seconds were spent waiting. With the breaker it opened at second 12. Two trials at seconds 22 and 32 failed. The trial at second 42 worked and closed it. Only 33 calls reached the gateway and waiting fell to 68 seconds.

### 6.4 Try These Changes Yourself

1. Set the threshold to 1 and add a single blip at second 5.
2. Raise the cooldown to 30 and compare the waiting time.
3. Count how long each alert waited before it was sent.

---

## 7. Common Mistakes

These mistakes leave agents stuck on dead services.

### 7.1 Mistakes Teams Make

- No breaker on slow outside services.
- One shared breaker for many services.
- No fallback when the breaker opens.
- Letting many trial calls through at once.
- Counting bad requests as service failures.
- Not alerting the team when a breaker opens.

> **Golden Rule**
> 
> Plan a fallback for every breaker. Failing fast only helps if the agent has something useful to do next.

---

## 8. Interview Questions

These questions check whether you understand circuit breakers.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a circuit breaker do? | Stops calls to a service after repeated failures. |
| What are its three states? | Closed and open and half open. |
| What happens when it is open? | Calls fail at once and a fallback is used. |
| What is half open? | One trial call checks if the service is back. |
| Why a separate breaker for each service? | So one failure does not block healthy services. |
| How do retries and breakers work together? | Retries handle blips and breakers handle outages. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Open after a set number of failures.
- Fail fast while open.
- Test with one trial after a cooldown.
- Keep a fallback ready.
- Give each service its own breaker.

### 9.2 What Comes Next

Some jobs fail no matter how many times they run. The next lesson **Dead-Letter Queues** covers where to put them.

