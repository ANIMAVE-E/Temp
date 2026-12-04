# Fallback Models

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-fallback-models

Model providers have outages. They return server errors or time out or refuse requests when you send too many. An agent that depends on one model stops working whenever that model does. **Fallback models** are the other models an agent tries when the main one fails. A common chain is a main model then a similar model from another provider and then a small model you run yourself. At the end of the chain the agent saves the request and sends a polite message. Fallbacks only help with errors that another model can fix. A request that is wrong in itself will fail everywhere and should stop at once.

![The main model at provider A falls back to a backup large model at provider B and then to an own small model. At the end the request is saved with a polite reply. The user always gets an answer](../images/aad-fallback-models/overview.png)

*A chain of models instead of one.*

This lesson covers how to build a fallback chain and which errors should move down it. It also covers the quality and prompt issues that come with switching models. A Python example then runs a textile quote agent through a provider outage.

---

## 1. Understanding Fallback Models

These words describe switching models when one fails.

- **Fallback model:** A model used when the main model fails.
- **Fallback chain:** The ordered list of models to call one after another.
- **Retryable error:** A failure another attempt might fix such as a timeout.
- **Fatal error:** A failure no model will fix such as a malformed request.
- **Provider diversity:** Using models from different companies so one outage does not stop all.
- **Last resort reply:** A fixed message when every model has failed.

> 💡 **Think of It Like This**
> 
> Think of a powerloom unit in Ichalkaranji that buys yarn. Its usual supplier sends yarn every week. When that supplier's mill shuts for repairs the unit calls a second supplier in Surat.
> 
> If both cannot deliver it runs a few looms on yarn kept in its own store. It never stops all looms because one supplier failed.
> 
> **The usual supplier is the main model. Surat is the backup provider. Yarn in the store is the small model you run yourself.**

---

## 2. A Real Story: Five Hours of Errors

Ichalkaranji is a textile town in Kolhapur district of Maharashtra. It has tens of thousands of powerlooms and is often called the Manchester of Maharashtra.

### 2.1 The Setup

A weavers cooperative in Ichalkaranji used an agent to give price quotes for grey cloth to traders on chat. Secretary Prakash Awade wanted quotes in a minute so traders did not go elsewhere. Developer Pooja Mane connected the agent to one large model from one provider.

### 2.2 What Went Wrong

One afternoon the provider had an outage that lasted five hours. Every quote request returned an error. Traders from Surat and Bhiwandi needed prices that day and placed orders with other mills.

The cooperative lost several large orders during its busiest month.

![The main provider went down. Every request returned an error. Traders could not get quotes. Orders went to other mills](../images/aad-fallback-models/outage.png)

*One model meant one point of failure.*

### 2.3 Building a Chain

Pooja added fallbacks.

> 💡 **Step by Step**
> 
> - A similar large model from a second provider became the first backup.
> - A small model running on the cooperative's own server came next.
> - Timeouts and server errors and rate limits moved down the chain.
> - Bad requests stopped at once with a clear error.
> - If all models failed the request was saved and the trader got a polite reply.
> - Each answer recorded which model wrote it.

---

## 3. Which Errors Move Down the Chain

Not every error deserves a fallback.

![A timeout or 503 or 429 from a model means try the next model. A bad request or blocked input means stop and fix the request](../images/aad-fallback-models/errors.png)

*Fall back only when another model can help.*

| Error | Fall Back? | Why |
|---|---|---|
| Timeout | Yes | Another model may answer in time |
| 503 server error | Yes | The provider is having trouble |
| 429 rate limit | Yes | You hit your limit with this provider |
| 400 bad request | No | The request itself is wrong |
| Input blocked by safety rules | No | Sending it to another model only gets around the rule |

