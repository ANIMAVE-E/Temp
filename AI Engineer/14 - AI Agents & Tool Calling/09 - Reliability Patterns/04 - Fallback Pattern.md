# Fallback Pattern

*AI Engineer › AI Agents & Tool Calling › Reliability Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/fallback-pattern

The previous lesson covered the retry pattern. It tries the same operation again because many failures are short glitches. This lesson covers the fallback pattern. It handles the case where trying again will not help: the primary route is down or broken. So the agent switches to a different route that can still finish the task.

![A primary approach that keeps failing switched by the fallback pattern to an alternative approach resulting in the task still completing through the alternative path](../images/fallback-pattern/1785918404657-678096745.png)

*This is exactly what the fallback pattern does: switching to a genuinely alternative approach so the task still completes despite the primary one failing.*

---

## 1. Introduction

### 1.1 What is it?

The fallback pattern defines an ordered list of ways to complete one task. The agent tries the primary option first. When that option fails in a way that retrying cannot fix it moves to the next option on the list. Each option is a real alternative: a different model provider or a smaller model or a cached answer or a simpler rule based response.

### 1.2 Why does it exist?

Retries assume the failure is temporary. Many failures are not. A model provider can have an outage that lasts an hour. An API key can hit its monthly quota. A search index can be down for maintenance. Retrying in these cases only adds waiting time before the same error. A fallback accepts that the primary option is gone for now and keeps the feature alive another way.

### 1.3 Why should you learn it?

Agents depend on many outside services: model APIs and vector stores and search tools and business APIs. Any one of them can fail. Fallbacks decide whether a user sees a slightly weaker answer or a blank error screen. This lesson builds on the retry pattern from the previous lesson and on tool fallback from the Tool Usage Patterns module. Here the same idea is applied to every critical part of an agent and not only to tool calls.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Mumbai office worker who takes the local train every day. When the trains stop because of heavy rain the worker does not stand on the platform for three hours. They take an auto to the metro or book a cab. The trip is slower and costs more but they still reach office. The fallback pattern gives an agent the same habit: when the main route is closed take the next best route.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant for an online store used one model provider. During a provider outage every chat returned an error for close to an hour and the support queue overflowed. The team added a second provider as a fallback and a cached FAQ answer as a last resort. In the next outage most chats were still answered by the second provider. The answers were a little shorter but customers were not left waiting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The retry pattern from the previous lesson keeps trying the same approach. That is the right move for a short glitch and the wrong move for an outage. The fallback pattern adds the missing decision: when to stop retrying and which alternative to use next. Without it a reliable agent still depends fully on its weakest provider.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Primary option | The preferred way of completing the task such as the best model or the live data source |
| Fallback option | A different way of completing the same task that is used only when an earlier option fails |
| Fallback chain | The ordered list of options tried one after another until one succeeds |
| Fallback trigger | The kinds of failure that move the agent to the next option such as an outage or a quota error or a timeout |
| Graceful degradation | Serving a reduced but still useful result instead of failing completely |
| Circuit breaker | A switch that stops calling a failing option for a cool down period and goes straight to the fallback |

### 3.2 Fundamental principles

Retry and fallback answer different questions. Retry asks: will the same call work if I try again soon? Fallback asks: is there another way to get a useful answer? A good design uses both in order. First retry the primary option a few times for short glitches. Then fall back when retries are used up or when the error clearly says the option is unavailable. Some errors should trigger neither. A bad request or a prompt that is too long will fail on every provider so the agent should fix the input or report the error instead.

![Retry only covered previously keeping trying the same approach again compared with the fallback pattern switching to a genuinely different approach entirely](../images/fallback-pattern/1785918407706-816660683.png)

*This comparison shows exactly what the fallback pattern adds beyond retry: a genuinely different path forward not just another attempt at the same one.*

### 3.3 Important components

- A primary option: the best quality path that serves almost all traffic.
- One or more fallback options ordered from best to most basic.
- Clear fallback triggers: which exceptions or status codes move to the next option and which ones should be raised.
- A final safe answer such as a cached reply or a polite message so the chain always ends with something the user can read.
- Logging and metrics that record which option served each request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent calls the primary option (usually wrapped in a short retry).
> - If the call succeeds the answer is returned and nothing else runs.
> - If it fails the agent checks the error. A fallback trigger such as an outage or a quota error moves it on. A request error such as bad input is raised instead.
> - The agent calls the next option in the chain and checks its answer the same way.
> - The first good answer is returned along with which option served it. If every option fails the agent returns a clear error or a safe default.

