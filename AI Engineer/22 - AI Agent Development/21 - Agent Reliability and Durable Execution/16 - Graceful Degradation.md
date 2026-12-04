# Graceful Degradation

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-graceful-degradation

An agent depends on many parts. A main model and a backup model and a weather service and a price service may all be needed for one reply. When one of them fails a strict agent shows an error and the user gets nothing. Yet most of the answer may still be possible. **Graceful degradation** means giving the best answer the working parts allow. If the price service is down the agent uses the last known price and says how old it is. If the main model is down a smaller backup model writes a shorter answer. If almost everything is down the agent gives fixed basic tips and a helpline number. The core help reaches the user and the user knows what is reduced.

![Full service uses live data and the main model. Reduced service uses cached data or a backup model. Minimal service gives fixed tips. Below that the user is sent to a helpline or a person](../images/aad-graceful-degradation/overview.png)

*Step down and not off.*

This lesson covers the levels of service and how to choose fallbacks. It also covers being honest with users about what is reduced. A Python example then answers a rubber grower through four kinds of outage.

---

## 1. Understanding Graceful Degradation

These words describe keeping an agent useful when parts fail.

- **Graceful degradation:** Giving reduced but useful service when parts fail.
- **Service level:** How complete the current answer can be such as full or reduced.
- **Fallback:** A simpler source used when the main one fails.
- **Stale data:** Data from earlier that may no longer be current.
- **Core function:** The most important help the agent must keep giving.
- **Load shedding:** Turning off extra features to protect the core when busy.

> 💡 **Think of It Like This**
> 
> Think of the farm advice counter at a block office in Khowai. When the internet is down the officer cannot see today's market rate. He does not close the counter.
> 
> He reads out yesterday's rate and says it is from yesterday. He still gives weather advice from the morning bulletin. If he has no information at all he gives basic tips and the Kisan Call Centre number.
> 
> **Yesterday's rate is stale data used as a fallback. Basic tips are the minimal service. Keeping the counter open is protecting the core function.**

---

## 2. A Real Story: Nothing at All

Khowai is a district in western Tripura. Rubber plantations and paddy fields cover much of its land.

### 2.1 The Setup

A rubber growers society in Khowai ran an advice agent that combined weather and market prices. Secretary Haripada Jamatia wanted growers to get advice by phone chat. Developer Mousumi Tripura built the agent so that any failed service gave a general error.

### 2.2 What Went Wrong

During the monsoon the price service went down for six hours. Every reply became an error message. The weather service was working and heavy rain was coming. Yet no grower got the warning to stop tapping and keep sheets dry.

Many growers lost sheets to mould in the wet days that followed.

![The price service went down. The whole agent showed an error. The weather warning was never given. Rubber sheets spoiled in the rain](../images/aad-graceful-degradation/error.png)

*One broken part silenced everything.*

### 2.3 Stepping Down Instead of Off

Mousumi gave each part a fallback.

> 💡 **Step by Step**
> 
> - Weather advice was treated as the core function.
> - The last weather forecast and price were cached with their times.
> - A smaller backup model could write short advice.
> - Each reply said which parts were live and which were cached.
> - If both models failed the agent sent the weather line from a fixed template with basic tips.
> - Reduced replies included the farmers helpline.

---

## 3. Levels of Service

Plan the levels before an outage happens.

| Level | What Works | What the User Gets |
|---|---|---|
| Full | Everything | Detailed advice with live data |
| Slightly reduced | One data source cached | Detailed advice with one old figure marked |
| Reduced | Backup model or several cached sources | Shorter advice and a helpline |
| Minimal | No model | Fixed tips and a helpline |

> **Golden Rule**
> 
> Decide the core function first and protect it. Weather warnings mattered more to growers than the day's price.

---

## 4. Choosing Fallbacks

Each dependency needs its own plan.

![The main model falls back to a backup model. Live weather falls back to a cached forecast with its age. Live price falls back to the last known price with its date](../images/aad-graceful-degradation/fallbacks.png)

*Each part has a plan B.*

- **Models:** A smaller or cheaper model from another provider.
- **Live data:** Cached values with their age shown.
- **Tools:** A simpler method or a queued request for later.
- **Everything:** Fixed answers and a way to reach people.

Fallbacks need a trigger. A timeout on each call tells the agent when to stop waiting and use plan B. A circuit breaker from the earlier lesson stops calling a service that keeps failing so every reply does not first wait for a timeout. Many model gateways can also switch to a backup model on their own when the main one returns errors. Test every fallback on purpose. A backup that has never run often fails on the day it is needed.

---

## 5. Being Honest About It

A reduced answer must look reduced.

- **Show the age:** Price from 20 hours ago and not just a price.
- **Say what is missing:** Live prices are not available right now.
- **Avoid risky guesses:** Do not invent current data.
- **Offer a path:** A helpline or a promise to send fresh figures.
- **Return to full:** Switch back as soon as parts recover.

---

## 6. Degrade Gracefully in Python

This example answers a rubber grower using two models and a weather service and a price service. Four scenarios switch parts off. A strict agent shows an error unless everything works. A graceful agent uses cached weather and prices with their age and a backup model. When no model works it keeps the weather line and adds fixed tips and a helpline. Each reply is labelled with its service level.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. 1800 180 1551 is the Kisan Call Centre number in India.

