# Governance and Cost Controls

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-governance-and-cost-controls

Once agents are easy to build they spread fast. Every team wants one and every team picks the biggest model to be safe. A bulk job runs overnight with no limit. Someone pastes student records into a model that was never approved for personal data. At the end of the month the bill is twice the plan and nobody can say which agents were worth it. **Governance and cost controls** give agent use a set of rules and limits. New use cases are registered and reviewed by risk tier. Each class of data has a list of models allowed to see it. Each team has a budget with steps. First the owner is warned and then large calls are downgraded to a cheaper model. Finally new calls stop. Spend and value are reviewed every month.

![A new use case is registered and reviewed by risk tier. Allowed models depend on the kind of data. Budgets warn and downgrade and stop. Spend and value are reviewed monthly](../images/aad-governance-and-cost-controls/overview.png)

*Freedom to build inside clear limits.*

This lesson covers the governance pieces and the cost levers. A Python example then runs a month of agent use for a school group with and without controls.

---

## 1. Understanding Governance and Cost

These words describe keeping agent use safe and affordable.

- **Governance:** The rules and reviews that decide how AI may be used.
- **Use case register:** A list of every approved purpose for agents.
- **Risk tier:** How much harm a use case could cause such as low or high.
- **Data class:** A label like internal or student that decides allowed models.
- **Budget ladder:** Warn and downgrade and stop at rising levels of spend.
- **Chargeback:** Billing each team for its own agent costs.

> 💡 **Think of It Like This**
> 
> Think of the office of a school group in Hardoi that manages photocopy and travel spending. New expenses go in a register and big ones need the principal's approval. Exam papers may be copied only on the locked machine.
> 
> Each department has a monthly allowance. Near the limit the accountant sends a note. Past it colour copies stop and only black and white are allowed.
> 
> **The register is the use case register. The locked machine is a model allowed for sensitive data. Black and white copies past the limit are the downgrade step.**

---

## 2. A Real Story: The Doubled Bill

Hardoi is a district in central Uttar Pradesh between Lucknow and Shahjahanpur. It has a large number of government and private schools.

### 2.1 The Setup

A school group in Hardoi let teams build agents for lesson plans and exam questions and report remarks. Any team could pick any model. Chairman Rajesh Awasthi liked the new tools. Finance head Seema Dixit only saw the bill at the end of the month.

### 2.2 What Went Wrong

The lesson plan agent used the largest model even for simple worksheets. The exam team ran a bulk job one night that made three hundred large calls. A teacher pasted student marks with names into a general model to write report remarks.

The month's bill was double the plan. The parents association complained about student data.

![Teams launched agents freely. The largest model was used for every task. An overnight bulk job had no cap. The bill doubled and student data leaked](../images/aad-governance-and-cost-controls/bill.png)

*No rules and no limits.*

### 2.3 Rules and Limits

Seema worked with the IT team to add governance.

> 💡 **Step by Step**
> 
> - Every agent use case was registered with a risk tier.
> - High risk uses like report remarks needed a review first.
> - Student data could go only to a private model.
> - Each team got a monthly budget with warn and downgrade and stop steps.
> - Large model calls were capped at sixty a day per team.
> - Spend and value were reviewed together every month.

---

## 3. Pieces of Governance

Governance is a few simple rules applied every time.

| Piece | What It Does |
|---|---|
| Use case register | Lists what agents are used for and by whom |
| Risk tiers | Decide how much review a use case needs |
| Model allow list | Says which models may see which data |
| Data rules | Keep personal data in approved models only |
| Review board | Approves high risk uses and settles questions |

> **Golden Rule**
> 
> Decide which models may see personal data before anyone builds. One paste into the wrong model cannot be undone.

### 3.1 Where the Rules Are Enforced

A rule written in a policy document does nothing on its own. In practice every model call in the company goes through one **AI gateway**. This is a proxy that sits between agents and model providers. Each team gets its own key for the gateway and never sees the provider keys. The gateway knows which team made each call. It can check the model against the allow list for that data class and count spend against the team budget. It can also apply rate limits and log every call for the cost report. Open source gateways such as LiteLLM and the gateway products of the large cloud providers offer per team keys and budgets and rate limits. Teams can still build freely because the limits live in one shared place and not in each agent.