### 4.2 Internal processing

Inside the agent the fallback logic is a loop over the chain. Each option is called in turn inside a try block. The except clause only catches the fallback triggers so programming bugs and bad requests are not hidden. The loop also checks the answer itself: an empty reply or a reply that fails validation can count as a failure too. The result carries a served_by field so later steps and dashboards know whether the answer came from the primary option or a fallback.

![Primary approach failing or being exhausted after retries system recognizing it is time to switch approaches alternative fallback approach being attempted task completing through the fallback path instead](../images/fallback-pattern/1785918411038-552477472.png)

*This flow is exactly the practical process behind still completing a task despite the primary approach genuinely failing.*

### 4.3 Data flow

Common fallback chains in AI systems look like this. For answers: large model then smaller or cheaper model then cached answer. For retrieval: vector search then keyword search then a fixed help article. For personalisation: personalised suggestions then popular items for everyone. For tools: live API then a cached copy of the last good response. Each step down is less capable but still useful.

![Examples of fallback approaches including a simpler model used if a more advanced one fails a cached answer used if live retrieval fails and a generic response used if personalization fails](../images/fallback-pattern/1785918414139-291370403.png)

*Recognizing these examples together is exactly what a developer needs to see how broadly the fallback pattern applies.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the fallback logic usually sits in one shared place such as an LLM gateway or a model router. Agent code asks the gateway for a completion. The gateway holds the ordered list of providers and their health. A circuit breaker marks a provider as open after repeated failures so new requests skip it for a few minutes instead of waiting on timeouts. Every response is tagged with the provider that served it and those tags feed dashboards and alerts.

![A system needing to complete a task despite a primary approach failing primary approach exhausted or recognized as unavailable fallback approach attempted as a genuine alternative task completing successfully through whichever approach actually worked](../images/fallback-pattern/1785918416220-147034035.png)

*This end-to-end view is exactly how the fallback pattern fits into a real system needing to complete a task despite a primary approach failing.*

### 5.2 Component interaction

- The previous lesson covered the retry pattern. Retries run first for short glitches and the fallback takes over when retries cannot help.
- The next lesson covers error recovery. It cleans up the system state when even the fallbacks fail part way through a task.
- Tool fallback in the Tool Usage Patterns module applied this idea to one tool call. This lesson applies it to models and retrieval and whole features.
- LiteLLM in the Frameworks & Tools module of Prompting & APIs is a ready made router that supports provider fallbacks.

### 5.3 Scalability considerations

A fallback option must be able to carry the load when it is needed. If the primary provider serves all traffic and fails at peak time the secondary provider suddenly receives all of it. Check its rate limits and quotas ahead of time. Keep the fallback warm with a small share of real traffic or regular test calls so you know it works at the volume you expect.

### 5.4 Where it fits in production

Use fallbacks for user facing paths where a weaker answer is better than no answer: chat replies and search and recommendations and summaries. Be careful where a weaker answer is risky. A payment or medical or legal step may be better off stopping with a clear error than quietly using a less capable model.

---

## 6. Examples

### 6.1 Beginner example

A stock price tool that falls back to a cached price when the live service times out. The cache is only used if the saved price is less than 15 minutes old. Older data is treated as no data.

```python
import time

CACHE = {}
CACHE_MAX_AGE_SECONDS = 15 * 60


def live_price_lookup(symbol, healthy):
    if not healthy:
        raise TimeoutError("price service did not reply in 2 seconds")
    return {"TCS": 4120.5, "INFY": 1890.0}[symbol]


def get_price(symbol, healthy=True):
    try:
        price = live_price_lookup(symbol, healthy)
        CACHE[symbol] = (price, time.time())
        return {"price": price, "source": "live"}
    except TimeoutError as error:
        cached = CACHE.get(symbol)
        if cached and time.time() - cached[1] < CACHE_MAX_AGE_SECONDS:
            return {"price": cached[0], "source": "cache", "reason": str(error)}
        return {"price": None, "source": "none", "reason": str(error)}


print(get_price("TCS"))
print(get_price("TCS", healthy=False))
print(get_price("INFY", healthy=False))
```

