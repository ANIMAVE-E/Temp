# Retry & Fallback

*AI Engineer › Orchestration Frameworks › Tool Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/retry-fallback

The previous lesson Dynamic Tool Selection covered how an agent picks the right tool at run time. Picking the right tool is not enough if that tool times out or returns a rate limit error. This lesson covers retry and fallback for tool calls: trying a failed call again in a controlled way and switching to another tool or a safe default when retrying will not help. The next lesson Error Handling covers what to do with the errors that remain.

![A tool call failing due to a temporary transient problem retry and fallback automatically recovering instead of letting the whole process fail the overall task continuing successfully despite one individual tool hiccup](../images/retry-fallback/1785998756896-250821996.png)

*This is exactly what retry and fallback provide: automatically recovering from a temporary tool failure instead of letting the whole task fail.*

---

## 1. Introduction

### 1.1 What is it?

Retry means calling the same tool again after a failure that is likely to be temporary such as a timeout or HTTP 429 or HTTP 503. A retry policy sets how many attempts to make and how long to wait between them and which errors count as retryable. Fallback means moving to an alternative after retries are used up or after a failure that will not go away: a backup API or a cached result or a simpler tool or a polite message. Together they form a small decision tree around every tool call.

### 1.2 Why does it exist?

Agents call many outside services in one run: search APIs and databases and payment gateways and internal microservices. Each one fails now and then. If one in fifty calls fails and an agent makes ten calls per task then roughly one task in five hits at least one failure. Without retries most of those failures would end the task even though the service would have answered a second later. Without fallbacks a long outage of one service would stop every task that needs it.

### 1.3 Why should you learn it?

Retry and fallback look simple and are easy to get wrong. Retrying too fast makes an overloaded service worse. Retrying a payment can charge a customer twice. Retrying a bad request wastes time and money. This lesson shows how to decide what to retry and how to wait and when to stop and how to fall back. You met tool retry and tool fallback in the Tool Usage Patterns module of AI Agents & Tool Calling. Here you build them as one orchestration layer around all tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of calling a friend in a place with weak network. If the call drops you wait a few seconds and try again. If it drops three times you send a WhatsApp message instead. If the number is wrong you do not keep calling: you fix the number. That is retry with backoff and fallback and the rule that permanent errors are not retried.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel assistant checked PNR status through a partner API that sometimes timed out during the morning rush. Every timeout failed the whole chat. The team first added retries with no delay and made things worse: retries tripled the load during the rush. They switched to exponential backoff with jitter and a cap of two attempts and a fallback to the last cached status with its age shown to the user. Failed chats dropped sharply and the partner's load stayed steady.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dynamic Tool Selection from the previous lesson picks a tool. Retry and fallback make that tool call dependable. Error Handling in the next lesson then deals with the failures that survive retries and fallbacks such as reporting them clearly to the agent and the user.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transient error | A failure likely to pass on its own such as a timeout or HTTP 429 or 503 |
| Permanent error | A failure that will repeat on every attempt such as HTTP 400 or 401 or 404 or invalid input |
| Retry policy | Rules for how many attempts and which errors to retry and how long to wait |
| Exponential backoff | Waiting longer after each failure such as 0.5 then 1 then 2 seconds up to a cap |
| Jitter | Random variation added to the wait so many clients do not retry at the same moment |
| Idempotent | Safe to repeat: calling it twice has the same effect as once |
| Fallback | An alternative tool or cached result or default answer used when retries cannot help |

### 3.2 Fundamental principles

Three rules guide every retry decision. First retry only transient errors. A wrong API key or a bad argument fails the same way every time. Second retry only idempotent actions unless you have protection. Reading a PNR status is safe to repeat. Sending an SMS or charging a card is not unless the API supports an idempotency key that makes repeats harmless. Third wait before retrying and wait longer each time with some randomness. When a service is overloaded thousands of clients retrying at once keep it down. Backoff with jitter spreads them out. Fallback comes after these rules: when attempts are used up or the error says the service is unavailable move to the next option.

![Error Handling covered earlier recognizing and responding to a failure generally compared with Retry and Fallback being specific concrete strategies for actually recovering from that failure](../images/retry-fallback/1785998758818-667150961.png)

*This comparison shows exactly how retry and fallback turn general error handling into concrete automatic recovery action.*

### 3.3 Important components

