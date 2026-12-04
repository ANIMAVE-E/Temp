# Root-Cause Analysis

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-root-cause-analysis

An alert says failures went up. The next question is why. Under pressure teams often guess. They blame the model or rewrite the prompt or restart servers and hope. Guesses waste hours and can add new problems. **Root-cause analysis** is a calm method for finding the real cause. It starts with when the problem began and which changes happened around then. It then compares failure rates across groups of runs such as prompt version or tool version or region. The group with a much higher rate points to the cause. Next the search narrows inside that group until one clear cause remains. The fix is made and a check is added so the same cause is caught next time.

![Ask when it started. Ask which change came then. Find which group of runs fails most. Narrow down inside that group. Fix the cause and add a check](../images/aad-root-cause-analysis/overview.png)

*Follow the data and not the first guess.*

This lesson covers the steps of root-cause analysis for agents. It also covers how to compare groups and how to keep asking why. A Python example then finds the cause of a jump in failures for a school ration agent.

---

## 1. Understanding Root-Cause Analysis

These words describe the search for why something failed.

- **Symptom:** What people notice such as more failed runs.
- **Root cause:** The underlying reason that when fixed stops the problem.
- **Change log:** A dated list of deploys and prompt and model changes.
- **Lift:** How much higher a group's failure rate is than the overall rate.
- **Five whys:** Asking why again and again until the real cause appears.
- **Postmortem:** A written review of an incident and what was learned.

> 💡 **Think of It Like This**
> 
> Think of a doctor at the health centre in Hnahthial. A patient has fever and the easy guess is the usual seasonal flu. A careful doctor asks when it started and where the patient has been and what else changed.
> 
> She learns that every patient with this fever drew water from the same well. Treating the fever alone would not stop new cases. Fixing the well does.
> 
> **The fever is the symptom. The shared well is the group with high lift. Fixing the well is fixing the root cause.**

---

## 2. A Real Story: Blaming the Model

Hnahthial is a district in southern Mizoram that began working as a separate district in 2019. Thingsai is one of the villages in the district.

### 2.1 The Setup

The education office in Hnahthial used an agent to answer school heads about mid day meal rations. It checked stock through a stock tool and replied with the quantities for each school. District officer Lalbiakthanga Chhangte wanted no school left without rice and dal. Developer Malsawmtluangi Sailo had shipped a new prompt on Tuesday.

### 2.2 What Went Wrong

By Thursday about one run in five was failing. The team blamed the new prompt and then the model. They rolled the prompt back and switched models over the weekend. The failure rate did not change.

Meanwhile many schools in one block got no ration answer for a week.

![Failures jumped to one in five. The team blamed the model. The model was switched and the prompt rewritten. Failures stayed the same](../images/aad-root-cause-analysis/guess.png)

*Guesses changed many things and fixed nothing.*

### 2.3 Following the Data

Malsawmtluangi started again with the run records.

> 💡 **Step by Step**
> 
> - Failure rate by day showed the jump on day four and not day two.
> - The change log showed stock tool 2.1 deployed on day four.
> - A lift table showed Thingsai block failing at 2.4 times the overall rate.
> - Inside version 2.1 Thingsai failed at 53 percent and other blocks at 4 percent.
> - Version 2.1 had changed the block code format and Thingsai codes no longer matched.
> - The format was fixed and a test for every block code was added.

---

## 3. Steps of the Analysis

A fixed order keeps the search calm.

| Step | Question | Data Used |
|---|---|---|
| Timeline | When did it start | Failure rate by hour or day |
| Changes | What changed then | Change log |
| Groups | Which runs fail most | Lift by version and tool and region |
| Narrow | Which part of that group | Lift inside the group |
| Confirm | Does the fix bring the rate back | Failure rate after the fix |

> **Golden Rule**
> 
> Keep a change log of every deploy and prompt and model change with times. Most root causes are a recent change and the log is the fastest way to find it.

---