Running the file prints this output.

```text
{'price': 4120.5, 'source': 'live'}
{'price': 4120.5, 'source': 'cache', 'reason': 'price service did not reply in 2 seconds'}
{'price': None, 'source': 'none', 'reason': 'price service did not reply in 2 seconds'}
```

### 6.2 Intermediate example

A chain built with LangChain runnables. The primary model raises an outage error so the chain moves to the secondary model. A canned reply is the last resort. Only the ProviderDown error triggers a fallback.

```python
from langchain_core.runnables import RunnableLambda


class ProviderDown(Exception):
    pass


def primary_model(question):
    raise ProviderDown("primary provider returned 503 for 10 minutes")


def secondary_model(question):
    return f"[secondary model] Short answer to: {question}"


def canned_reply(question):
    return "Our assistant is busy right now. Please try again in a few minutes."


answer_chain = RunnableLambda(primary_model).with_fallbacks(
    [RunnableLambda(secondary_model), RunnableLambda(canned_reply)],
    exceptions_to_handle=(ProviderDown,),
)

print(answer_chain.invoke("What is the refund window for my order?"))
```

Running the file prints this output.

```text
[secondary model] Short answer to: What is the refund window for my order?
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many teams put an LLM gateway such as LiteLLM or OpenRouter in front of their model calls. Both support an ordered list of fallback models. If the first provider returns an error or rate limit the request is sent to the next model on the list and the response says which model actually answered. The application code does not change when a provider has an outage.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below builds a small fallback chain for a support agent. It separates fallback triggers from request errors. It treats an empty answer as a failure. It logs every switch and returns which option served the answer and at what quality.

```python
import logging
import sys
from dataclasses import dataclass
from typing import Callable

logging.basicConfig(stream=sys.stdout, level=logging.INFO, format="%(levelname)s %(message)s")
log = logging.getLogger("fallback")


class TransientError(Exception):
    pass


class ProviderUnavailable(Exception):
    pass


class BadRequest(Exception):
    pass


FALLBACK_ON = (TransientError, ProviderUnavailable)


@dataclass
class Option:
    name: str
    run: Callable[[str], str]
    quality: str


def run_with_fallbacks(prompt, options):
    errors = []
    for option in options:
        try:
            answer = option.run(prompt)
        except FALLBACK_ON as error:
            log.warning("%s failed with %s: %s", option.name, type(error).__name__, error)
            errors.append(f"{option.name}: {error}")
            continue
        if not answer.strip():
            log.warning("%s returned an empty answer", option.name)
            errors.append(f"{option.name}: empty answer")
            continue
        if option is not options[0]:
            log.info("served by fallback %s", option.name)
        return {"answer": answer, "served_by": option.name, "quality": option.quality, "errors": errors}
    raise RuntimeError("every option failed: " + " | ".join(errors))


def primary_large_model(prompt):
    raise ProviderUnavailable("HTTP 503 from provider A")


def secondary_small_model(prompt):
    return f"Order 4412 ships in 2 days. (answer to: {prompt})"


def cached_faq(prompt):
    return "Most orders ship within 3 to 5 working days."


def broken_request(prompt):
    raise BadRequest("prompt is longer than the context window")


options = [
    Option("provider-a-large", primary_large_model, "full"),
    Option("provider-b-small", secondary_small_model, "reduced"),
    Option("faq-cache", cached_faq, "generic"),
]
print(run_with_fallbacks("When will order 4412 ship?", options))

try:
    run_with_fallbacks("very long prompt", [Option("provider-a-large", broken_request, "full")] + options[1:])
except BadRequest as error:
    print("Not a fallback case, fix the request:", error)
