# Conditional Workflow Pattern

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-conditional-workflow-pattern

Real processes do not treat every input the same way. A group of eleven needs two boats while a couple needs one. Foreign guests need extra paperwork. A red weather alert cancels the trip. The **conditional workflow pattern** adds these branches to a workflow. A condition is checked on a known value and the run takes one branch or another. The branches then join again at a merge point so the rest of the workflow stays shared.

![A conditional workflow. An LLM step extracts the booking. Then a weather alert check branches three ways. Red offers another date and stops. Orange changes an overnight trip to a day cruise. None keeps the trip type. The orange and none branches merge and the workflow carries on](../images/aad-conditional-workflow-pattern/overview.png)

*The LLM extracts the facts. Code checks a condition and picks the branch. Two branches merge and one exits early.*

This lesson shows why conditions belong in code and not in a long prompt. You will learn how to keep branches from turning into a maze and how to test that every branch really works. A Python example then runs three bookings through a set of branches and reports which branches were never taken.

---

## 1. Understanding Conditional Workflows

These words describe the parts of a workflow with branches.

- **Condition:** A check on a value such as a weather alert or a guest count.
- **Branch:** The path the run takes when a condition gives one particular answer.
- **Merge point:** The step where branches join again and the workflow carries on as one.
- **Early exit:** A branch that ends the run on purpose such as a cancelled trip.
- **Default branch:** The path taken by a value nobody expected. It should be safe and visible.
- **Decision table:** A list of conditions and their actions kept as data instead of nested code.
- **Branch coverage:** A count of how many times each branch ran in tests or in production.

> 💡 **Think of It Like This**
> 
> Think of the conductor on a water transport ferry at the Alappuzha boat jetty. A student shows a pass and pays a concession fare. Someone with a bicycle pays a luggage charge. Senior citizens are given a seat near the door.
> 
> The conductor does not guess. Each check is a simple rule on something he can see. And everyone ends up on the same ferry going to the same stop.
> 
> **Each check is a condition. The different fares are branches. Everyone boarding the same ferry is the merge point.**

---

## 2. A Real Story: Forty Rules in One Prompt

Alappuzha is famous for its backwaters and the houseboats that cruise them. In the monsoon months weather alerts change from day to day.

### 2.1 The Setup

Thomas Kurian runs six houseboats out of Alappuzha. Each boat sleeps eight guests. His booking assistant read enquiries on WhatsApp and email and wrote confirmations. The rules lived in its prompt. Thomas follows a simple weather rule of his own. No cruise on a red alert and day cruises only on an orange alert. Foreign guests need a Form C filed with their passport and visa details within 24 hours of arrival. This rule applies to every place in India that hosts foreign guests.

### 2.2 What Went Wrong

The prompt grew to about forty rules over two seasons. One July week the assistant confirmed an overnight cruise on an orange alert day. It put a group of eleven friends on one boat. The same group was from Germany and the assistant never asked for their passport details. The local police station called Thomas the next day about the missing Form C. Each time he added a line to the prompt to fix one rule another rule seemed to slip.

![Comparison of two builds. Forty rules in one prompt confirmed an overnight cruise on an orange alert day and put 11 guests on a boat for 8 and never asked German guests for Form C details. Branches in code checked the weather first with an early exit on red and worked out the boat count and added a Form C step for foreign guests and tested every branch](../images/aad-conditional-workflow-pattern/prompt-vs-branches.png)

*The rules did not change. Moving them into branches made every rule run every time.*

### 2.3 Moving the Rules Into Branches

A developer from Kochi rebuilt the assistant over two weekends.

> 💡 **Step by Step**
> 
> - The LLM step only reads the enquiry and returns fields. Guests and foreign or not and children under five and trip type and date.
> - Code checks the weather alert first. Red exits early with an offer of another date. Orange turns an overnight trip into a day cruise.
> - Code divides the guests by the boat capacity and books more boats when needed.
> - Foreign guests send the run through a Form C step that collects passport and visa details.
> - Children under five add small life jackets to the boat checklist.
> - All branches merge before pricing and the LLM writes the confirmation from the final facts.

---

## 3. Who Decides the Branch

The most important choice in a conditional workflow is who decides which branch to take. The answer is almost always code.

| Fact | Who Finds It | Who Decides the Branch |
|---|---|---|
| Number of guests | The LLM reads it from the message | Code compares it with boat capacity |
| Foreign guests or not | The LLM reads it from the message | Code adds the Form C step |
| Weather alert | A tool reads the forecast | Code applies the alert rule |
| Trip date | The LLM reads it from the message | Code looks up the alert for that date |

The LLM is good at turning a messy message into clean fields. Code is good at applying a rule the same way every time. Keep each on its own side. When the branch depends on the meaning of free text rather than a clear value you need a classifier. That case is covered in **Routing and Classification**.

