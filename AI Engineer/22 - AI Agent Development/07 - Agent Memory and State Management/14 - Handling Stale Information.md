# Handling Stale Information

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-stale-information

A memory can be stored correctly and still be wrong today. Roads close and prices go up and people move house. The agent learned each fact at some moment and the world kept changing after that. An agent that treats every stored fact as true forever will sooner or later act on something that stopped being correct days ago. Handling stale information means knowing how old each fact is and checking it again before it matters.

![When a fact is needed the agent checks whether it is fresh with no alert since. A fresh fact is used. Otherwise the agent checks whether a live check is possible. When one is it checks again and saves the new value and uses it. Without one it uses the fact with its age and asks the user to confirm](../images/aad-handling-stale-information/overview.png)

*Fresh facts are used. Stale ones are checked again or shown with their age.*

This lesson explains why every stored fact needs a date and a freshness window that suits its kind. You will see how alerts and events can make a fact stale before its window ends. You will also learn what to say when no fresh value is available. At the end you will build a trip planner in Python that refuses to trust old road reports. The lesson before this one deleted memory that had outlived its use. This one is about memory you keep but must not trust blindly.

---

## 1. Understanding Stale Information

These words describe how an agent judges the age of what it knows.

- **Stale fact:** A stored fact that may no longer be true because time has passed or something changed.
- **Seen at:** The time the fact was observed. Every fact should carry it.
- **Freshness window:** How long a kind of fact can be trusted. Hours for road status and months for a guest's preference.
- **Live check:** A tool call that fetches the current value from its source.
- **Invalidation event:** Something that happens and ages a group of facts in one go. A snowfall alert is one.
- **Caveat:** A short note in the reply that says how old a fact is when it could not be checked.

> 💡 **Think of It Like This**
> 
> Think of an experienced taxi driver in Leh. He remembers that a guest from Delhi likes the front seat and that the guest hates long stops. He trusts that for years.
> 
> Road news is different. Every morning before a trip over Khardung La he calls the army post to ask about the pass. Last week's news means nothing to him. If he hears of a snowfall alert he calls again even if he checked an hour ago.
> 
> **The guest's seat preference has a long freshness window. Road status has a window of a few hours. The morning call is a live check. The snowfall alert is an invalidation event.**

---

## 2. A Real Story: The Pass That Closed Overnight

Ladakh roads change with the weather. A pass that is open in the evening can be shut by snow before dawn.

### 2.1 The Setup

A travel agency in Leh runs a trip agent that plans tours for its guests. It stores facts it learns from calls and messages. Road status and camp rates and permit rules and guest preferences all go into the same memory. In October a group of six from Pune asked for a Nubra Valley trip the next day.

### 2.2 What Went Wrong

The agent said Khardung La was open. That fact had been saved nine days earlier. It quoted the Nubra camp at Rs 4,500 a night. That rate had been saved in June. Snow had closed the pass the night before. The group's taxi was turned back at the South Pullu checkpoint and they lost a day of a short holiday. When they finally reached the camp the rate was Rs 5,200. Agency owner Stanzin Dorjey spent the evening calming the group.

![A trip chat. Six guests from Pune ask for a Nubra plan for tomorrow. The agent says Khardung La is open and the camp is Rs 4,500 a night. Alerts say the road status was nine days old and snow closed the pass and the camp rate was from June and is now Rs 5,200](../images/aad-handling-stale-information/trip-chat.png)

*Both facts were stored correctly. Both had stopped being correct.*

### 2.3 Checking Age Before Use

The team gave every fact a seen at time and a freshness window for its kind. The agent now checks both before it uses a fact.

> 💡 **Step by Step**
> 
> - Every fact is saved with its source and the hour it was observed.
> - Road status can be trusted for six hours. Camp rates for a month. Permit rules for six months. Preferences for a year.
> - The Khardung La fact is nine days old. A call to the road status tool shows the pass is closed.
> - The camp rate is four months old. A live check returns Rs 5,200.
> - A snowfall alert came in an hour ago for the Wari La road. That fact is only three hours old but the alert makes it stale.
> - Wari La has no live source. The reply gives its age and asks the guest to confirm with the checkpoint.

---

## 3. Every Fact Needs a Date

A fact without a date cannot be judged. Store when it was seen and where it came from with every value.

