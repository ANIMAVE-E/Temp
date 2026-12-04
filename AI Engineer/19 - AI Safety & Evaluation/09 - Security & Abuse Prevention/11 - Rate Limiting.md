# Rate Limiting

*AI Engineer › AI Safety & Evaluation › Security & Abuse Prevention* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rate-limiting

The previous lesson covered API keys and how each key belongs to a project. Providers use that project to decide how much traffic you may send. This lesson covers rate limiting which is the cap on how many requests and tokens you can send to an LLM API per minute.

![Incoming requests capped at a maximum rate protecting the system from overload](../images/rate-limiting/1785845494822-914315443.png)

*This is exactly what rate limiting does: it caps request volume to protect the system from being overwhelmed.*

---

## 1. Introduction

### 1.1 What is it?

Rate limiting is a cap on how fast you can use an API. LLM providers limit two things. The number of requests in a time window such as requests per minute (RPM). And the number of tokens in a time window such as tokens per minute (TPM). Some also limit requests per day (RPD).

When you go over any one of these limits the provider's gateway rejects the request with HTTP status 429 Too Many Requests. The model never runs and you are not billed for that call.

### 1.2 Why does it exist?

GPU capacity is shared by every customer of the provider. Without limits one runaway script could fill the queues and slow down everyone else. Limits also protect new accounts from surprise bills and slow down abuse from stolen keys. That is why new accounts start with low limits that grow as you spend more.

### 1.3 Why should you learn it?

429 errors are the most common production error with LLM APIs. Any batch job or busy chatbot will hit them sooner or later. If your code does not handle them it crashes or retries in a tight loop that makes the problem worse. Knowing how limits are counted lets you design jobs that stay under them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An ATM lets you withdraw only a fixed amount per transaction and per day. It is not saying you have no money. It is pacing how fast you can take it out. LLM rate limits work the same way. Your account may have plenty of credit but you can only spend it at a certain speed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Hyderabad needed to classify fifty thousand support tickets overnight. They started a loop that sent requests as fast as possible. After a few seconds almost every call returned 429. The loop retried immediately which kept them over the limit and the job failed. Pacing the requests and retrying with backoff finished the same job in a few hours.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Rate limits are part of the contract with every LLM provider. You cannot remove them but you can plan around them. The ceiling of any LLM feature in production is set by these limits as much as by your own servers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| RPM | Requests per minute. How many API calls you may start in one minute |
| TPM | Tokens per minute. Input plus output tokens you may use in one minute. Anthropic splits this into input tokens (ITPM) and output tokens (OTPM) |
| RPD | Requests per day. Common on free tiers |
| 429 Too Many Requests | The HTTP status returned when a limit is exceeded |
| retry-after | A response header that tells you how many seconds to wait before trying again |
| Usage tier | A level your account moves up through as you spend more. Higher tiers get higher limits |
| Token bucket | An algorithm where capacity refills continuously so short bursts are allowed but the average rate is capped |

### 3.2 Fundamental principles

For every request the gateway checks your remaining budget. If you are under every limit the request goes ahead. If you are over any one of them it is rejected with 429.

![An incoming request checking if under the rate limit processing request if yes rejecting with too many requests response if no](../images/rate-limiting/1785798112899-500222448.png)

*This threshold check is exactly the basic mechanism behind every rate limiting system capping requests once a defined limit is reached.*

Whichever limit you reach first decides your real throughput. Short prompts usually hit RPM first. Long prompts such as RAG requests with large context usually hit TPM first.

### 3.3 Important components

- The limit values for your account which you can see on the provider's limits page.
- The scope the limit applies to. OpenAI sets limits per organisation and project and model. Anthropic sets them per organisation and workspace and model.
- Rate limit headers on each response showing what is left.
- Your client side retry and pacing logic.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Your request arrives at the provider gateway.
> - The gateway estimates its token cost from the input size and your max output tokens setting.
> - It checks your remaining requests and tokens for that model.
> - If both are available the request runs and the budget is reduced.
> - If not it returns 429 with headers that say when capacity comes back.
> - Your client waits and retries.

### 4.2 Internal processing

Limits are counted per scope and per model. A burst of calls to one model does not use up the limit of another model. Separate projects or workspaces can also get separate limits.

![Rate limit scope such as per organisation per project per API key or per model](../images/rate-limiting/1785798114461-412006710.png)

*Choosing the right scope depends on the specific application and multiple scopes are often combined for layered protection.*