```

Running the file prints this output.

```text
WARNING provider-a-large failed with ProviderUnavailable: HTTP 503 from provider A
INFO served by fallback provider-b-small
{'answer': 'Order 4412 ships in 2 days. (answer to: When will order 4412 ship?)', 'served_by': 'provider-b-small', 'quality': 'reduced', 'errors': ['provider-a-large: HTTP 503 from provider A']}
Not a fallback case, fix the request: prompt is longer than the context window
```

### 7.2 Code explanation

- TransientError and ProviderUnavailable are the fallback triggers. BadRequest is not in FALLBACK_ON so it is raised straight away. A bad prompt fails on every provider and should not burn through the whole chain.
- Option groups a name and a callable and a quality label. The quality label lets the caller show a note such as a shorter answer than usual.
- run_with_fallbacks walks the chain in order. It treats an empty answer as a failure too. It records every error so the final message explains what went wrong if all options fail.
- The log lines show which option failed and which fallback served the request. These are the lines a dashboard counts to track fallback rate.
- In a real system each run function wraps a model or tool call that already has its own short retry from the previous lesson.

### 7.3 Best coding practices

- Catch only the errors that mean the option is unavailable. Never wrap the chain in a bare except Exception that hides bugs.
- Order options from best to most basic and give each one a quality label.
- Keep the prompt and the output format compatible across providers so later steps do not break when a fallback answers.
- Log every fallback with the reason and the option that served the request.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LiteLLM: a Python library and proxy that calls many providers through one interface. Its Router supports retries and ordered fallbacks between models.
- LangChain runnables: with_fallbacks wraps any runnable with a list of alternatives and with_retry adds retries before that.
- OpenRouter: a hosted API that can route a request to a list of models in order when the first one fails.
- pybreaker and similar circuit breaker libraries: mark a failing option as open so calls skip it for a while.

### 8.2 Frameworks

Agent frameworks expose fallbacks at different levels. LangChain has with_fallbacks on every runnable. LangGraph nodes can catch an error and route to a fallback node through a conditional edge. Gateways such as LiteLLM or OpenRouter apply fallbacks below the framework so every agent gets them for free.

### 8.3 Tools

Tracing and monitoring tools such as LangSmith or Langfuse or OpenTelemetry based dashboards show which model served each request. Status pages of model providers help you confirm an outage when the fallback rate suddenly jumps.

### 8.4 When to use each

Use retry alone for short glitches on an option that is usually healthy. Add a fallback when the option can be down for minutes or hours or when a quota can run out. Use a gateway level fallback when many agents share the same providers. Use code level fallbacks like the example above when the alternative is specific to one feature such as a cached FAQ answer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The feature keeps working during provider outages and quota limits.
- Users get a reduced answer instead of an error page.
- It removes a single point of failure on any one model provider or data source.

### 9.2 Drawbacks

- A fallback option is usually weaker so answer quality can drop without anyone noticing.
- Different models behave differently with the same prompt so outputs may change format or tone.
- Every fallback path is extra code and extra configuration that must be tested and kept up to date.

### 9.3 Trade-offs

The fallback pattern trades some answer quality during failures for much higher availability. It also adds cost in setup and testing. For a chat assistant that trade is almost always worth it. For a high stakes step a clear failure may be safer than a quiet downgrade.

### 9.4 Common mistakes

- Never testing the fallback path and finding out during a real outage that its API key expired.
- Catching every exception so a bug in the prompt code silently sends all traffic to the fallback.
- Falling back on bad request errors that will fail on every provider anyway.
- Not telling anyone that the fallback served the answer so a long running outage goes unnoticed.

---

## 10. Best Practices

### 10.1 Industry standards

A common practice is to test fallback paths on purpose. Teams block the primary provider in a staging environment or in a scheduled drill and check that the chain still answers. This is the same idea as chaos testing in backend systems.

### 10.2 Optimization techniques

Put the cheapest useful fallback first after the primary. A smaller model from a second provider often gives most of the quality at lower cost. Keep a cached or rule based answer at the end so the chain never runs out of options.

### 10.3 Performance recommendations

Use a circuit breaker so that during an outage requests go straight to the fallback instead of waiting for the primary to time out every time. Set short timeouts on the primary so a slow provider triggers the fallback quickly.

---

## 11. Real Company Usage

### 11.1 Netflix Hystrix

Netflix open sourced Hystrix to protect its services from failing dependencies. Each wrapped call could define a fallback method that returned a default or cached value when the call failed or the circuit was open. Hystrix is now in maintenance mode and Netflix points to Resilience4j for new projects. The idea of a defined fallback per call came from this kind of work.

### 11.2 LiteLLM Router

LiteLLM is an open source library and proxy used to call many model providers through one interface. Its Router can be configured with fallbacks so a failed call to one model is sent to another model on the list.

### 11.3 OpenRouter

OpenRouter is a hosted API that sits in front of many model providers. A request can list several models and OpenRouter tries them in order when the first one returns an error. The response reports which model answered.

### 11.4 LangChain

LangChain provides with_fallbacks on every runnable. It is commonly used to fall back from one chat model provider to another or from a long prompt to a shorter one when a context length error occurs.

### 11.5 Resilience4j

Resilience4j is a widely used Java library for fault tolerance. It combines circuit breakers and retries and lets each decorated call fall back to an alternative result. Many Indian backend teams that run Spring Boot services use it.

### 11.6 Cloud AI platforms

Managed platforms such as Amazon Bedrock offer cross region inference that can serve a request from another region when one region is short on capacity. This is a fallback applied at the infrastructure level.

### 11.7 Production architecture

A typical production setup has three layers. The provider SDK does short retries. A gateway or router holds the fallback chain and a circuit breaker per provider. The application keeps a last resort answer such as a cached FAQ reply. Every response carries the name of the option that served it and dashboards alert when the fallback rate rises.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a question answering function for a college help desk bot that uses a fallback chain: a primary model then a secondary model then a cached FAQ answer.

### 12.2 Step-by-step implementation

1. Write three functions: a primary model that you can switch into outage mode and a secondary model and a FAQ lookup.
2. Define two exception classes: one for outages that should trigger a fallback and one for bad input that should not.
3. Write a run_with_fallbacks loop that returns the answer and the name of the option that served it.
4. Add a simple circuit breaker: after three failures in a row skip the primary option for 60 seconds.
5. Write tests that force each option to fail and check that the right fallback answers each time.

### 12.3 Production-ready approach

For production keep the chain in configuration instead of code so you can reorder providers without a deploy. Add timeouts and short retries on each option. Track the fallback rate per option and alert when it crosses a threshold. Run a fallback drill at least once a month.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a fallback that was never tested. The second provider key expires or its model name is retired and nobody notices until the primary fails. Another common bug is catching too wide an exception so real code errors look like outages.

### 13.2 Debugging techniques

Force a failure on purpose: point the primary at a wrong URL or set an invalid key in a test run. Then confirm that the logs show the switch and that the fallback answer is correct. If traffic is going to the fallback when it should not check which exception triggered it.

### 13.3 Monitoring

Track the share of requests served by each option. A sudden rise in fallback use points to a provider problem. A slow steady rise points to something in your own system such as prompts that grew past a context limit.

### 13.4 Logging

Log the option tried and the error type and the option that finally served the request for every call. Do not log full prompts if they contain personal data such as phone numbers or Aadhaar details.

### 13.5 Security

Apply the same safety checks to every option. A fallback model must get the same system prompt and guardrails and output validation as the primary. A cached answer must never contain another user's data. Data protection rules such as India's DPDP Act also apply to the fallback provider so check where it stores and processes data.

### 13.6 Cost optimization

A fallback to a smaller model is often cheaper per request. The bigger saving is avoiding lost users and support tickets during an outage. Watch for the opposite case too: if the fallback is a more expensive model a long outage can raise your bill quickly.

---

## 14. Summary

### 14.1 Key takeaways

- The fallback pattern switches to a different option when the primary one cannot complete the task.
- Retry first for short glitches. Fall back when the option is unavailable. Raise errors that every option would hit.
- Order options from best to most basic and always end with a safe answer.
- Log and monitor which option served each request.

### 14.2 Important points to remember

- Fallback triggers should be specific error types and not every exception.
- Fallback options need the same guardrails and validation as the primary.
- Test the fallback path on purpose before a real outage does it for you.
- The next lesson covers error recovery: putting the system back into a good state when a task fails part way.

### 14.3 Quick revision

The fallback pattern keeps an agent useful when its preferred model or tool or data source is down. It tries options in order and returns the first good answer along with which option served it. The next lesson covers error recovery: putting the system back into a known good state when a task fails part way.