Real SDKs make this split easy because each error has its own class. In the OpenAI and Anthropic Python SDKs `APITimeoutError` and `APIConnectionError` and `RateLimitError` and `InternalServerError` are the ones to pass down the chain. `BadRequestError` should stop the request. `AuthenticationError` is special. It means your key for that one provider is wrong or expired. The next provider can still answer but someone must fix the key at once.

> **Golden Rule**
> 
> Never fall back on a request that broke a safety rule. Sending it to another model just to get an answer defeats the rule.

---

## 4. Problems That Come With Switching

A backup model is not a perfect copy.

- **Prompt fit:** A prompt tuned for one model may work worse on another. Test it.
- **Tool format:** Providers describe tool calls in different shapes.
- **Context size:** A small backup model may accept far fewer tokens than the main one. Trim history before you send a long chat to it.
- **Quality drop:** A small model may give shorter or weaker answers.
- **Extra waiting:** Each failed try adds delay before the backup answers.
- **Data rules:** The backup provider must be allowed to see your data.

---

## 5. Running a Chain Well

A few habits keep fallbacks useful.

- **Short timeouts:** Do not wait thirty seconds before moving on. The OpenAI and Anthropic SDKs also retry a failed call two times by default. Set `max_retries` low on clients inside a chain or the same provider is retried before the backup gets a turn.
- **Skip known outages:** A circuit breaker skips a model that is failing.
- **Record the model used:** On every answer for later review.
- **Test the chain:** Turn off the main model on purpose and watch.
- **Watch fallback rate:** A rising rate is an early outage warning.

---

## 6. Fallback Models in Python

This example sends ten quote requests over ten minutes. Provider A is down from minute four to eight. Provider B is rate limited at minute six. A small model on the cooperative's own server always works. The request at minute nine is too long for any model. One run uses only provider A. The other uses the chain and stops at once on the bad request.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The models are stand ins that fail at set minutes.

```python
class Timeout(Exception):
    pass


class ServerError(Exception):
    pass


class RateLimited(Exception):
    pass


class BadRequest(Exception):
    pass


RETRYABLE = (Timeout, ServerError, RateLimited)


class Model:
    def __init__(self, name, seconds, quality, down=(), limited=()):
        self.name = name
        self.seconds = seconds
        self.quality = quality
        self.down = set(down)
        self.limited = set(limited)

    def call(self, minute, prompt):
        if len(prompt) > 400:
            raise BadRequest("prompt too long for every model")
        if minute in self.down:
            raise ServerError("503 from provider")
        if minute in self.limited:
            raise RateLimited("429 too many requests")
        return f"{self.name} reply"


PRIMARY = Model("provider-A large", 3.0, "best", down=range(4, 9))
SECOND = Model("provider-B large", 3.5, "close", limited={6})
SMALL = Model("own small model", 1.0, "basic")
CHAIN = [PRIMARY, SECOND, SMALL]
CANNED = "We are busy right now. Your order request is saved and we will reply soon."
WAIT_ON_FAIL = 2.0


def no_fallback(minute, prompt):
    try:
        return PRIMARY.call(minute, prompt), PRIMARY.seconds, "-"
    except Exception as exc:
        return f"error: {exc}", WAIT_ON_FAIL, "-"


def with_fallback(minute, prompt):
    spent = 0.0
    tried = []
    for model in CHAIN:
        try:
            reply = model.call(minute, prompt)
            spent += model.seconds
            return reply, spent, " > ".join(tried + [model.name.split()[0]])
        except BadRequest as exc:
            return f"error: {exc}", spent, "stopped"
        except RETRYABLE:
            spent += WAIT_ON_FAIL
            tried.append(model.name.split()[0])
    return CANNED, spent, " > ".join(tried) + " > canned"


def main():
    prompts = {m: "Price for 500 m of cotton shirting grey cloth?" for m in range(1, 11)}
    prompts[9] = "x" * 500
    for title, fn in (("Without fallback", no_fallback), ("With a fallback chain", with_fallback)):
        print(title)
        answered = 0
        for minute, prompt in prompts.items():
            reply, secs, path = fn(minute, prompt)
            ok = not reply.startswith("error")
            answered += ok
            print(f"  min {minute:>2}  {secs:>4.1f} s  {path:<34} {reply}")
        print(f"  answered {answered} of {len(prompts)}")
        print()


main()
```

