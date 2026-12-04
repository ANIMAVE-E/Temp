# Handling Agent Failures

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-agent-failures

Agents fail. A tool times out or a service goes down. A model returns nothing useful or a rate limit is hit. In a team of agents one failure can spread. Other agents keep acting on a job that cannot finish. Or the failing agent is called again and again until the whole system slows down. **Handling agent failures** means sorting failures into those that may pass on their own and those that will not. Temporary ones are retried with growing waits and permanent ones are not retried at all. A breaker stops calls to a failing agent and a fallback takes over. Work already done is undone when the job cannot finish.

![A call to an agent fails and the failure kind is checked. Any temporary failure is retried with backoff until a breaker opens and then a fallback agent is used. A permanent failure undoes earlier steps and tells a person](../images/aad-handling-agent-failures/overview.png)

*Two paths. Temporary failures get patience and permanent ones get a person.*

This lesson covers kinds of failure and how to retry safely. It also covers breakers and fallbacks and undoing work. A Python example then labels five parcels while the main courier is down.

---

## 1. Understanding Failures

These words describe how a system reacts when an agent fails.

- **Temporary failure:** One that may succeed if tried again later such as a timeout.
- **Permanent failure:** One that will fail again however often you retry such as an invalid input.
- **Backoff:** Waiting longer between each retry.
- **Circuit breaker:** A switch that stops calls to an agent after repeated failures.
- **Fallback:** Another agent or service used when the main one is unavailable.
- **Compensation:** A step that reverses earlier work when the job has to stop.
- **Parked task:** A failed task set aside for a person with its full history.

> 💡 **Think of It Like This**
> 
> Think of a powerloom unit in Bhiwandi. When the power trips the weaver waits a minute and starts the loom again. When a shaft breaks he does not keep pressing the start button.
> 
> If one loom trips three times in an hour the supervisor stops using it for the shift and moves the job to another loom. Yarn already issued for a cancelled job goes back to the store.
> 
> **Waiting after a power trip is a retry with backoff. The broken shaft is a permanent failure. Stopping the loom after three trips is a circuit breaker and another loom is the fallback. Returning the yarn is compensation.**

---

## 2. A Real Story: The Sale Day the Courier Went Down

Bhiwandi near Mumbai is one of India's largest warehousing hubs. Online sellers ship thousands of parcels a day from its godowns.

### 2.1 The Setup

A warehousing company in Bhiwandi packed orders for online sellers with a team of agents. Owner Imtiyaz Momin wanted every order placed before noon to leave the same day. Developer Swati Mhatre built a stock agent and a truck booking agent and a label agent that called the courier's system.

### 2.2 What Went Wrong

On a sale day the courier's system stopped responding. The label agent retried each label at once with no wait. Thousands of calls went out in a few minutes. The courier treated it as abuse and blocked the account for four hours.

The truck agent had already booked slots for every order before labels existed. Trucks left half empty. About 1,200 orders missed same day dispatch and sellers got poor ratings for late delivery.

![The courier API is down. The label agent retries thousands of times and the account is blocked for 4 hours so 1,200 orders miss dispatch](../images/aad-handling-agent-failures/sale-day.png)

*Fast retries turned a short outage into a long one.*

### 2.3 Failing Well

Swati changed how every agent handled errors.

> 💡 **Step by Step**
> 
> - Errors were sorted. Connection problems and timeouts counted as temporary. Overweight parcels and bad addresses counted as permanent.
> - Temporary failures were retried twice with waits of one and two seconds.
> - After three failures in a row a breaker stopped calls to that courier for five minutes.
> - Labels went to a second courier while the breaker was open.
> - Trucks were booked only after a label existed. A permanent failure released the reserved stock and told a person.

---

## 3. Kinds of Failure

The right response depends on what went wrong.

| Failure | Example | Response |
|---|---|---|
| Timeout or connection | Courier system not responding | Retry with backoff |
| Rate limit | Too many requests | Wait as long as the Retry-After header says and lower the call rate |
| Model overloaded | The model API returns a 5xx error | Retry with backoff then switch to a fallback model |
| Bad output | Label missing a tracking number | Validate and retry with the reason |
| Context too long | The prompt is over the model's limit | No plain retry. Trim or summarise the input first |
| Invalid input | Parcel over the weight limit | No retry and send to a person |
| Agent crash | Code error inside an agent | Restart once then use the fallback |

> **Golden Rule**
> 
> Retry only failures that can pass on their own. Retrying a permanent error just repeats it faster.