> **Golden Rule**
> 
> Let the LLM extract the facts and let code choose the branch. A rule written in a prompt is a suggestion. A rule written in code is a rule.

---

## 4. Branch and Merge Without a Maze

Branches multiply fast. Three yes or no conditions can already make eight different paths. A few habits keep them under control.

![Branch and merge after the weather check. More than 8 guests leads to booking more boats and otherwise one boat. Both merge into a foreign guests check. Yes leads to collecting Form C details and no leads to ID at check in. Both merge into price and confirm](../images/aad-conditional-workflow-pattern/branch-merge.png)

*Each condition branches and merges at once. The next condition starts from one shared point.*

These habits keep the paths readable.

- **Merge quickly:** Each branch should do its small job and join the main path again.
- **Checks in a row:** Independent conditions should follow one another and not sit inside each other.
- **Blocking checks first:** A condition that can stop the run such as a red alert goes before any work is done.
- **A safe default:** An unknown value such as a missing forecast should hold the booking and tell a person.
- **Named branches:** Give every branch a name so traces and counts can refer to it.

---

## 5. Decision Tables

When conditions combine it is clearer to write them as a table. The workflow reads the table and code stays short.

| Alert | Trip Asked For | Action |
|---|---|---|
| Red | Any | No cruise. Offer another date |
| Orange | Overnight | Change to a day cruise |
| Orange | Day | Go ahead |
| None or yellow | Any | Go ahead |
| Unknown | Any | Hold and ask a person |

A table like this can be read by Thomas himself. He can change a rule without touching code. It also makes missing cases easy to see because every combination needs a row.

---

## 6. Test Every Branch

A branch that never runs in testing is a branch you do not know works. Count how often each branch runs and look at the ones with zero.

- **One test per branch:** Write at least one input that should take each branch.
- **Counts in production:** Log the branch name on every run and watch the counts each week.
- **Zero counts:** A branch with no runs in a month is either dead code or a rule nobody tested.
- **Sudden jumps:** A branch that suddenly runs ten times more often can point to bad input or a broken extract step.

---

## 7. Build the Booking Branches in Python

This example runs three bookings through the houseboat workflow. It records every branch it takes. At the end it prints branch coverage and names the branch no booking reached.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import math
import re
from collections import Counter

ALERTS = {"12 Jul": "red", "13 Jul": "orange", "14 Jul": "none"}
BOAT_CAPACITY = 8
RATES = {"day": 9000, "overnight": 16000}
BRANCHES = ["weather_red", "weather_orange", "weather_ok", "weather_unknown",
            "one_boat", "more_boats", "form_c", "no_form_c", "small_jackets", "no_small_jackets"]
TAKEN = Counter()

BOOKINGS = {
    "B-1": "Family of 4 from Pune with kids aged 3 and 7. Overnight cruise on 14 Jul.",
    "B-2": "Group of 11 friends from Germany. Overnight cruise on 13 Jul.",
    "B-3": "Couple from Kochi. Day cruise on 12 Jul.",
}


def llm_extract(text):
    ages = [int(a) for a in re.findall(r"\b(\d)\b", text.split("aged")[1])] if "aged" in text else []
    return {
        "guests": 2 if text.startswith("Couple") else int(re.search(r"of (\d+)", text).group(1)),
        "foreign": "Germany" in text,
        "kids_under_5": sum(1 for a in ages if a < 5),
        "trip": "overnight" if "Overnight" in text else "day",
        "date": re.search(r"on (\d+ \w+)", text).group(1),
    }


def take(branch, note):
    TAKEN[branch] += 1
    return f"{branch:<16} {note}"


def run(text):
    b = llm_extract(text)
    steps = [f"extract          {b}"]
    alert = ALERTS.get(b["date"], "unknown")
    if alert == "red":
        steps.append(take("weather_red", "no cruise on a red alert so offer another date"))
        return steps, "RESCHEDULE"
    if alert == "orange" and b["trip"] == "overnight":
        b["trip"] = "day"
        steps.append(take("weather_orange", "overnight changed to a day cruise"))
    elif alert == "unknown":
        steps.append(take("weather_unknown", "no forecast yet so hold the booking"))
        return steps, "HOLD"
    else:
        steps.append(take("weather_ok", "no alert" if alert == "none" else f"{alert} alert allows a {b['trip']} cruise"))

    boats = math.ceil(b["guests"] / BOAT_CAPACITY)
    if boats > 1:
        steps.append(take("more_boats", f"{b['guests']} guests so {boats} boats"))
    else:
        steps.append(take("one_boat", f"{b['guests']} guests fit in one boat"))

    if b["foreign"]:
        steps.append(take("form_c", "foreign guests so collect passport and visa for Form C"))
    else:
        steps.append(take("no_form_c", "Indian guests so ID at check in"))

    if b["kids_under_5"]:
        steps.append(take("small_jackets", f"{b['kids_under_5']} child under 5 so load small life jackets"))
    else:
        steps.append(take("no_small_jackets", "standard life jackets only"))

    price = boats * RATES[b["trip"]]
    steps.append(f"price            {boats} x Rs {RATES[b['trip']]:,} = Rs {price:,}")
    return steps, "CONFIRM"


