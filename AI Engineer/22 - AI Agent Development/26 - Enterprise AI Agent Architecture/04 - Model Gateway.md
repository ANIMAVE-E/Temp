# Model Gateway

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-model-gateway

When every agent talks to a model provider on its own each one holds an API key. Each one handles errors in its own way and nobody sees total usage. If the provider has an outage every agent fails at once. If one agent loops it can spend a month's budget in a night. **A model gateway** is a single service that every agent calls instead of calling providers directly. Agents ask for a model alias such as fast or smart and the gateway maps it to a real model. The gateway holds the keys and enforces a token quota for each team. A repeated request gets a cached answer. When the first provider fails a second one is tried. Tokens and cost are recorded for every call.

![Agents call one gateway address. The gateway checks the team quota. It answers from cache if the request was seen. It picks a provider and falls back on failure. It logs tokens and cost](../images/aad-model-gateway/overview.png)

*One door for every model call.*

This lesson covers what a gateway does and how aliases and fallbacks work. It also covers quotas and caching. A Python example then routes calls from two teams through a gateway while one provider goes down.

---

## 1. Understanding the Model Gateway

These words describe a shared entry point for model calls.

- **Model gateway:** A service that receives every model call and forwards it to a provider.
- **Model alias:** A stable name like fast that maps to a real model.
- **Fallback:** Trying another provider or model when the first fails.
- **Quota:** A limit on tokens or calls for a team in a time window.
- **Response cache:** Stored answers returned for identical requests.
- **Usage record:** Tokens and cost logged for each call and team.

> 💡 **Think of It Like This**
> 
> Think of the cash counter at a microfinance branch in Mirzapur. Field officers do not go to the bank themselves. They hand slips to the counter.
> 
> The counter keeps the bank passbook and knows each officer's daily limit. If one bank's server is down it uses the second bank. Every slip is entered in the day book.
> 
> **The cash counter is the gateway. Daily limits are quotas. Using the second bank is the fallback and the day book is the usage record.**

---

## 2. A Real Story: One Outage Stops Everything

Mirzapur is a district in Uttar Pradesh on the Ganga known for its ghats and carpets and the nearby Vindhyachal temple. Many women's self help groups in the area take small loans.

### 2.1 The Setup

A microfinance company in Mirzapur used agents for its loan desk and its collections team. The loan agent checked group repayment history and suggested limits. The collections agent drafted reminders in Hindi. Operations head Shailendra Tripathi wanted field officers to get answers on the spot. Developer Pooja Kesarwani put the provider key straight into each agent.

### 2.2 What Went Wrong

One morning the provider had an outage that lasted an hour. Both agents failed at once and field officers waited in villages with groups gathered. That same week a bug made the collections agent repeat a large prompt in a loop overnight.

The bill for that one night was more than the whole previous week. The key also had to be changed in four places when an employee left.

![Every agent called the provider directly. The provider went down for an hour. All loan checks stopped together. Field officers waited in villages](../images/aad-model-gateway/direct.png)

*Direct calls share the same single failure.*

### 2.3 Adding a Gateway

Pooja put a gateway between the agents and the providers.

> 💡 **Step by Step**
> 
> - Agents called one internal address with an alias like fast or smart.
> - Provider keys moved into the gateway alone.
> - Each alias listed a first choice and a backup provider.
> - Each team got an hourly token quota.
> - Repeated identical requests were answered from a cache.
> - Every call was logged with team and tokens and cost.

---

## 3. Aliases and Fallbacks

Aliases let the platform change models without touching agent code.

![The fast alias tries alpha small first and then beta mini. For smart the gateway tries alpha large first and then beta pro](../images/aad-model-gateway/fallback.png)

*Agents ask for a kind of model and not a brand.*

| Alias | First Choice | Fallback | Used For |
|---|---|---|---|
| fast | alpha-small | beta-mini | Reminders and short drafts |
| smart | alpha-large | beta-pro | Loan checks and reasoning |

Fall back only on errors that another provider can fix. A timeout or a rate limit reply with status 429 or a server error in the 500 range is worth sending elsewhere. A 400 error for a bad request or a prompt that breaks the content policy will fail on the backup too. Sending it there only doubles the cost and the wait.