| Kind of Fact | Freshness Window | Why |
|---|---|---|
| Road and weather status | A few hours | Changes overnight |
| Prices and rates | About a month | Change with seasons and price lists |
| Stock and seat availability | Minutes | Others are buying at the same time |
| Rules and permit steps | A few months | Change rarely but do change |
| Personal preferences | About a year | Stable but people do change |
| Identity facts such as a name | Until the person says otherwise | Rarely change |

Some facts should not be stored at all. Stock and seat counts change so fast that it is better to fetch them every time. **Why AI Agents Need Memory** gave the rule that facts about the world are fetched fresh while facts about the user are remembered. Freshness windows handle the middle ground.

> **Golden Rule**
> 
> Store the time and the source with every fact. A fact with no date can never be judged as fresh or stale.

---

## 4. Events That Make Memory Stale

Time is not the only thing that ages a fact. Some events make whole groups of facts stale at once.

![Road status facts are hit by a snowfall alert. Hotel rate facts are hit by an updated price list. The address fact is hit when a guest says we moved. All of these are marked stale and checked before use](../images/aad-handling-stale-information/events.png)

*An alert or an update marks related facts stale even if they are only minutes old.*

- **Alerts:** A weather or traffic alert marks every road fact in its area as stale.
- **New versions:** A new price list or rule book marks the old rates or rules as stale.
- **User statements:** A guest who says they moved makes the stored address stale at once.
- **Failed actions:** A booking that fails at a stored rate is a sign the rate is out of date.

Subscribe the agent to the events that matter for its facts. Each event should mark the related facts with the time of the event. The freshness check then treats them as stale.

Many stores help with this directly. Redis keys and MongoDB TTL indexes can expire fast changing values on their own. Vector stores let you save a seen at field as metadata and filter on it during search. Some memory libraries such as Graphiti from Zep store when a fact became valid and when it stopped being valid. A newer fact then marks the old one invalid instead of silently overwriting it.

---

## 5. When No Live Check Exists

Sometimes there is no live source or the source is down. The agent then has three honest choices.

| Choice | When to Use It | Example |
|---|---|---|
| Use it with its age | The fact is probably still right and the stakes are low | Wari La was open as of 3 hours ago. Please confirm at the checkpoint |
| Ask the user | The user may know better | Is your phone number still the same? |
| Refuse to act on it | Acting on a wrong value would cause harm | I cannot confirm the pass is open so I will not book the taxi yet |

> **Golden Rule**
> 
> Never present an old fact as current. When a fact cannot be checked say how old it is.

---

## 6. Build Freshness Checks in Python

This example plans the Nubra trip from memory twice. The first plan trusts every fact. The second checks age and alerts and refreshes what it can.

### 6.1 The Full Code

```python
NOW = 240

FRESH_FOR = {"road": 6, "hotel_rate": 24 * 30, "permit_rule": 24 * 180, "preference": 24 * 365}

MEMORY = [
    {"key": "Khardung La road", "kind": "road", "value": "open", "seen": NOW - 9 * 24, "source": "traffic police post"},
    {"key": "Nubra camp rate", "kind": "hotel_rate", "value": "Rs 4,500 a night", "seen": NOW - 24 * 120, "source": "camp owner in June"},
    {"key": "Nubra visit rules", "kind": "permit_rule", "value": "register online a day before", "seen": NOW - 24 * 40, "source": "district portal"},
    {"key": "Guest prefers", "kind": "preference", "value": "no shared jeeps", "seen": NOW - 24 * 200, "source": "guest chat"},
    {"key": "Chang La road", "kind": "road", "value": "open", "seen": NOW - 2, "source": "traffic police post"},
    {"key": "Wari La road", "kind": "road", "value": "open", "seen": NOW - 3, "source": "traffic police post"},
]

LIVE = {
    "Khardung La road": "closed after snowfall",
    "Nubra camp rate": "Rs 5,200 a night",
}
EVENTS = [{"hour": NOW - 1, "type": "snowfall alert", "affects": "Wari La road"}]


def age(fact):
    return NOW - fact["seen"]


def show(hours):
    return f"{hours} hours" if hours < 48 else f"{hours // 24} days"


def is_stale(fact):
    if age(fact) > FRESH_FOR[fact["kind"]]:
        return "too old"
    for ev in EVENTS:
        if ev["affects"] == fact["key"] and ev["hour"] > fact["seen"]:
            return f"{ev['type']} after it was seen"
    return None


def trusting_answer(memory):
    return {f["key"]: f["value"] for f in memory}


def careful_answer(memory):
    answer, notes = {}, []
    for f in memory:
        reason = is_stale(f)
        if not reason:
            answer[f["key"]] = f["value"]
            notes.append(f"{f['key']}: fresh at {show(age(f))} old")
            continue
        if f["key"] in LIVE:
            new = LIVE[f["key"]]
            answer[f["key"]] = new
            notes.append(f"{f['key']}: {reason} so checked again and found {new}")
            f.update(value=new, seen=NOW, source="live check")
        else:
            answer[f["key"]] = f"{f['value']} as of {show(age(f))} ago so please confirm"
            notes.append(f"{f['key']}: {reason} and no live check so the reply says how old it is")
    return answer, notes


print("Plan for a Nubra trip tomorrow")
print()
print("Trusting memory as it is")
for k, v in trusting_answer(MEMORY).items():
    print(f"  {k:<18} {v}")
print()
answer, notes = careful_answer([dict(f) for f in MEMORY])
print("Checking freshness before use")
for k, v in answer.items():
    print(f"  {k:<18} {v}")
print()
for line in notes:
    print(f"  why  {line}")
```