for bid, text in BOOKINGS.items():
    steps, result = run(text)
    print(f"== {bid}  {text}")
    for s in steps:
        print(f"  {s}")
    print(f"  RESULT {result}")
    print()

print("Branch coverage")
for name in BRANCHES:
    print(f"  {name:<17} {TAKEN[name]}")
print(f"  never taken: {', '.join(n for n in BRANCHES if not TAKEN[n])}")
```

### 7.2 What You Will See

Save the file as `booking_branches.py` and run `python booking_branches.py`.

```text
== B-1  Family of 4 from Pune with kids aged 3 and 7. Overnight cruise on 14 Jul.
  extract          {'guests': 4, 'foreign': False, 'kids_under_5': 1, 'trip': 'overnight', 'date': '14 Jul'}
  weather_ok       no alert
  one_boat         4 guests fit in one boat
  no_form_c        Indian guests so ID at check in
  small_jackets    1 child under 5 so load small life jackets
  price            1 x Rs 16,000 = Rs 16,000
  RESULT CONFIRM

== B-2  Group of 11 friends from Germany. Overnight cruise on 13 Jul.
  extract          {'guests': 11, 'foreign': True, 'kids_under_5': 0, 'trip': 'overnight', 'date': '13 Jul'}
  weather_orange   overnight changed to a day cruise
  more_boats       11 guests so 2 boats
  form_c           foreign guests so collect passport and visa for Form C
  no_small_jackets standard life jackets only
  price            2 x Rs 9,000 = Rs 18,000
  RESULT CONFIRM

== B-3  Couple from Kochi. Day cruise on 12 Jul.
  extract          {'guests': 2, 'foreign': False, 'kids_under_5': 0, 'trip': 'day', 'date': '12 Jul'}
  weather_red      no cruise on a red alert so offer another date
  RESULT RESCHEDULE

Branch coverage
  weather_red       1
  weather_orange    1
  weather_ok        1
  weather_unknown   0
  one_boat          1
  more_boats        1
  form_c            1
  no_form_c         1
  small_jackets     1
  no_small_jackets  1
  never taken: weather_unknown
```

### 7.3 How the Code Works

1. **llm_extract.** The stand in for the LLM step. It turns each message into guests and foreign and children and trip and date.
2. **take.** Records the branch name in `TAKEN` and returns a line for the trace.
3. **run.** Checks the weather first with early exits for red and unknown. Then it runs the boat and Form C and life jacket checks one after another.
4. **price.** The merge point. Every booking that was not stopped reaches it with the final trip type and boat count.
5. **Branch coverage.** Lists every branch with its count and names the ones that never ran.

Look at the coverage list. The unknown weather branch never ran because every date had a forecast. That branch needs its own test before it is trusted.

### 7.4 Try These Changes Yourself

1. Add a booking for 15 Jul and watch the unknown weather branch run.
2. Move the alert rules into a dictionary like the decision table and read it inside `run`.
3. Add a branch that asks for a cook on board when the trip is overnight.

---

## 8. Common Mistakes

Conditional workflows go wrong in a few familiar ways.

### 8.1 Mistakes Teams Make

- Writing business rules into the prompt and hoping the model applies each one.
- Letting the model choose the branch when a clear value is already available.
- Nesting conditions inside each other until nobody can follow the paths.
- Having no safe path for values nobody expected.
- Running blocking checks late so work is wasted before the run stops.
- Never checking which branches have zero runs.

> **Golden Rule**
> 
> Every branch needs a name and a test and a count. A branch without all three is a guess.

---

## 9. Interview Questions

These questions check whether you can design branches that stay reliable.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a conditional workflow? | A workflow that takes different branches based on a checked value and then merges them. |
| Who should decide the branch? | Code. The LLM only extracts the values the condition uses. |
| Why put blocking checks first? | So the run stops before spending calls or doing work. |
| What is a decision table? | Conditions and actions kept as data so rules are easy to read and change. |
| What should a default branch do? | Take a safe action such as holding the item and telling a person. |
| What is branch coverage? | A count of runs per branch. Zero counts show untested paths. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Conditions check known values and send the run down named branches.
- The LLM extracts facts and code applies the rules.
- Branches should merge quickly and blocking checks should come first.
- Decision tables keep growing rule sets readable.
- Count runs per branch and test any branch with zero runs.

### 10.2 What Comes Next

Sometimes the branch depends on what a message means rather than on a clear value. The next lesson **Routing and Classification** shows how to classify inputs and send each one to the right handler.