---

## 4. Retries and Breakers and Fallbacks

These three work together to keep one failing agent from dragging down the rest.

![A breaker starts closed and calls go through. After 3 failures it opens and calls are skipped. After 5 minutes it is half open and one test call is made. If it works the breaker closes and if it fails it opens again](../images/aad-handling-agent-failures/breaker.png)

*The breaker protects the failing service and your own system.*

- **Backoff:** Wait longer each time such as one then two then four seconds. Add a little random delay so retries do not arrive together.
- **Retry limit:** Stop after a few tries.
- **Breaker:** After repeated failures skip the agent for a while and test it with one call later.
- **Fallback:** Send work to a second agent or a simpler method while the breaker is open.
- **Know your SDK's retries:** The official OpenAI and Anthropic Python clients already retry connection errors and rate limits a couple of times by default through `max_retries`. Your own retry loop on top multiplies the calls. Set `max_retries` on the client or retry in one place only.

---

## 5. Undoing Work Already Done

Some steps happen before the failure. Plan how to undo them.

- **Order steps carefully:** Put actions that are hard to undo last such as booking a truck.
- **Write compensation steps:** For each action write the step that reverses it such as releasing reserved stock.
- **Use the same ID on retries:** A retried booking with the same ID is not booked twice.
- **Park failed tasks:** Keep them with their history so a person can finish them.

---

## 6. Reporting Failures to the Supervisor

In a team of agents the worker that fails is rarely the one that should decide what happens next. The supervisor sees the whole job. So a worker should hand back a clear failure record and not an empty string or a vague apology written by the model.

- **Kind:** Temporary or permanent so the supervisor knows whether a retry can help.
- **Step and input:** Which step failed and on which order or record.
- **Attempts so far:** How many times it was tried so retries are not stacked at every level.
- **Work already done:** Which actions need compensation if the job stops.

With this record the supervisor can retry later or send the task to a fallback agent or run the compensation steps and park the job. Retry in one layer only. If the worker retries three times and the supervisor also retries three times a single outage turns into nine calls.

---

## 7. Handle Failures in Python

This example labels five parcels while the main courier is down. It first retries at once with no limits and books trucks before labels. Then it uses backoff and a breaker and a fallback courier. One parcel is too heavy for any courier and fails permanently.

### 7.1 The Full Code

The code needs only Python 3.9 or newer. The waits are printed and not slept so the run is instant.

```python
ORDERS = {"BW-501": 4, "BW-502": 7, "BW-503": 2, "BW-504": 12, "BW-505": 38}
BREAKER_LIMIT = 3
RETRY_WAITS = [1, 2]


class Courier:
    def __init__(self, name, up, max_kg):
        self.name, self.up, self.max_kg, self.calls = name, up, max_kg, 0

    def label(self, order):
        self.calls += 1
        if not self.up:
            raise ConnectionError(f"{self.name} is not responding")
        if ORDERS[order] > self.max_kg:
            raise ValueError(f"{self.name} takes parcels up to {self.max_kg} kg and {order} weighs {ORDERS[order]} kg")
        return f"{self.name}-{order}"


def naive():
    main = Courier("SwiftShip", False, 30)
    trucks, labels = [], []
    for order in ORDERS:
        trucks.append(order)
        for _ in range(10):
            try:
                labels.append(main.label(order))
                break
            except ConnectionError:
                pass
    return main.calls, trucks, labels


def managed():
    main, spare = Courier("SwiftShip", False, 30), Courier("DeshCargo", True, 30)
    fails, log, trucks, labels = 0, [], [], []
    for order in ORDERS:
        log.append(f"{order}  stock reserved")
        label = None
        if fails < BREAKER_LIMIT:
            for attempt in range(len(RETRY_WAITS) + 1):
                try:
                    label = main.label(order)
                    fails = 0
                    break
                except ConnectionError as e:
                    fails += 1
                    if fails >= BREAKER_LIMIT:
                        log.append(f"{order}  {e} and the breaker opens after {fails} failures so SwiftShip is skipped")
                        break
                    if attempt < len(RETRY_WAITS):
                        log.append(f"{order}  {e} so wait {RETRY_WAITS[attempt]} s and retry")
        else:
            log.append(f"{order}  breaker is open so SwiftShip is not called")
        if label is None:
            try:
                label = spare.label(order)
                log.append(f"{order}  label from DeshCargo")
            except ValueError as e:
                log.append(f"{order}  {e}")
                log.append(f"{order}  no retry for this error so stock is released and a person is told")
                continue
        trucks.append(order)
        labels.append(label)
    return main.calls, trucks, labels, log


calls, trucks, labels = naive()
print("== retry at once with no limits")
print(f"  calls to SwiftShip {calls}  truck slots booked {len(trucks)}  labels made {len(labels)}")
print()
calls, trucks, labels, log = managed()
print("== backoff and a breaker and a fallback")
for line in log:
    print(f"  {line}")
print(f"  calls to SwiftShip {calls}  truck slots booked {len(trucks)}  labels made {len(labels)}")
```