```python
CACHE = {
    "weather": ("rain 60 mm in next 2 days", 5),
    "price": ("rubber sheet RSS4 Rs 182 per kg", 20),
}
HELPLINE = "Kisan Call Centre 1800 180 1551"


def strict_agent(up):
    if not all(up.values()):
        return "Sorry something went wrong. Please try later."
    return "Full advice: hold tapping for two days due to heavy rain. Price today Rs 184 per kg."


def graceful_agent(up):
    parts = []
    level = 0
    if up["weather"]:
        parts.append("Weather live: heavy rain expected so hold tapping for two days.")
    else:
        text, hours = CACHE["weather"]
        parts.append(f"Weather from {hours} hours ago: {text}.")
        level += 1
    if up["price"]:
        parts.append("Price live: Rs 184 per kg.")
    else:
        text, hours = CACHE["price"]
        parts.append(f"Last known price {hours} hours old: {text}.")
        level += 1
    if up["big_model"]:
        writer = "detailed advice"
    elif up["small_model"]:
        writer = "short advice from the backup model"
        level += 1
    else:
        writer = "fixed tips"
        parts = [parts[0], "Basic tip: do not tap in rain and keep sheets dry."]
        level = 3
    if level >= 2:
        parts.append(f"For more help call {HELPLINE}.")
    names = ["full service", "slightly reduced", "reduced", "minimal"]
    return f"[{names[min(level, 3)]} using {writer}] " + " ".join(parts)


SCENARIOS = [
    ("all working", {"big_model": True, "small_model": True, "weather": True, "price": True}),
    ("price service down", {"big_model": True, "small_model": True, "weather": True, "price": False}),
    ("big model and weather down", {"big_model": False, "small_model": True, "weather": False, "price": True}),
    ("both models down", {"big_model": False, "small_model": False, "weather": True, "price": True}),
]


def main():
    for name, up in SCENARIOS:
        print(name)
        print(f"  strict   {strict_agent(up)}")
        print(f"  graceful {graceful_agent(up)}")
        print()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as degradation.py and run `python degradation.py`.

```text
all working
  strict   Full advice: hold tapping for two days due to heavy rain. Price today Rs 184 per kg.
  graceful [full service using detailed advice] Weather live: heavy rain expected so hold tapping for two days. Price live: Rs 184 per kg.

price service down
  strict   Sorry something went wrong. Please try later.
  graceful [slightly reduced using detailed advice] Weather live: heavy rain expected so hold tapping for two days. Last known price 20 hours old: rubber sheet RSS4 Rs 182 per kg.

big model and weather down
  strict   Sorry something went wrong. Please try later.
  graceful [reduced using short advice from the backup model] Weather from 5 hours ago: rain 60 mm in next 2 days. Price live: Rs 184 per kg. For more help call Kisan Call Centre 1800 180 1551.

both models down
  strict   Sorry something went wrong. Please try later.
  graceful [minimal using fixed tips] Weather live: heavy rain expected so hold tapping for two days. Basic tip: do not tap in rain and keep sheets dry. For more help call Kisan Call Centre 1800 180 1551.
```

### 6.3 How the Code Works

1. **CACHE.** The last weather forecast and price with their age in hours.
2. **strict_agent.** Returns an error if any part is down.
3. **graceful_agent.** Uses live parts and falls back part by part and counts the level.
4. **SCENARIOS.** Four mixes of working and failed parts.
5. **main.** Prints both replies for every scenario.

Look at the price service outage. The strict agent gave an error. The graceful agent still gave the rain warning and the cached price marked as 20 hours old. With the main model and weather down it gave short advice from the backup model. With both models down it still passed on the live rain warning from a fixed template. Then it added a basic tip and the helpline. The weather line needs no model so the core function survived even the worst case.

### 6.4 Try These Changes Yourself

1. Refuse to show a cached price older than 48 hours.
2. Add a scenario where everything is down and decide the reply.
3. Print a note when the agent returns to full service.

---

## 7. Common Mistakes

These mistakes turn small outages into total ones.

### 7.1 Mistakes Teams Make

- Failing the whole reply when one part fails.
- No cached copies of key data.
- Showing cached data as if it were live.
- No backup model.
- Not deciding which help matters most.
- Staying reduced after parts recover.

> **Golden Rule**
> 
> Show the age of any cached data you use. A price from yesterday is useful only when the user knows it is from yesterday.

---

## 8. Interview Questions

These questions check whether you understand graceful degradation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is graceful degradation? | Giving reduced but useful service when parts fail. |
| What is a fallback? | A simpler source used when the main one fails. |
| What should a cached answer show? | Its age. |
| What is the core function? | The most important help the agent must keep giving. |
| What if no model works? | Fixed tips and a way to reach people. |
| What is load shedding? | Turning off extras to protect the core when busy. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plan service levels ahead.
- Give each part a fallback.
- Protect the core function.
- Show the age of cached data.
- Return to full service quickly.

### 9.2 What Comes Next

Sometimes the whole process dies. The next lesson **Recovery After Process Crashes** covers getting back on track.