The data class has to be known at call time for the allow list to work. Teams usually tag requests with the class of the data they carry. A scanner in the gateway then checks for obvious personal data such as roll numbers and phone numbers as a second line of defence. In India the Digital Personal Data Protection Act 2023 treats data about children with extra care. Student records in a school group are exactly the kind of data that needs an approved model and a reviewed use case. Many companies also align their review process with published frameworks such as the NIST AI Risk Management Framework or the ISO/IEC 42001 standard for AI management systems.

---

## 4. The Budget Ladder

Hard stops alone cause outages. Steps give time to react.

![At 80 percent of budget warn the owner. At 100 percent downgrade the model. At 120 percent stop new calls](../images/aad-governance-and-cost-controls/ladder.png)

*Slow down before you stop.*

| Level | Action |
|---|---|
| 80 percent | Warn the team owner |
| 100 percent | Send large model calls to a smaller model |
| 120 percent | Refuse new calls until the owner raises the budget |

---

## 5. Cost Levers

Most savings come from a few levers.

- **Right sized models:** Small models for simple tasks.
- **Daily caps:** Limits on large calls and bulk jobs.
- **Output limits:** A maximum length for each answer.
- **Response caching:** Reuse stored answers to repeated questions instead of calling the model again.
- **Batch APIs:** Large providers such as OpenAI and Anthropic offer a batch mode at roughly half the normal price for jobs that can wait hours for results. An overnight bulk job is the natural fit.
- **Prompt caching:** Providers charge less for a long prompt prefix such as a system prompt or a syllabus that is reused across calls. Keep the fixed part at the start of the prompt so it can be cached.
- **Chargeback:** Teams that pay their own bill spend with care.
- **Value review:** Stop agents that cost more than they save.

---

## 6. Governance and Cost in Python

This example prints a use case register and then simulates a month for two teams. Lesson plans need forty large calls a day. On day 12 the exam team runs three hundred large calls. On day 20 someone sends student data to the large model. Without controls everything runs. With controls a daily cap downgrades the bulk job and the student data request is blocked. The lesson plan team is warned and then downgraded near the month end.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Prices per thousand tokens are made up figures.

```python
import random
from collections import Counter

PRICE = {"large": 6.0, "small": 0.8, "private-small": 1.2}
ALLOWED = {"internal": {"large", "small"}, "student": {"private-small"}}
BUDGET = {"lesson-plans": 30000, "exam-bot": 12000}
LARGE_CALLS_PER_DAY = 60

USE_CASES = [
    ("lesson plan drafts", "low", "approved"),
    ("exam question bank", "medium", "approved"),
    ("student report remarks", "high", "pending review"),
]


class Controller:
    def __init__(self):
        self.spent = Counter()
        self.large_today = Counter()
        self.once = set()
        self.events = []
        self.refused = Counter()
        self.downgraded = Counter()

    def log_once(self, key, text):
        if key not in self.once:
            self.once.add(key)
            self.events.append(text)

    def new_day(self):
        self.large_today.clear()

    def request(self, day, team, model, data_class, tokens):
        if model not in ALLOWED[data_class]:
            self.refused[team] += 1
            self.log_once(("data", team), f"day {day:>2} {team}: {model} model not allowed for {data_class} data")
            return 0.0
        limit = BUDGET[team]
        if self.spent[team] >= 1.2 * limit:
            self.refused[team] += 1
            self.log_once(("hard", team), f"day {day:>2} {team}: 120 percent of budget so new calls refused")
            return 0.0
        if model == "large" and self.spent[team] >= limit:
            model = "small"
            self.downgraded[team] += 1
            self.log_once(("down", team), f"day {day:>2} {team}: budget used so large calls now go to small")
        if model == "large" and self.large_today[team] >= LARGE_CALLS_PER_DAY:
            model = "small"
            self.downgraded[team] += 1
            self.log_once(("cap", team, day), f"day {day:>2} {team}: over {LARGE_CALLS_PER_DAY} large calls today so rest go to small")
        if self.spent[team] >= 0.8 * limit:
            self.log_once(("warn", team), f"day {day:>2} {team}: 80 percent of budget used so owner warned")
        if model == "large":
            self.large_today[team] += 1
        cost = tokens / 1000 * PRICE[model]
        self.spent[team] += cost
        return cost


def month(controlled):
    rng = random.Random(11)
    ctl = Controller()
    total = 0.0

    def go(day, team, model, data_class, tokens):
        if controlled:
            return ctl.request(day, team, model, data_class, tokens)
        return tokens / 1000 * PRICE[model]

    for day in range(1, 31):
        ctl.new_day()
        for _ in range(40):
            total += go(day, "lesson-plans", "large", "internal", rng.randint(3000, 6000))
        for _ in range(20):
            total += go(day, "exam-bot", "small", "internal", rng.randint(2000, 4000))
        if day == 12:
            for _ in range(300):
                total += go(day, "exam-bot", "large", "internal", 8000)
        if day == 20:
            total += go(day, "lesson-plans", "large", "student", 2000)
    return total, ctl


def main():
    print("Use case register")
    for name, risk, status in USE_CASES:
        print(f"  {name:<24} risk {risk:<6} {status}")
    print()
    free, _ = month(controlled=False)
    print(f"Month with no controls  Rs {free:>7,.0f}  and student data sent to a general model")
    spent, ctl = month(controlled=True)
    print(f"Month with controls     Rs {spent:>7,.0f}")
    print()
    print("Control events")
    for e in ctl.events:
        print("  " + e)
    print()
    for team in BUDGET:
        print(f"  {team:<13} spent Rs {ctl.spent[team]:>7,.0f} of Rs {BUDGET[team]:,}"
              f"  downgraded {ctl.downgraded[team]:>3}  refused {ctl.refused[team]:>3}")


main()
```