### 6.2 What You Will See

Save the file as `stale_facts.py` and run `python stale_facts.py`.

```text
Plan for a Nubra trip tomorrow

Trusting memory as it is
  Khardung La road   open
  Nubra camp rate    Rs 4,500 a night
  Nubra visit rules  register online a day before
  Guest prefers      no shared jeeps
  Chang La road      open
  Wari La road       open

Checking freshness before use
  Khardung La road   closed after snowfall
  Nubra camp rate    Rs 5,200 a night
  Nubra visit rules  register online a day before
  Guest prefers      no shared jeeps
  Chang La road      open
  Wari La road       open as of 3 hours ago so please confirm

  why  Khardung La road: too old so checked again and found closed after snowfall
  why  Nubra camp rate: too old so checked again and found Rs 5,200 a night
  why  Nubra visit rules: fresh at 40 days old
  why  Guest prefers: fresh at 200 days old
  why  Chang La road: fresh at 2 hours old
  why  Wari La road: snowfall alert after it was seen and no live check so the reply says how old it is
```

### 6.3 How the Code Works

1. **FRESH_FOR.** The freshness window in hours for each kind of fact.
2. **MEMORY.** Six stored facts with their kind and value and the hour they were seen and their source.
3. **LIVE and EVENTS.** What a live check returns today and the alerts that have arrived.
4. **is_stale.** Returns a reason when a fact is past its window or an alert came after it was seen.
5. **careful_answer.** Uses fresh facts and refreshes stale ones it can check. It adds the age to stale ones it cannot.

### 6.4 Try These Changes Yourself

1. Add a live value for Wari La and see the caveat disappear.
2. Set the road window to 240 hours and watch the closed pass slip through again.
3. Add an event for an updated rate card and check that a fresh camp rate is still checked again.

---

## 7. Common Mistakes

Stale facts cause trouble because they look exactly like fresh ones.

### 7.1 Mistakes Teams Make

- Storing facts with no time or source.
- Using one freshness window for every kind of fact.
- Ignoring alerts that should mark facts as stale.
- Storing fast changing values such as stock that should be fetched every time.
- Showing an old fact as if it were current.
- Refreshing a fact but never saving the new value and time.

> **Golden Rule**
> 
> Fast changing facts need short windows and a live check. Slow changing facts can live longer but still need a date.

---

## 8. Interview Questions

These questions check whether you can stop an agent from acting on old facts.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is stale information? | A stored fact that may no longer be true because time passed or something changed. |
| What should be stored with every fact? | The value and the time it was seen and its source. |
| How long should a fact be trusted? | It depends on its kind. Hours for road status and a year for preferences. |
| What is an invalidation event? | Something like an alert or a revised rate card that ages related facts in one go. |
| What if there is no live source? | Use it with its age or ask the user or refuse to act when the risk is high. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every fact carries its source and when it was observed.
- Each kind of fact has its own freshness window.
- Alerts and updates can make facts stale before their window ends.
- Refresh stale facts with a live check and save the new value.
- When a fact cannot be checked say how old it is.

### 9.2 What Comes Next

Fresh facts are useless if they reach the wrong person. The next lesson **Memory Isolation Between Users** shows how to keep each user's memory away from all other users.