## 4. Asking Why

The first cause found is often not the deepest one.

![Schools got no ration answer because the stock tool returned nothing. That happened because the block code format changed in 2.1. That slipped through because no test covered every block](../images/aad-root-cause-analysis/whys.png)

*Keep asking until a fix would stop it coming back.*

- **Why did schools get no answer:** The stock tool returned nothing.
- **Why did it return nothing:** Thingsai codes did not match.
- **Why did codes not match:** Version 2.1 changed the format.
- **Why was this not caught:** No test covered every block code.

---

## 5. Checking the Cause Is Real

A group with high lift is a suspect and not yet the cause. Several traps can fool a lift table. Check each one before you write the fix.

| Trap | What Happens | How to Check |
|---|---|---|
| Small groups | A group of 20 runs with 5 failures shows 25 percent by luck | Show run counts and ignore tiny groups or wait for more data |
| Changes that overlap | Two changes ship on the same day and both look guilty | Split runs by each change separately or roll back one at a time |
| Hidden link between fields | One region uses mostly one model so the model looks bad | Look at lift inside each value of the other field |
| Two fields together | Neither field is bad alone but the pair is | Narrow inside the top group as this lesson does |
| Chance bumps | A one day spike next to a deploy | See if the rise lasts and if it is far above normal day to day swings |

Two checks turn a suspect into a confirmed cause. First open a few failed traces from the suspect group and see the actual failure. In the ration story the traces showed the stock tool returning an empty list for Thingsai block codes. Second make one targeted change and watch the rate. Rolling stock tool 2.1 back for Thingsai alone and seeing failures fall to 4 percent proves the cause. If the rate does not move you have found a symptom and not the root.

---

## 6. Writing It Up

A short postmortem stops the same failure from coming back.

| Section | Content |
|---|---|
| Summary | What happened and how long |
| Impact | Who was affected and how |
| Timeline | Key times from start to fix |
| Root cause | The deepest cause found |
| Actions | Fixes and new checks with owners |

---

## 7. Root-Cause Analysis in Python

This example makes seven days of runs for a ration agent with a prompt and model and stock tool version and block on each run. A new prompt ships on day two and the new tool version on day four. The script prints failure rate by day next to the change log. It then builds a lift table over all fields and narrows inside the top tool version.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed.

```python
import random
from collections import defaultdict

RNG = random.Random(43)

CHANGES = [
    (2, "prompt v7 released"),
    (4, "stock tool 2.1 deployed"),
    (5, "model provider maintenance window"),
]


def make_run(day):
    run = {
        "day": day,
        "prompt": "v7" if day >= 2 else "v6",
        "model": RNG.choice(["model-a", "model-b"]),
        "stock_tool": "2.1" if day >= 4 else "2.0",
        "block": RNG.choice(["Hnahthial", "Thingsai", "Cherhlun"]),
    }
    fail_p = 0.04
    if run["stock_tool"] == "2.1" and run["block"] == "Thingsai":
        fail_p = 0.55
    run["failed"] = RNG.random() < fail_p
    return run


def failure_rate(runs):
    return sum(r["failed"] for r in runs) / len(runs) if runs else 0


def lift_table(runs, fields):
    base = failure_rate(runs)
    rows = []
    for field in fields:
        groups = defaultdict(list)
        for r in runs:
            groups[r[field]].append(r)
        for value, group in groups.items():
            rate = failure_rate(group)
            rows.append((rate / base, field, value, len(group), rate))
    return base, sorted(rows, reverse=True)


def main():
    runs = [make_run(day) for day in range(1, 8) for _ in range(200)]
    print("Failure rate by day")
    for day in range(1, 8):
        rate = failure_rate([r for r in runs if r["day"] == day])
        changes = [c for d, c in CHANGES if d == day]
        print(f"  day {day}  {rate:>5.1%}  {'  '.join(changes)}")
    print()
    base, rows = lift_table(runs, ["prompt", "model", "stock_tool", "block"])
    print(f"Overall failure rate {base:.1%}")
    print("  lift  field       value      runs  rate")
    for lift, field, value, n, rate in rows[:5]:
        print(f"  {lift:>4.1f}  {field:<11} {value:<9} {n:>5}  {rate:>5.1%}")
    print()
    narrow = [r for r in runs if r["stock_tool"] == "2.1"]
    _, rows2 = lift_table(narrow, ["block", "model"])
    top = rows2[0]
    print(f"Within stock tool 2.1 the top group is {top[1]} = {top[2]} at {top[4]:.0%}")
    rest = [r for r in narrow if r["block"] != top[2]]
    print(f"All other blocks on stock tool 2.1 fail at {failure_rate(rest):.0%}")


main()
```