### 6.2 What You Will See

Save the file as governance_costs.py and run `python governance_costs.py`.

```text
Use case register
  lesson plan drafts       risk low    approved
  exam question bank       risk medium approved
  student report remarks   risk high   pending review

Month with no controls  Rs  48,288  and student data sent to a general model
Month with controls     Rs  36,184

Control events
  day 12 exam-bot: over 60 large calls today so rest go to small
  day 20 lesson-plans: large model not allowed for student data
  day 23 lesson-plans: 80 percent of budget used so owner warned
  day 28 lesson-plans: budget used so large calls now go to small

  lesson-plans  spent Rs  30,339 of Rs 30,000  downgraded  90  refused   1
  exam-bot      spent Rs   5,845 of Rs 12,000  downgraded 240  refused   0
```

### 6.3 How the Code Works

1. **ALLOWED.** Models allowed for each kind of data.
2. **BUDGET and LARGE_CALLS_PER_DAY.** Monthly limits and the daily cap.
3. **Controller.request.** Checks data rules and the budget ladder and the daily cap.
4. **log_once.** Writes each control event once instead of on every call.
5. **month.** Runs thirty days with or without controls.

Look at the totals. The month dropped from about Rs 48000 to about Rs 36000. Most of the saving came from 240 bulk calls on day 12 that went to the small model. The student data request was blocked. Lesson plans got a warning on day 23 and was downgraded on day 28 instead of being cut off.

### 6.4 Try These Changes Yourself

1. Lower the lesson plan budget and watch the stop step fire.
2. Add a value score per team and flag teams that cost more than they save.
3. Allow the private model for student data and send the day 20 call there.

---

## 7. Common Mistakes

These mistakes make agent spending and risk hard to control.

### 7.1 Mistakes Teams Make

- No register of agent purposes.
- Any model allowed for any data.
- Budgets that only stop with no warning.
- No cap on bulk jobs.
- The largest model picked by habit.
- Reviewing cost without reviewing value.

> **Golden Rule**
> 
> Review spend and value together. A cheap agent nobody uses is waste and a costly agent that saves hours may be worth every rupee.

---

## 8. Interview Questions

These questions check whether you understand governance and cost controls.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a use case register? | A list of approved purposes for agents. |
| What decides which models see data? | The data class and an allow list. |
| What is a budget ladder? | Warn and downgrade and stop at rising spend. |
| Why downgrade before stopping? | Work continues at lower cost. |
| Name two cost levers. | Right sized models and daily caps. |
| What is chargeback? | Billing each team for its own costs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Register every use case with a risk tier.
- Allow models by the kind of data.
- Budgets that warn and downgrade and stop.
- Cap bulk jobs.
- Review spend and value together.

### 9.2 What Comes Next

All these pieces fit into one design. The last lesson of this module **Designing Enterprise-Grade Agent Infrastructure** brings them together.