The token estimate includes your max output tokens setting. OpenAI and Anthropic both reserve output tokens up front based on that value. Setting max tokens to 8000 when answers are 300 tokens long can make you hit TPM much earlier than you expect.

### 4.3 Data flow

Every response carries headers that report your budget. OpenAI sends x-ratelimit-limit-requests and x-ratelimit-remaining-requests and x-ratelimit-remaining-tokens and x-ratelimit-reset-tokens. Anthropic sends anthropic-ratelimit-requests-remaining and anthropic-ratelimit-input-tokens-remaining and similar. A 429 response usually includes retry-after.

![No rate limiting meaning one user can degrade service for everyone and rate limiting applied meaning fair access preserved across all users](../images/rate-limiting/1785798115945-272824845.png)

*This fairness protection is exactly the practical value rate limiting provides for any shared production system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Providers do not reset your budget only at the start of each minute. Anthropic documents that it uses a token bucket where capacity refills continuously. This allows short bursts but caps the average rate. A sliding window gives a similar smooth effect.

![Token bucket or sliding window being common algorithms for implementing rate limits smoothly](../images/rate-limiting/1785798117441-280046394.png)

*These well-established algorithms are exactly what production systems use to implement rate limiting in a smooth predictable fair way.*

### 5.2 Component interaction

- The previous lesson API Keys explained that each key belongs to a project and limits are applied at that level.
- The next lesson Quotas covers spending caps and monthly budgets which are a different kind of limit from per minute rates.
- Retry Mechanisms and Retry Policies later in this course go deeper into backoff and resilient clients.

### 5.3 Scalability considerations

When one process is not enough you may run many workers. They all share the same provider limit so adding workers past the limit only creates more 429 errors. Large jobs should use a shared pacing mechanism such as a Redis based limiter or a queue with a fixed number of workers. For jobs that do not need an answer within seconds use the provider's Batch API which has its own much larger limits and costs less.

### 5.4 Where it fits in production

In production rate limiting appears twice. Providers limit you. And your own API should limit your users so that one heavy user cannot use up your whole provider budget and lock out everyone else.

---

## 6. Examples

### 6.1 Beginner example

The official SDKs already retry 429 errors twice by default with exponential backoff. You can raise that and catch the error when retries run out. This needs a real key so no output is shown.

```python
from openai import OpenAI, RateLimitError

client = OpenAI(max_retries=5, timeout=60)

try:
    response = client.responses.create(model="gpt-5-mini", input="Write a haiku about monsoon")
    print(response.output_text)
except RateLimitError as error:
    print("still rate limited after retries")
    print("retry-after:", error.response.headers.get("retry-after"))
    print("request id:", error.request_id)
```

RateLimitError is raised only after all five retries fail. Its response headers tell you how long to wait and the request ID helps if you contact support.

### 6.2 Intermediate example

Before starting a big job work out which limit you will hit first. This script counts tokens with tiktoken and compares the TPM and RPM ceilings.

```python
import tiktoken

encoding = tiktoken.get_encoding("o200k_base")

prompt = "Summarise this customer review in two lines: " + "The delivery was late but the product quality is great. " * 40
max_output_tokens = 300
tokens_per_minute = 30_000
requests_per_minute = 500

input_tokens = len(encoding.encode(prompt))
tokens_per_request = input_tokens + max_output_tokens
by_tokens = tokens_per_minute // tokens_per_request

print("input tokens per request:", input_tokens)
print("budgeted tokens per request:", tokens_per_request)
print("requests per minute allowed by TPM:", by_tokens)
print("requests per minute allowed by RPM:", requests_per_minute)
print("real ceiling:", min(by_tokens, requests_per_minute))
```

Output:

```text
input tokens per request: 451
budgeted tokens per request: 751
requests per minute allowed by TPM: 39
requests per minute allowed by RPM: 500
real ceiling: 39
```

RPM allows 500 requests but TPM allows only 39 of these longer requests per minute. To go faster this job needs a higher tier or a smaller max output or a shorter prompt. The real limits for your account are on the provider's limits page.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI customer support product sends live chat traffic through the normal API and moves overnight jobs such as tagging and summaries to the Batch API. Live traffic is paced by a shared limiter so it stays under about eighty percent of the provider limit. That leaves room for spikes and avoids 429 errors during busy hours.

---

## 7. Code Implementation

### 7.1 Complete implementation

This simulation shows how a client should react to 429. The fake provider allows three requests per minute. The client waits for retry-after when the provider sends it and falls back to exponential backoff with jitter when it does not. Time is simulated so it runs instantly.