### 7.2 What You Will See

Save the file as courier_failures.py and run `python courier_failures.py`.

```text
== retry at once with no limits
  calls to SwiftShip 50  truck slots booked 5  labels made 0

== backoff and a breaker and a fallback
  BW-501  stock reserved
  BW-501  SwiftShip is not responding so wait 1 s and retry
  BW-501  SwiftShip is not responding so wait 2 s and retry
  BW-501  SwiftShip is not responding and the breaker opens after 3 failures so SwiftShip is skipped
  BW-501  label from DeshCargo
  BW-502  stock reserved
  BW-502  breaker is open so SwiftShip is not called
  BW-502  label from DeshCargo
  BW-503  stock reserved
  BW-503  breaker is open so SwiftShip is not called
  BW-503  label from DeshCargo
  BW-504  stock reserved
  BW-504  breaker is open so SwiftShip is not called
  BW-504  label from DeshCargo
  BW-505  stock reserved
  BW-505  breaker is open so SwiftShip is not called
  BW-505  DeshCargo takes parcels up to 30 kg and BW-505 weighs 38 kg
  BW-505  no retry for this error so stock is released and a person is told
  calls to SwiftShip 3  truck slots booked 4  labels made 4
```

### 7.3 How the Code Works

1. **Courier.** A stand in courier that can be down and has a weight limit. It counts every call.
2. **naive.** Books the truck first and retries ten times at once for each parcel.
3. **managed.** Tries SwiftShip once and then retries twice with waits of one and two seconds. It counts failures in a row across parcels.
4. **The breaker.** After three failures in a row SwiftShip is skipped and DeshCargo is used. A real breaker would let one test call through after five minutes. This short run ends before that.
5. **The permanent error.** An overweight parcel is not retried. Its stock is released and a person is told.
6. **Waits.** The waits are printed and not slept. In real code sleep for the wait plus a small random amount called jitter.

Look at the call counts. The naive run made 50 calls to a courier that was down and booked five trucks with no labels. The managed run made three calls for the first parcel and then the breaker opened. The other parcels did not touch SwiftShip at all. Four parcels got labels from the fallback. The heavy parcel went to a person instead of being retried.

### 7.4 Try These Changes Yourself

1. Bring SwiftShip back up and see every label come from it.
2. Set BREAKER_LIMIT to 1 and count the calls to SwiftShip.
3. Make DeshCargo also go down and decide how the managed run should respond.

---

## 8. Common Mistakes

Failure handling is often added after the first outage. These are the usual gaps.

### 8.1 Mistakes Teams Make

- Retrying at once with no wait.
- Trying permanent errors again.
- Retrying forever with no limit.
- Calling a failing service with no breaker.
- Taking hard to undo actions before the risky steps.
- Dropping failed tasks instead of parking them for a person.
- Retrying at both the worker and the supervisor so calls multiply.

> **Golden Rule**
> 
> Do the actions that are hardest to undo last. A truck that was never booked needs no cancelling.

---

## 9. Interview Questions

These questions check whether you can keep a team of agents working through failures.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Which failures should be retried? | Temporary ones such as timeouts and connection errors. |
| What is backoff? | Waiting longer between each retry. |
| What does a circuit breaker do? | Stops calls to a failing agent for a while after repeated failures. |
| What is a fallback? | Another agent or method used while the main one is unavailable. |
| What is compensation? | A step that reverses earlier work after a job fails. |
| Why use the same ID on retries? | So a repeated action is not done twice. |
| Why retry in only one layer? | Retries at several layers multiply the calls to a service that is already failing. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Sort failures into temporary and permanent.
- Retry temporary ones with backoff and a limit.
- Open a breaker and use a fallback.
- Undo earlier steps when a job cannot finish.
- Park failed tasks for a person.

### 10.2 What Comes Next

Some failures are loops where agents keep passing work around. The next lesson **Preventing Infinite Handoffs** covers how to stop them.