Models from different providers also behave differently. Tool call formats and context window sizes and prompt styles are not the same. So each alias should be tested with the agent evals on both its first choice and its fallback. Most gateways hide the format gap by offering one API shape to agents. Many expose an OpenAI compatible endpoint and translate it for each provider. The open source LiteLLM proxy works this way and managed options exist from cloud and API gateway vendors.

> **Golden Rule**
> 
> Test the fallback path before you need it. A backup provider that was never called often fails on the first real outage.

---

## 4. Quotas and Caching

Both protect the budget in different ways.

- **Per team quotas:** One looping agent cannot spend everyone's money.
- **Windows:** Hourly and daily limits catch both spikes and slow leaks.
- **Clear refusals:** Agents get a quota message and not a vague error.
- **Exact match cache:** Same alias and same prompt returns the stored answer.
- **Short cache lifetimes:** Answers that depend on fresh data must expire soon.
- **Scope the cache:** Keep cache entries per team or tenant when prompts carry private data. A shared cache can hand one team an answer built from another team's data.
- **Not the same as prompt caching:** Many providers cache a long repeated prompt prefix to cut input cost. That still runs the model. The gateway cache skips the model call completely.

---

## 5. More Gateway Duties

Once all calls pass one point other checks fit there too.

| Duty | Why at the Gateway |
|---|---|
| Mask personal data | Every prompt passes here |
| Block unlisted agents | Ties to the agent registry |
| Choose region | Keep data inside the country when required |
| Record cost | One source for billing teams |
| Retry with backoff | Handled once for every agent |

---

## 6. A Model Gateway in Python

This example sends seven calls from the loan desk and collections teams. Provider alpha is down from minute 10 to minute 20 so the gateway falls back to beta. A repeated reminder is answered from the cache. The collections team has an hourly quota of 1200 tokens and its last call is refused. A usage report ends the run.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Providers are stand ins with made up prices.

```python
import hashlib


class Provider:
    def __init__(self, name, price, down_between=None):
        self.name = name
        self.price = price
        self.down_between = down_between

    def complete(self, model, prompt, minute):
        if self.down_between and self.down_between[0] <= minute < self.down_between[1]:
            raise ConnectionError(f"{self.name} unavailable")
        return f"[{model}] reply to: {prompt[:24]}", len(prompt.split()) * 40


class Gateway:
    def __init__(self):
        self.providers = {
            "alpha": Provider("alpha", 1.5, down_between=(10, 20)),
            "beta": Provider("beta", 2.0),
        }
        self.aliases = {"fast": [("alpha", "alpha-small"), ("beta", "beta-mini")],
                        "smart": [("alpha", "alpha-large"), ("beta", "beta-pro")]}
        self.quota = {"loan-desk": 3000, "collections": 1200}
        self.used = {}
        self.cache = {}
        self.usage = []

    def call(self, team, alias, prompt, minute):
        self.notes = []
        key = hashlib.sha256(f"{alias}|{prompt}".encode()).hexdigest()
        if key in self.cache:
            self.usage.append((team, "cache", 0, 0.0))
            return f"cache hit  {self.cache[key]}"
        window = (team, minute // 60)
        if self.used.get(window, 0) >= self.quota[team]:
            return "refused: hourly token quota reached"
        for provider_name, model in self.aliases[alias]:
            provider = self.providers[provider_name]
            try:
                text, tokens = provider.complete(model, prompt, minute)
            except ConnectionError as exc:
                self.usage.append((team, provider_name, 0, 0.0))
                self.notes.append(f"{exc} so the gateway tried the next provider")
                continue
            cost = tokens / 1000 * provider.price
            self.used[window] = self.used.get(window, 0) + tokens
            self.usage.append((team, provider_name, tokens, cost))
            self.cache[key] = text
            return f"{provider_name:<5} {tokens:>4} tok  {text}"
        return "failed: every provider is down"


def main():
    gw = Gateway()
    calls = [
        (2, "loan-desk", "smart", "Check repayment history for group SHG-14 and suggest a limit"),
        (5, "collections", "fast", "Draft a polite reminder in Hindi for a missed weekly instalment"),
        (12, "loan-desk", "smart", "Check repayment history for group SHG-22 and suggest a limit"),
        (14, "collections", "fast", "Draft a polite reminder in Hindi for a missed weekly instalment"),
        (25, "collections", "fast", "Summarise the field officer notes for village Chunar and list risks"),
        (30, "collections", "fast", "List members of group SHG-31 who missed two or more weekly instalments"),
        (31, "collections", "fast", "Write a short call script for the field officer visiting group SHG-31"),
    ]
    for minute, team, alias, prompt in calls:
        result = gw.call(team, alias, prompt, minute)
        print(f"  min {minute:>2} {team:<11} {alias:<5} -> {result}")
        for line in gw.notes:
            print(f"         {line}")
    print()
    print("Usage by team")
    for team in gw.quota:
        rows = [u for u in gw.usage if u[0] == team]
        tokens = sum(u[2] for u in rows)
        cost = sum(u[3] for u in rows)
        hits = sum(1 for u in rows if u[1] == "cache")
        print(f"  {team:<11} tokens {tokens:>5}  cost Rs {cost:>5.2f}  cache hits {hits}")


main()
```