```python
import random


class FakeProvider:
    def __init__(self, requests_per_minute, sends_retry_after):
        self.limit = requests_per_minute
        self.sends_retry_after = sends_retry_after
        self.calls = []

    def create(self, now):
        self.calls = [t for t in self.calls if now - t < 60]
        if len(self.calls) >= self.limit:
            retry_after = 60 - (now - self.calls[0])
            return 429, retry_after if self.sends_retry_after else None
        self.calls.append(now)
        return 200, None


def call_with_backoff(provider, now, max_retries=6, base_delay=2.0):
    for attempt in range(max_retries + 1):
        status, retry_after = provider.create(now)
        if status == 200:
            return now, attempt
        if retry_after is not None:
            wait = retry_after
        else:
            wait = base_delay * 2 ** attempt
        now += wait + random.uniform(0, 1)
    raise RuntimeError("gave up after retries")


def run(sends_retry_after):
    random.seed(7)
    provider = FakeProvider(requests_per_minute=3, sends_retry_after=sends_retry_after)
    clock = 0.0
    for job in range(1, 6):
        clock, retries = call_with_backoff(provider, clock)
        print(f"  job {job} done at t={clock:5.1f}s after {retries} retries")
        clock += 1


if __name__ == "__main__":
    print("Provider sends retry-after:")
    run(sends_retry_after=True)
    print("No retry-after so exponential backoff:")
    run(sends_retry_after=False)
```

Output:

```text
Provider sends retry-after:
  job 1 done at t=  0.0s after 0 retries
  job 2 done at t=  1.0s after 0 retries
  job 3 done at t=  2.0s after 0 retries
  job 4 done at t= 60.3s after 1 retries
  job 5 done at t= 61.3s after 0 retries
No retry-after so exponential backoff:
  job 1 done at t=  0.0s after 0 retries
  job 2 done at t=  1.0s after 0 retries
  job 3 done at t=  2.0s after 0 retries
  job 4 done at t= 66.7s after 5 retries
  job 5 done at t= 67.7s after 0 retries
```

### 7.2 Code explanation

- FakeProvider keeps the times of recent calls and returns 429 once three calls fall inside the last sixty seconds.
- call_with_backoff uses retry-after when present. Otherwise it waits 2 then 4 then 8 seconds and so on.
- random.uniform adds jitter so many clients that failed together do not all retry at the same moment.
- With retry-after job 4 succeeds after one wait at about 60 seconds. With blind backoff it needs five retries and finishes later at 66.7 seconds. Honouring retry-after is both faster and kinder to the provider.

### 7.3 Best coding practices

- Always retry 429 with backoff and jitter. Never retry in a tight loop.
- Honour retry-after when the provider sends it.
- Cap the number of retries and surface a clear error when they run out.
- Set max output tokens close to what you actually need.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai and anthropic SDKs have built in retries controlled by max_retries.
- tenacity adds flexible retry and backoff decorators for any Python call.
- tiktoken counts OpenAI tokens so you can estimate TPM usage before sending.
- Redis is often used to share one rate limit budget across many workers.

### 8.2 Frameworks

LLM gateways such as LiteLLM Proxy can spread traffic across several deployments or providers and enforce your own per team limits. Web frameworks have middleware such as slowapi for FastAPI to rate limit your own users.

### 8.3 Tools

Provider dashboards show your current limits and usage tier. Load testing tools such as Locust help you find where your app starts seeing 429 errors before real users do.

### 8.4 When to use each

Use SDK retries for small apps. Add a shared limiter when several workers call the same model. Use the Batch API for large offline jobs. Use a gateway when many teams or providers are involved.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Limits keep shared GPU capacity fair and responsive for all customers.
- Low starting limits protect you from huge bills caused by bugs or stolen keys.
- Rate limit headers let a well built client pace itself precisely.

### 9.2 Drawbacks

- Low tier limits can block a launch or a demo with real traffic.
- Limits differ by provider and model and tier so planning takes effort.
- Retries add latency for the user who hits the limit.

### 9.3 Trade-offs

You can trade speed for reliability by pacing requests below the limit. You can trade latency for throughput by moving work to the Batch API. Or you can trade money for capacity by moving to a higher tier or provisioned throughput.

### 9.4 Common mistakes