- An error classifier that sorts errors into transient and permanent.
- A retry policy per tool: max attempts and backoff and timeout per attempt.
- An idempotency check that blocks retries of unsafe actions or adds an idempotency key.
- A fallback chain per tool ending in a safe default.
- Events or logs for every attempt and every fallback.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent asks for a tool call and the runner starts attempt one with a timeout.
> - On success the result goes back to the agent.
> - On a permanent error the runner stops at once and returns the error so the agent or Error Handling can deal with it.
> - On a transient error the runner waits for the backoff delay or the Retry-After value from the server and tries again if attempts remain.
> - When attempts are used up the runner moves to the first fallback tool and repeats the same process.
> - If every option fails the runner returns a safe default and marks the result as degraded.

### 4.2 Internal processing

The runner wraps every tool call. A timeout turns a hanging call into a normal transient error. The error classifier reads the exception type or HTTP status. A 429 response often carries a Retry-After header and the runner should wait at least that long. The backoff delay for attempt n is usually a random value between zero and base times two to the power n capped at a maximum. This full jitter approach was popularised by an AWS Architecture Blog post on exponential backoff and jitter. The result returned to the agent says which tool served it and whether it was a fallback.

![A tool call fails due to a temporary transient issue the system automatically retrying the same call or falling back to an alternative tool checking if the retry or fallback successfully recovers from the original failure the overall task continuing successfully recovering from the individual failure if yes the failure persisting needing escalation or a final graceful fallback response if no](../images/retry-fallback/1785998760397-706603929.png)

*This flow is exactly the practical process behind automatically recovering from a temporary tool failure.*

### 4.3 Data flow

Retries also exist at other layers. The OpenAI and Anthropic Python SDKs retry certain connection errors and status codes such as 429 and 5xx by default with two retries and backoff. A gateway or service mesh may retry too. If your code also retries three times the layers multiply and one tool call can turn into many requests. Decide which layer owns retries for each dependency and turn the others down.

![Why retry and fallback matter for genuine real-world reliability including many real tool failures being temporary and genuinely recoverable on their own preventing one small transient hiccup from breaking an entire otherwise successful task and applying Error Handling covered earlier into concrete automatic recovery action](../images/retry-fallback/1785998762033-802529910.png)

*Recognizing these benefits together is exactly why retry and fallback fittingly close this module as the concrete recovery mechanism behind reliable tool orchestration.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production a tool runner or tool gateway sits between the agent and the tools. It holds a policy per tool and a circuit breaker per dependency and the fallback chains. When a dependency keeps failing the circuit breaker opens and calls go straight to the fallback without waiting on timeouts. All attempts are traced under the agent's run ID so you can see how much time went into retries.