### 6.2 What You Will See

Save the file as fallback_models.py and run `python fallback_models.py`.

```text
Without fallback
  min  1   3.0 s  -                                  provider-A large reply
  min  2   3.0 s  -                                  provider-A large reply
  min  3   3.0 s  -                                  provider-A large reply
  min  4   2.0 s  -                                  error: 503 from provider
  min  5   2.0 s  -                                  error: 503 from provider
  min  6   2.0 s  -                                  error: 503 from provider
  min  7   2.0 s  -                                  error: 503 from provider
  min  8   2.0 s  -                                  error: 503 from provider
  min  9   2.0 s  -                                  error: prompt too long for every model
  min 10   3.0 s  -                                  provider-A large reply
  answered 4 of 10

With a fallback chain
  min  1   3.0 s  provider-A                         provider-A large reply
  min  2   3.0 s  provider-A                         provider-A large reply
  min  3   3.0 s  provider-A                         provider-A large reply
  min  4   5.5 s  provider-A > provider-B            provider-B large reply
  min  5   5.5 s  provider-A > provider-B            provider-B large reply
  min  6   5.0 s  provider-A > provider-B > own      own small model reply
  min  7   5.5 s  provider-A > provider-B            provider-B large reply
  min  8   5.5 s  provider-A > provider-B            provider-B large reply
  min  9   0.0 s  stopped                            error: prompt too long for every model
  min 10   3.0 s  provider-A                         provider-A large reply
  answered 9 of 10
```

### 6.3 How the Code Works

1. **Error classes.** Timeout and ServerError and RateLimited can be retried. BadRequest cannot.
2. **Model.call.** Fails at the minutes given and rejects prompts over the size limit.
3. **CHAIN.** Provider A then provider B then the own small model.
4. **with_fallback.** Tries each model in turn and adds two seconds for each failure.
5. **CANNED.** The polite reply if every model fails.

Look at the two runs. Without a fallback only four of ten requests got a quote. With the chain nine did. Provider B answered during the outage and the small model answered at minute six when B was rate limited. Each failed try added two seconds so replies took five and a half seconds instead of three. The bad request stopped at once instead of trying all three models.

### 6.4 Try These Changes Yourself

1. Make provider B down at the same time and see the small model take over.
2. Make every model fail at minute five and see the canned reply.
3. Skip provider A after two failures in a row to save waiting time.

---

## 7. Common Mistakes

These mistakes make fallbacks slow or unsafe.

### 7.1 Mistakes Teams Make

- One model with no backup.
- A backup from the same provider that fails at the same time.
- Falling back on bad requests and safety blocks.
- Long timeouts before trying the next model.
- Never testing prompts on the backup models.
- Not recording which model wrote each answer.

> **Golden Rule**
> 
> Put a backup model from a different provider in the chain. Two models from one company often fail together.

---

## 8. Interview Questions

These questions check whether you understand fallback models.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a fallback chain? | An ordered list of models to try when one fails. |
| Which errors should fall back? | Timeouts and server errors and rate limits. |
| Which should not? | Bad requests and safety blocks. |
| Why use another provider? | So one outage does not stop every model. |
| What happens if all models fail? | Save the request and send a polite reply. |
| Why record the model used? | To review quality and spot outages. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Never depend on one model.
- Use another provider as backup.
- Fall back only on errors another model can fix.
- Keep timeouts short.
- Test prompts on every model in the chain.

### 9.2 What Comes Next

Every model call costs tokens. The next lesson **Prompt and Context Optimization** covers how to send less and get the same answer.