### 7.2 What You Will See

Save the file as root_cause.py and run `python root_cause.py`.

```text
Failure rate by day
  day 1   3.5%  
  day 2   9.0%  prompt v7 released
  day 3   2.5%  
  day 4  21.5%  stock tool 2.1 deployed
  day 5  19.0%  model provider maintenance window
  day 6  18.5%  
  day 7  20.5%  

Overall failure rate 13.5%
  lift  field       value      runs  rate
   2.4  block       Thingsai    468  32.1%
   1.5  stock_tool  2.1         800  19.9%
   1.1  prompt      v7         1200  15.2%
   1.0  model       model-a     643  14.0%
   1.0  model       model-b     757  13.1%

Within stock tool 2.1 the top group is block = Thingsai at 53%
All other blocks on stock tool 2.1 fail at 4%
```

### 7.3 How the Code Works

1. **make_run.** Makes one run with its fields and a high failure chance for tool 2.1 in Thingsai.
2. **CHANGES.** The change log with the day of each change.
3. **failure_rate.** The share of failed runs in a group.
4. **lift_table.** Works out failure rate and lift for every value of every field.
5. **main.** Prints the timeline then the lift table then narrows inside tool 2.1.

Look at the timeline. Day two shows a bump to 9 percent right after the prompt release. The code gives prompt v7 no extra failures at all so this bump is pure chance and it vanishes on day three. A one day bump next to a change is a clue to check and never proof. Day four jumps to over 20 percent and stays there which matches the stock tool deploy. The lift table puts Thingsai block on top with 2.4 times the overall rate and the model rows near 1.0. Thingsai alone cannot be the cause because it was fine before day four. Putting the timeline and the lift table together points at the pair of tool 2.1 and Thingsai. Inside tool 2.1 Thingsai fails at 53 percent while every other block fails at 4 percent.

### 7.4 Try These Changes Yourself

1. Make model-b fail more on day five and see if the lift table finds it.
2. Add a field for school size and include it in the table.
3. Print a short postmortem from the results.

---

## 8. Common Mistakes

These mistakes lead to long and wrong investigations.

### 8.1 Mistakes Teams Make

- Guessing and changing many things at once.
- No change log with times.
- Looking only at totals and not groups.
- Stopping at the first cause found.
- No check added after the fix.
- Blame on people instead of on gaps.

> **Golden Rule**
> 
> Change one thing at a time while investigating. Changing several things at once hides which one mattered.

---

## 9. Interview Questions

These questions check whether you understand root-cause analysis.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a root cause? | The underlying reason that when fixed stops the problem. |
| Why keep a change log? | Most causes are recent changes. |
| What is lift? | How much higher a group's failure rate is than overall. |
| What are the five whys? | Asking why again until the deepest reason shows. |
| Why change one thing at a time? | To know which change mattered. |
| What ends an analysis? | A fix and a new check that would catch it again. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Start with when it began.
- Check the change log.
- Compare groups with lift.
- Ask why until the root appears.
- Fix and add a check.

### 10.2 What Comes Next

Sometimes one run fails in a strange way. The next lesson **Debugging Failed Agent Runs** covers working through a single run step by step.