### 6.2 What You Will See

Save the file as model_gateway.py and run `python model_gateway.py`.

```text
  min  2 loan-desk   smart -> alpha  400 tok  [alpha-large] reply to: Check repayment history 
  min  5 collections fast  -> alpha  440 tok  [alpha-small] reply to: Draft a polite reminder 
  min 12 loan-desk   smart -> beta   400 tok  [beta-pro] reply to: Check repayment history 
         alpha unavailable so the gateway tried the next provider
  min 14 collections fast  -> cache hit  [alpha-small] reply to: Draft a polite reminder 
  min 25 collections fast  -> alpha  440 tok  [alpha-small] reply to: Summarise the field offi
  min 30 collections fast  -> alpha  480 tok  [alpha-small] reply to: List members of group SH
  min 31 collections fast  -> refused: hourly token quota reached

Usage by team
  loan-desk   tokens   800  cost Rs  1.40  cache hits 0
  collections tokens  1360  cost Rs  2.04  cache hits 1
```

### 6.3 How the Code Works

1. **Provider.complete.** Returns a reply and tokens or raises an error while it is down.
2. **aliases.** Maps fast and smart to an ordered list of provider models.
3. **Gateway.call.** Checks the cache and quota and then tries providers in order.
4. **used.** Counts tokens per team per hour for the quota.
5. **usage.** Keeps a row per call for the final report.

Look at minute 12. Alpha was down so the loan check went to beta and the agent never saw an error. At minute 14 the same reminder came again and the cache answered with zero tokens. At minute 31 collections had used 1360 tokens in the hour and was refused. The loan desk was not affected.

Notice that collections went past its 1200 token quota before it was stopped. The gateway checks the quota before a call but only learns the real token count after the reply. This is a soft quota. A stricter gateway estimates the tokens of the prompt plus the max output tokens before the call and refuses if that estimate would cross the limit. The cache in this example is also shared by every team which is fine here because the teams send no private data. Section 4 explains when it must be scoped.

### 6.4 Try These Changes Yourself

1. Make both providers fail at minute 12 and read the reply.
2. Expire cache entries after ten minutes.
3. Add a daily cost limit per team in rupees.

---

## 7. Common Mistakes

These mistakes leave the gateway half useful.

### 7.1 Mistakes Teams Make

- Some agents still calling providers directly.
- Agents naming real models instead of aliases.
- One shared quota for all teams.
- Caching answers that depend on live data.
- No fallback or one that was never tested.
- Gateway logs without team names.
- Falling back on every error including bad requests that will fail everywhere.
- One cache shared across teams for prompts with private data.

> **Golden Rule**
> 
> Remove provider keys from every agent once the gateway is live. If a key is still in agent code someone will use it to skip the gateway.

---

## 8. Interview Questions

These questions check whether you understand model gateways.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a model gateway? | One service that receives and forwards every model call. |
| Why use aliases? | To change models without changing agent code. |
| What is a fallback? | Trying another provider when the first fails. |
| Which errors should trigger a fallback? | Timeouts and 429 rate limits and 5xx server errors and not 400 bad requests. |
| Why quotas per team? | So one team cannot use up the whole budget. |
| When is caching unsafe? | When the answer depends on fresh data. |
| Where do provider keys live? | Only in the gateway. |
| Why scope the response cache per team? | So one team never receives an answer built from another team's private prompt. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Route every model call through one gateway.
- Use aliases and tested fallbacks.
- Set quotas per team.
- Cache only safe repeats.
- Log tokens and cost per call.

### 9.2 What Comes Next

The gateway must know who is calling. The next lesson **Centralized Authentication** covers one login for every user and agent.