![A tool call executing and encountering a failure a retry policy attempting the same call again up to a defined reasonable limit continued failure triggering a fallback to an alternative tool or safe default response the overall task proceeding despite the individual tool's original failure](../images/retry-fallback/1785998763554-747601363.png)

*This end-to-end view is exactly how retry and fallback keep an overall task resilient against individual tool failures.*

### 5.2 Component interaction

- The previous lesson Dynamic Tool Selection chose which tool to call. This lesson makes that call dependable.
- The next lesson Error Handling covers failures that remain after retries and fallbacks.
- Tool Retry and Tool Fallback in the Tool Usage Patterns module introduced these ideas for single tools.
- Retries and Timeouts in Module 6 Reliability & Observability look at retry budgets and timeouts across a whole system.

### 5.3 Scalability considerations

Under heavy load retries add traffic exactly when a service is struggling. Limit total attempts and use jitter and add a retry budget such as at most ten percent extra requests. Circuit breakers stop retries entirely during an outage. Without these limits a short slowdown can turn into a long outage.

### 5.4 Where it fits in production

Wrap every tool call that crosses a network in a retry and fallback policy. Read only tools get retries and a cache fallback. Write tools that are not idempotent get no automatic retry or get an idempotency key. User facing flows always end with a clear message instead of a stack trace.

---

## 6. Examples

### 6.1 Beginner example

A retry loop with exponential backoff and full jitter. It retries 503 and 429 and honours the Retry-After value. It does not retry 401 because a wrong key fails every time. A fixed random seed keeps the printed delays the same on every run.

```python
import random
import time


class ToolError(Exception):
    def __init__(self, status, retry_after=None):
        super().__init__(f"HTTP {status}")
        self.status = status
        self.retry_after = retry_after


RETRYABLE = {408, 429, 500, 502, 503, 504}


def backoff_delays(attempts, base=0.5, cap=8.0, seed=7):
    rng = random.Random(seed)
    return [round(rng.uniform(0, min(cap, base * 2 ** n)), 2) for n in range(attempts)]


def call_with_retry(tool, max_attempts=4):
    waits = backoff_delays(max_attempts - 1)
    for attempt in range(1, max_attempts + 1):
        try:
            result = tool(attempt)
            print(f"attempt {attempt}: ok -> {result}")
            return result
        except ToolError as error:
            if error.status not in RETRYABLE or attempt == max_attempts:
                print(f"attempt {attempt}: {error}, giving up")
                raise
            wait = error.retry_after or waits[attempt - 1]
            print(f"attempt {attempt}: {error}, waiting {wait} s")
            time.sleep(wait)


def flaky_weather(attempt):
    if attempt == 1:
        raise ToolError(503)
    if attempt == 2:
        raise ToolError(429, retry_after=2)
    return {"city": "Pune", "temp_c": 24}


def bad_key(attempt):
    raise ToolError(401)


call_with_retry(flaky_weather)
try:
    call_with_retry(bad_key)
except ToolError:
    print("401 is permanent so it was not retried")
```

Running the file prints this output.

```text
attempt 1: HTTP 503, waiting 0.16 s
attempt 2: HTTP 429, waiting 2 s
attempt 3: ok -> {'city': 'Pune', 'temp_c': 24}
attempt 1: HTTP 401, giving up
401 is permanent so it was not retried
```

### 6.2 Intermediate example

The same idea with LangChain runnables. with_retry retries only TimeoutError up to three attempts and with_fallbacks moves to a backup search when retries run out.

```python
from langchain_core.runnables import RunnableLambda

calls = {"primary": 0}


def primary_search(query):
    calls["primary"] += 1
    raise TimeoutError("search API timed out")


def backup_search(query):
    return f"backup index results for '{query}'"


search = (
    RunnableLambda(primary_search)
    .with_retry(
        retry_if_exception_type=(TimeoutError,),
        stop_after_attempt=3,
        exponential_jitter_params={"initial": 0.01, "max": 0.05},
    )
    .with_fallbacks([RunnableLambda(backup_search)])
)

print(search.invoke("hostel fee last date"))
print("primary attempts:", calls["primary"])
```

Running the file prints this output.

```text
backup index results for 'hostel fee last date'
primary attempts: 3
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Stripe's API supports an Idempotency-Key header on POST requests. If a client retries a payment request with the same key Stripe returns the result of the first request instead of charging again. Stripe's engineering blog on designing robust APIs with idempotency explains why retries without such keys are risky. Many Indian payment gateways offer similar reference IDs for the same reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below is a tool runner for a travel agent. Each tool has a policy with attempts and a timeout and backoff and fallbacks. Writes that are not idempotent are attempted once. Permanent errors stop immediately. Every attempt is recorded as an event.

```python
import asyncio
from dataclasses import dataclass, field
from typing import Awaitable, Callable


class Transient(Exception):
    pass


class Permanent(Exception):
    pass


@dataclass
class Policy:
    max_attempts: int = 3
    timeout_s: float = 0.3
    base_delay_s: float = 0.05
    idempotent: bool = True
    fallbacks: list[str] = field(default_factory=list)


class ToolRunner:
    def __init__(self, tools: dict[str, Callable[..., Awaitable]], policies: dict[str, Policy]):
        self.tools, self.policies, self.events = tools, policies, []

    async def attempt(self, name, args):
        policy = self.policies[name]
        attempts = policy.max_attempts if policy.idempotent else 1
        for n in range(1, attempts + 1):
            try:
                result = await asyncio.wait_for(self.tools[name](**args), policy.timeout_s)
                self.events.append(f"{name} attempt {n}: ok")
                return result
            except (Transient, TimeoutError) as error:
                self.events.append(f"{name} attempt {n}: {type(error).__name__}")
                if n < attempts:
                    await asyncio.sleep(policy.base_delay_s * 2 ** (n - 1))
        raise Transient(f"{name} failed after {attempts} attempt(s)")

    async def run(self, name, args):
        chain = [name] + self.policies[name].fallbacks
        for tool_name in chain:
            try:
                result = await self.attempt(tool_name, args)
                return {"tool": tool_name, "result": result, "fallback": tool_name != name}
            except Transient as error:
                self.events.append(str(error))
            except Permanent as error:
                self.events.append(f"{tool_name}: permanent error {error}, not retried")
                break
        return {"tool": None, "result": "Sorry, this lookup is unavailable right now.", "fallback": True}


state = {"irctc_calls": 0}


async def irctc_pnr(pnr):
    state["irctc_calls"] += 1
    await asyncio.sleep(1.0)
    return "CNF"


async def cached_pnr(pnr):
    return "WL 12 (cached 20 minutes ago)"


async def send_sms(pnr):
    raise Transient("SMS gateway busy")


async def lookup_user(pnr):
    raise Permanent("PNR format invalid")


runner = ToolRunner(
    {"irctc_pnr": irctc_pnr, "cached_pnr": cached_pnr, "send_sms": send_sms, "lookup_user": lookup_user},
    {
        "irctc_pnr": Policy(max_attempts=2, fallbacks=["cached_pnr"]),
        "cached_pnr": Policy(),
        "send_sms": Policy(idempotent=False),
        "lookup_user": Policy(),
    },
)


async def main():
    print(await runner.run("irctc_pnr", {"pnr": "4521367890"}))
    print(await runner.run("send_sms", {"pnr": "4521367890"}))
    print(await runner.run("lookup_user", {"pnr": "12"}))
    print("IRCTC calls made:", state["irctc_calls"])
    for event in runner.events:
        print(" ", event)


asyncio.run(main())
```

Running the file prints this output.

```text
{'tool': 'cached_pnr', 'result': 'WL 12 (cached 20 minutes ago)', 'fallback': True}
{'tool': None, 'result': 'Sorry, this lookup is unavailable right now.', 'fallback': True}
{'tool': None, 'result': 'Sorry, this lookup is unavailable right now.', 'fallback': True}
IRCTC calls made: 2
  irctc_pnr attempt 1: TimeoutError
  irctc_pnr attempt 2: TimeoutError
  irctc_pnr failed after 2 attempt(s)
  cached_pnr attempt 1: ok
  send_sms attempt 1: Transient
  send_sms failed after 1 attempt(s)
  lookup_user: permanent error PNR format invalid, not retried
```

### 7.2 Code explanation

- Policy holds the settings for one tool. irctc_pnr gets two attempts and a fallback to cached_pnr.
- attempt wraps each call in asyncio.wait_for so a slow API becomes a TimeoutError instead of hanging. irctc_pnr sleeps for one second so both attempts time out at 0.3 seconds.
- Waits double after each failure: 0.05 then 0.1 seconds. Real policies add jitter as in the first example.
- send_sms is marked idempotent=False so it is tried once. Retrying it could send the same SMS twice.
- lookup_user raises Permanent. The runner logs it and stops without retrying or falling back because the input is wrong.
- Every path ends in a result dictionary that says which tool served it and whether it was a fallback so the agent can tell the user when data is cached.

### 7.3 Best coding practices

- Classify errors and retry only transient ones.
- Use exponential backoff with jitter and respect Retry-After.
- Set a timeout on every attempt.
- Never retry non idempotent actions without an idempotency key.
- Make sure only one layer retries each dependency.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tenacity: a Python library for retry decorators with stop and wait and retry conditions.
- LangChain runnables: with_retry and with_fallbacks on any chain or tool.
- LangGraph: RetryPolicy on a node with max_attempts and backoff_factor and retry_on.
- Provider SDKs: openai and anthropic clients have a max_retries setting that defaults to 2.
- pybreaker and similar libraries: circuit breakers that skip a failing dependency for a cool down period.

### 8.2 Frameworks

LangGraph in Module 8 attaches a RetryPolicy to individual nodes so a tool node can retry without retrying the whole graph. Fallbacks are usually built as a conditional edge to a backup node. Fallback Strategies in the AI Safety & Evaluation category later in the course apply the same thinking to model answers.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show each attempt as a separate span. They make it easy to see when most of a run's time went into retries.

### 8.4 When to use each

Use a retry alone for short glitches on a healthy service. Add a fallback when the service can be down for longer or when a cached or simpler answer is acceptable. Use a circuit breaker when many requests depend on the same service. Use an idempotency key whenever a write must be retried.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Short glitches no longer fail whole tasks.
- Outages of one tool lead to a degraded answer instead of an error.
- Clear policies per tool make behaviour predictable and testable.

### 9.2 Drawbacks

- Retries add latency to failing calls.
- Careless retries can overload a struggling service or repeat side effects.
- Fallback answers may be stale or less accurate.
- Retries at several layers can multiply without anyone noticing.

### 9.3 Trade-offs

Retry and fallback trade some extra latency and some answer quality during failures for much higher task success. The trade only works with limits: capped attempts and backoff and idempotency checks.

### 9.4 Common mistakes

- Retrying every exception including 400 and 401 errors.
- Retrying immediately with no backoff.
- Retrying a payment or SMS or email without an idempotency key.
- Stacking SDK retries and framework retries and your own retries.
- Falling back silently so users get stale data without knowing it.

---

## 10. Best Practices

### 10.1 Industry standards

The AWS Builders' Library and the Google SRE book both describe the same core practices: retry with capped exponential backoff and jitter and limit retries with budgets and use timeouts on every remote call.

### 10.2 Optimization techniques

Tune attempts per tool. A cheap read only search can take three attempts. A slow report API may get one attempt and a quick fallback. Prefer a fast fallback over a long chain of retries when the user is waiting.

### 10.3 Performance recommendations

Keep the total time budget in mind. If the agent must answer within ten seconds then three attempts of five seconds each cannot fit. Set per attempt timeouts that add up to less than the overall deadline.

---

## 11. Real Company Usage

### 11.1 AWS

The AWS Architecture Blog post Exponential Backoff And Jitter showed with simulations that adding jitter greatly reduces the total work clients do during contention. AWS SDKs use backoff with jitter for their built in retries.

### 11.2 Stripe

Stripe supports idempotency keys on POST requests so clients can retry safely after a network error without creating a second charge.

### 11.3 OpenAI and Anthropic SDKs

The official Python SDKs from OpenAI and Anthropic retry connection errors and some status codes such as 429 and 5xx automatically. Both default to two retries and let you change this with max_retries.

### 11.4 Google SRE

The Google Site Reliability Engineering book discusses retry amplification and recommends retry budgets and backoff so that retries do not make overload worse.

### 11.5 LangGraph

LangGraph lets you attach a RetryPolicy to a node. The policy sets max attempts and backoff and which exceptions to retry for that node only.

### 11.6 tenacity

tenacity is a widely used open source Python library for retries. Decorators such as stop_after_attempt and wait_exponential and retry_if_exception_type express a full retry policy in a few lines.

### 11.7 Production architecture

A typical production setup has a tool runner with a policy per tool and a circuit breaker per dependency and fallback chains ending in safe defaults. One layer owns retries for each dependency. Every attempt is traced and dashboards show retry and fallback rates per tool.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a retry and fallback layer for a college assistant that calls a results API and a timetable API and an email tool.

### 12.2 Step-by-step implementation

1. Write fake versions of the three tools that fail with timeouts or 503 or 401 based on a setting.
2. Write an error classifier and a retry loop with exponential backoff and jitter.
3. Give the results API a fallback to a cached copy and mark cached answers in the output.
4. Mark the email tool as not idempotent and add an idempotency key so a retry cannot send two emails.
5. Write tests for transient failures and permanent failures and a full outage.

### 12.3 Production-ready approach

For production move policies into configuration and add circuit breakers and per attempt timeouts within the overall deadline. Check which layer already retries. Trace every attempt and alert when the retry or fallback rate of any tool rises.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is retrying a permanent error such as a wrong API key so every request waits through all attempts before failing. Another is a duplicate side effect: a retried write that actually succeeded the first time but whose response was lost.

### 13.2 Debugging techniques

Look at the attempt events for a slow run. Many attempts on one tool point to a wrong error classification or an outage. For duplicates search the logs for the same request with two successful writes and add an idempotency key.

### 13.3 Monitoring

Track attempts per call and the retry rate and the fallback rate and the circuit breaker state per tool. A rising retry rate is often the first sign of trouble in a dependency.

### 13.4 Logging

Log each attempt with run ID and tool name and attempt number and error type and wait time. Log fallbacks with the option that served the request.

### 13.5 Security

Retries resend the same data so make sure logs do not record secrets on every attempt. Do not let a fallback tool bypass permission checks that the primary tool enforced. A cached fallback must never return another user's data.

### 13.6 Cost optimization

Every retry of a paid API or model call costs money. Cap attempts and prefer cheap fallbacks such as a cache. Circuit breakers save cost during outages by not paying for calls that will fail.

---

## 14. Summary

### 14.1 Key takeaways

- Retry transient errors with capped exponential backoff and jitter.
- Do not retry permanent errors or non idempotent actions without a key.
- Fall back to another tool or a cache or a safe default when retries cannot help.
- Let one layer own retries for each dependency.

### 14.2 Important points to remember

- Set a timeout on every attempt within the overall deadline.
- Mark fallback answers so users and agents know they are degraded.
- Log every attempt and every fallback.
- The next lesson covers Error Handling: dealing with failures that remain after retry and fallback.

### 14.3 Quick revision

Retry and fallback make tool calls dependable: retry transient errors with backoff and jitter and switch to alternatives when retries cannot help. Idempotency and limits keep them safe. The next lesson covers Error Handling: what the agent and the user should see when a tool still fails.

