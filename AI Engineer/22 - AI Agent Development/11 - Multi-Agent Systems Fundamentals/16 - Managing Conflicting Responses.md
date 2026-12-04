# Managing Conflicting Responses

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-managing-conflicting-responses

When several agents answer the same question they will sometimes disagree. One agent reads today's market rate and another reads a week old news story. One quality agent finds a limit of 10 percent and another finds 12 percent. The worst thing a system can do is hide the disagreement. Averaging the answers or picking one at random hides it. **Managing conflicting responses** means spotting disagreement and understanding why it happened. One answer is then chosen by a rule you can explain. When no rule can decide the question goes to a person.

![Three agents give prices. The market agent says Rs 9,850 today and the news agent says Rs 10,600 from last week while the broker agent says Rs 9,900 today. A check asks whether the answers disagree. If yes they are ranked by trust then date and Rs 9,850 is chosen with its source](../images/aad-managing-conflicting-responses/overview.png)

*Disagreement is detected and settled by a rule. The answer keeps its source.*

This lesson covers the kinds of conflict and the ways to settle each one. You will also learn how to record decisions so they can be checked later. A Python example then settles a price conflict and sends a tie to a person.

---

## 1. Understanding Conflicts

These words describe disagreement between agents.

- **Conflict:** Two or more agents giving different answers to the same question.
- **Spread:** How far apart the answers are as a share of the smallest one.
- **Source trust:** How reliable the place an answer came from is.
- **Recency:** How new the information behind an answer is.
- **Tie:** Answers with equal trust and equal date that still disagree.
- **Judge agent:** An agent that compares answers and their evidence and picks one.
- **Escalation:** Sending a conflict that rules cannot settle to a person.

> 💡 **Think of It Like This**
> 
> Think of a farmer at a village bus stop near Kalaburagi asking when the next bus leaves for the city. A passenger says 10:30 from memory of last month. The board at the stop was painted today and says 10:05.
> 
> The farmer trusts the board over memory. If two boards gave different times he would phone the depot. He would never split the difference and stand there at 10:17.
> 
> **Trusting the board is ranking by source and date. Phoning the depot is escalation. Splitting the difference is averaging and it gives an answer nobody gave.**

---

## 2. A Real Story: The Price Split Down the Middle

Kalaburagi is known as the pulse bowl of Karnataka and its tur dal carries a GI tag. Dal mills there buy tur directly from farmers at prices that change every day.

### 2.1 The Setup

A dal mill in Kalaburagi used three agents to find the day's buying price. Owner Shivaraj Biradar wanted a fair price posted at the gate each morning. Developer Pallavi Kulkarni built a market agent that read the official market yard rate. A news agent read trade news and a broker agent took the rate from a broker's message. A model joined their answers.

### 2.2 What Went Wrong

One morning the market agent said Rs 9,850 a quintal and the broker agent said Rs 9,900. The news agent said Rs 10,600 from a story that was a week old. So the model took the average and posted Rs 10,117.

The mill bought 400 quintals that day. It paid Rs 267 a quintal above the market rate and overpaid about Rs 1.07 lakh. Nobody saw that one answer was a week older than the others.

![Three prices of 9,850 and 10,600 and 9,900 reach a model that takes the average. The mill pays Rs 10,117 a quintal and overpays Rs 1.07 lakh](../images/aad-managing-conflicting-responses/average.png)

*The average was a price no source had given.*

### 2.3 Settling Conflicts by Rule

Pallavi added a conflict step before any price was posted.

> 💡 **Step by Step**
> 
> - Every answer now carries its source type and the date of its data.
> - Answers more than 2 percent apart count as a conflict.
> - A conflict is settled by source trust first and date second. Official beats broker and broker beats news.
> - A tie between equally trusted answers of the same date goes to the purchase head.
> - The posted price shows which source it came from.

---

## 3. Kinds of Conflict

Conflicts have different causes. The cause tells you how to settle it.

| Kind | Example | How to Settle |
|---|---|---|
| Old data | A week old price against today's | Prefer the newer answer |
| Weak source | News or forum against an official record | Prefer the more trusted source |
| Different units | Price per kg against price per quintal | Convert first and compare again |
| Different readings | Three agents classify a complaint differently | Vote or use a judge with evidence |
| True tie | Two official copies with the same date disagree | Send to a person |

Many apparent conflicts disappear after conversion. Always convert units and formats before deciding that agents disagree.

---

## 4. Ways to Settle a Conflict

Try the cheap and certain methods first. Use a person when they fail.

![A ladder of steps. Convert to one unit and rank by trust and date. Then check with a tool and vote or judge. The last step is to ask a person](../images/aad-managing-conflicting-responses/ladder.png)

*Each step is tried only if the one before did not settle it.*

- **Rank by trust and date:** A simple rule that settles most conflicts and is easy to explain.
- **Check with a tool:** Look the value up again in the system of record if one exists.
- **Vote:** When several agents did the same task take the most common answer and note the split.
- **Judge with evidence:** Ask each agent for its source and let a judge agent compare them. Limit it to one or two rounds. A model used as a judge has known biases. It tends to favour the answer shown first and the longer answer. So shuffle the order and make it quote the evidence it relied on.
- **Ask a person:** For ties and for decisions with money or safety at stake.

> **Golden Rule**
> 
> Never average answers that disagree. Pick one by a rule you can explain or send the question to a person.

---

## 5. Recording Decisions

A settled conflict should leave a trail.