- Retrying immediately in a loop which keeps you over the limit.
- Adding more workers to go faster when the provider limit is the bottleneck.
- Setting a very large max tokens value that reserves TPM you never use.
- Treating 429 as a permanent failure instead of a signal to slow down.
- Confusing a rate limit 429 with a quota or billing problem. Check the error message to tell them apart.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is exponential backoff with jitter plus respect for retry-after. Teams track usage against limits and keep a safety margin. Most also apply their own per user rate limits in front of the LLM.

### 10.2 Optimization techniques

Send fewer and smaller requests. Cache repeated answers. Trim long prompts and use prompt caching where the provider supports it. Group small tasks into one request when the task allows it. Move non urgent work to the Batch API.

### 10.3 Performance recommendations

Read the remaining requests and tokens headers and slow down before you hit zero. Stopping at about eighty percent of the limit is smoother than reacting to 429 errors after the fact.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API applies RPM and TPM and RPD limits per project. The free tier has much lower limits than paid tiers and limits rise as your billing history grows.

### 11.2 OpenAI

OpenAI measures RPM and RPD and TPM and TPD and images per minute. Limits apply per organisation and project and model. Accounts move through usage tiers as they spend more. Responses carry x-ratelimit headers.

### 11.3 Meta

When you call open Llama models through a host such as Groq or Together AI the host sets its own RPM and TPM limits and returns 429 in the same way.

### 11.4 Anthropic

The Claude API limits RPM and input tokens per minute and output tokens per minute for each model class. Anthropic documents a token bucket algorithm and returns retry-after on 429 responses. Accounts move up usage tiers with spend.

### 11.5 Amazon

Amazon Bedrock sets per model quotas on requests and tokens per minute for each AWS account and region. You can request increases through Service Quotas or buy provisioned throughput for guaranteed capacity.

### 11.6 Microsoft

Azure OpenAI assigns a TPM quota per deployment and derives an RPM limit from it. Provisioned Throughput Units offer reserved capacity for steady high traffic.

### 11.7 Production architecture

A typical production setup has per user limits on its own API. A shared limiter keeps provider traffic under a safe fraction of RPM and TPM. Clients retry with backoff and jitter. Large offline work goes to a batch queue and dashboards track 429 rates per model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a script that classifies a list of support tickets with an LLM while staying under a chosen RPM and TPM.

### 12.2 Step-by-step implementation

1. Write the classify function with a small max output tokens value.
2. Count tokens for a sample ticket with tiktoken and work out your TPM ceiling as in section 6.2.
3. Add a client side limiter that allows only that many requests per minute.
4. Wrap each call in retry with exponential backoff and jitter that honours retry-after.
5. Log the remaining requests and tokens headers and the number of 429 errors and tune the pace until 429 errors are rare.

### 12.3 Production-ready approach

A production ready version shares the limiter across workers through Redis and stores progress so a crash can resume. It sends very large backlogs through the Batch API and alerts when the 429 rate rises above a threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a retry loop with no delay or no maximum. It turns a short limit hit into a long outage and can flood your logs. Another is several services sharing one project without knowing it so one batch job causes 429 errors in the live chatbot.

### 13.2 Debugging techniques

Read the 429 error message. It tells you which limit was hit such as requests or input tokens or output tokens and for which model. Compare it with the limits page and the rate limit headers from recent successful calls.

### 13.3 Monitoring

Track 429 count and retry count and the remaining tokens header per model. Rising retries are an early warning before users see failures.

### 13.4 Logging

Log the status code and which limit was hit and the retry-after value and the request ID for every 429. Do not log full prompts in these lines.

### 13.5 Security

Low limits on a key reduce the damage if it leaks. Also apply your own per user rate limits so a single abusive user cannot drain your provider budget or lock out other users.

### 13.6 Cost optimization

Staying under the limit avoids wasted retries and timeouts. Moving offline work to the Batch API lowers cost and frees live capacity at the same time.

---

## 14. Summary

### 14.1 Key takeaways

- LLM providers limit requests and tokens per minute and sometimes per day.
- Going over any limit returns 429 and the request is not processed.
- Your max output tokens setting counts toward the token limit when the request is checked.
- Retry with exponential backoff and jitter and honour retry-after.

### 14.2 Important points to remember

- Whichever limit you hit first sets your real throughput.
- More workers do not help once you are at the provider limit.
- Use the Batch API for big offline jobs.
- The next lesson covers quotas which cap total usage and spending rather than speed.

### 14.3 Quick revision

Rate limits cap how fast you can call an LLM API in requests and tokens per minute. Exceeding them returns 429. Pace requests and keep max tokens realistic and retry with backoff and jitter. The next lesson covers quotas which limit how much you can use in total.