- **Log every conflict:** Record the answers and the rule that decided and the winner.
- **Show the source:** Users and staff should see where the final answer came from.
- **Watch losing agents:** An agent that loses most conflicts may have a bad source.
- **Review ties:** Escalated conflicts often point to a document that needs fixing.

---

## 6. Settle Conflicts in Python

This example asks two questions of several agents. The first is the day's tur price where agents disagree on old and weak data. The second is a moisture limit where two equally trusted sources disagree. It shows what a naive average would do and what the rules decide.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from datetime import date

TRUST = {"official": 3, "broker": 2, "news": 1}
SPREAD_LIMIT = 0.02
QUINTALS = 400

QUESTIONS = {
    "Tur price today in Rs per quintal": [
        {"agent": "market agent", "value": 9850, "source": "official", "dated": date(2026, 2, 10)},
        {"agent": "news agent", "value": 10600, "source": "news", "dated": date(2026, 2, 3)},
        {"agent": "broker agent", "value": 9900, "source": "broker", "dated": date(2026, 2, 10)},
    ],
    "Moisture limit for grade A tur in percent": [
        {"agent": "quality agent 1", "value": 10, "source": "official", "dated": date(2025, 6, 1)},
        {"agent": "quality agent 2", "value": 12, "source": "official", "dated": date(2025, 6, 1)},
    ],
}


def naive(answers):
    return round(sum(a["value"] for a in answers) / len(answers))


def resolve(answers):
    values = [a["value"] for a in answers]
    spread = (max(values) - min(values)) / min(values)
    if spread <= SPREAD_LIMIT:
        return "agree", min(values), f"spread {spread:.1%} is within {SPREAD_LIMIT:.0%}"
    ranked = sorted(answers, key=lambda a: (TRUST[a["source"]], a["dated"]), reverse=True)
    top, second = ranked[0], ranked[1]
    if (TRUST[top["source"]], top["dated"]) == (TRUST[second["source"]], second["dated"]):
        return "escalate", None, f"{top['agent']} and {second['agent']} have equal trust and date"
    return "resolved", top["value"], f"{top['agent']} wins as the most trusted and newest source"


for question, answers in QUESTIONS.items():
    print(f"Q: {question}")
    for a in answers:
        print(f"  {a['agent']:<16} {a['value']:>6}  {a['source']:<9} {a['dated']}")
    status, value, why = resolve(answers)
    print(f"  average          {naive(answers):>6}  what a naive aggregator would use")
    print(f"  decision         {status}: {value if value is not None else 'sent to the purchase head'}  ({why})")
    if status == "resolved" and question.startswith("Tur"):
        extra = (naive(answers) - value) * QUINTALS
        print(f"  using the average would overpay Rs {extra:,} on {QUINTALS} quintals")
    print()
```

### 6.2 What You Will See

Save the file as tur_conflicts.py and run `python tur_conflicts.py`.

```text
Q: Tur price today in Rs per quintal
  market agent       9850  official  2026-02-10
  news agent        10600  news      2026-02-03
  broker agent       9900  broker    2026-02-10
  average           10117  what a naive aggregator would use
  decision         resolved: 9850  (market agent wins as the most trusted and newest source)
  using the average would overpay Rs 106,800 on 400 quintals

Q: Moisture limit for grade A tur in percent
  quality agent 1      10  official  2025-06-01
  quality agent 2      12  official  2025-06-01
  average              11  what a naive aggregator would use
  decision         escalate: sent to the purchase head  (quality agent 1 and quality agent 2 have equal trust and date)
```

### 6.3 How the Code Works

1. **TRUST.** The order of source types from most to least trusted.
2. **QUESTIONS.** The answers from each agent with source type and date.
3. **naive.** Averages the answers the way the old model did.
4. **resolve.** Checks the spread first. It then ranks by trust and date and escalates when the top two are equal.

Look at the price question. The spread was too large so the rule ranked the answers and the market agent won with Rs 9,850. The average would have overpaid Rs 106,800 which is Rs 1,06,800 or about Rs 1.07 lakh in Indian style. In the moisture question both answers were official and dated the same. The rule sent it to the purchase head instead of posting 11 percent which neither source said.

### 6.4 Try These Changes Yourself

1. Change the news agent's date to today and see whether the decision changes.
2. Set SPREAD_LIMIT to 0.1 and see the price question treated as agreement.
3. Add a third quality agent with 10 percent and add a vote before escalating.

---

## 7. Common Mistakes

Conflict mistakes usually come from treating every answer as equal.

### 7.1 Mistakes Teams Make

- Averaging answers that disagree.
- Dropping the source and date from each answer.
- Comparing answers before converting units.
- Letting a judge agent argue for many rounds.
- Settling money or safety ties without a person.
- Not logging which answer won and why.

> **Golden Rule**
> 
> Carry the source and date with every answer. Without them a conflict cannot be settled by rule.

---

## 8. Interview Questions

These questions check whether you can handle disagreement between agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not average conflicting answers? | The average is a value no source gave. |
| What should each answer carry? | Its source type and the date of its data. |
| What is the simplest rule? | Rank by source trust and then by date. |
| When should agents vote? | When several agents were given the same task. |
| What does a judge agent do? | Compares answers and evidence and picks one. |
| When should a person decide? | For ties and for high stakes decisions. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Detect conflicts and never hide them.
- Convert units before comparing.
- Settle by trust and date or a tool check.
- Vote or judge when several agents answered one question.
- Send ties and high stakes conflicts to a person.

### 9.2 What Comes Next

You have now seen every part of a multi-agent system. The last lesson of this module **Multi-Agent System Design Principles** brings them together into rules for building one.

