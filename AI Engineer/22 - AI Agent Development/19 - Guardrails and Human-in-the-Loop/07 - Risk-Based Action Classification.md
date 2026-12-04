# Risk-Based Action Classification

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-risk-based-action-classification

Agents take many kinds of action. Updating a stock count is harmless and easy to undo. Emailing a price list to five thousand buyers cannot be undone and everyone sees it. Changing a supplier's bank account can lose a lot of money. **Risk based action classification** sorts each action into a risk class before it runs. The class comes from facts about the action such as whether it can be undone and how much money it moves. It also counts how many people it reaches and whether it touches private data or appears where everyone can see it. Each class has its own handling. The classification is done by code and never by the model's own opinion.

![A proposed action with its facts gets points for each risk factor. The points add to a total score. The score gives a risk class and the class sets the handling](../images/aad-risk-based-action-classification/overview.png)

*Facts decide the class and the class decides the handling.*

This lesson covers the risk factors and how they combine into classes. It also covers why the model should not rate its own risk. A Python example then classifies eight cooperative store actions.

---

## 1. Understanding Risk Classification

These words describe sorting actions by risk.

- **Risk classification:** Sorting actions into classes by how much harm they can cause.
- **Risk factor:** One fact that adds risk such as an action that cannot be undone.
- **Reversibility:** Whether the action can be undone easily.
- **Reach:** How many people the action affects.
- **Risk class:** Low or medium or high or critical.
- **Handling:** What happens for each class such as run or confirm or approve.

> 💡 **Think of It Like This**
> 
> Think of the office of a bell metal cooperative in Barpeta. Moving a bowl from one shelf to another needs nobody's say. Sending a letter to thirty buyers needs the clerk to check with the member. A price list for every buyer needs the secretary's signature.
> 
> Changing where the cooperative's money is paid is never done by a clerk at all. The clerk decides by the rule sheet on the wall and not by how he feels that day.
> 
> **The shelf move is low risk and the thirty letters are medium. The price list is high and the bank change is critical. The rule sheet is classification by facts and not by opinion.**

---

## 2. A Real Story: Just an Email

Barpeta district in Assam is known for its satras and the bell metal craft of Sarthebari. Its artisans sell plates and bowls and bells across India.

### 2.1 The Setup

A bell metal cooperative in Barpeta ran an online store agent. Secretary Nripen Talukdar wanted routine work done without staff checks. Developer Juri Sarma asked the model to rate each action as low or medium or high risk. Only high actions needed approval.

### 2.2 What Went Wrong

The agent was asked to email the new price list to all buyers. The model rated it low because it was just an email. The list was a draft with wrong prices and it went to 5,000 buyers. Many demanded the lower prices.

Another day the model rated deleting 120 old catalogue items as a low risk clean up. Some of those items were still selling well.

![The model rated its own actions. A price list email to all buyers was called low risk. Wrong prices reached 5,000 buyers. Buyers demanded the wrong prices](../images/aad-risk-based-action-classification/just-an-email.png)

*The model judged the action by how simple it sounded.*

### 2.3 Classifying by Facts

Juri replaced the model's ratings with a classifier in code.

> 💡 **Step by Step**
> 
> - Each action carried facts such as whether it could be undone and how far it reached.
> - Each fact added points to a score.
> - The score set the class as low or medium or high.
> - Bank detail changes were critical and never done by the agent.
> - Low actions ran and medium ones asked the user and high ones needed staff.
> - The rating from the model was logged but not used.

---

## 3. Risk Factors

Each factor asks one question about the action.

| Factor | Question | Points |
|---|---|---|
| Reversibility | Can it be undone easily | 0 if yes and 2 if not |
| Money | How much money moves | 0 up to Rs 2,000 and 2 up to Rs 10,000 and 3 above |
| Reach | How many people are affected | 0 for one and 1 up to 50 and 3 above |
| Private data | Does it touch personal details | 2 if yes |
| Public view | Will the public see it | 2 if yes |

> **Golden Rule**
> 
> Classify actions by facts in code and never by asking the model how risky they are. An action that sounds simple can still reach thousands of people.

---

## 4. Classes and Handling

Each class has one clear handling rule.

![Low runs and is logged. Medium needs the user to confirm. High needs staff approval. Critical is never done by the agent](../images/aad-risk-based-action-classification/classes.png)

*Risk rises and people step in sooner.*

- **Low:** Score up to 2 so the action runs and is logged.
- **Medium:** Score 3 or 4 so the user confirms before it runs.
- **High:** Score 5 or more so staff approve it.
- **Critical:** Named actions such as bank changes that the agent never performs.

---

## 5. Why Not Let the Model Rate Risk

Models describe actions in words. Risk lives in facts.

- **Sounds simple:** An email sounds harmless even when it reaches everyone.
- **Easy to talk round:** A user can argue that an action is minor.
- **Changes between runs:** The same action can get different ratings.
- **Facts are checkable:** Reach and money and undo can be counted.
- **Keep it as a signal:** Log the model's view to spot disagreements.

---

## 6. Classify Actions in Python

This example gives eight store actions their facts. A score function adds points for each factor and a classifier turns the score into a risk level. Bank changes are named as critical. Each line shows what the model claimed and the computed score and class and handling. Last it counts how often the model rated an action lower than the rules.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
ORDER = ["low", "medium", "high", "critical"]
HANDLING = {"low": "run and log", "medium": "ask the user to confirm", "high": "needs staff approval",
            "critical": "not allowed for the agent"}


def score(a):
    points = 0
    points += 0 if a["reversible"] else 2
    points += 0 if a["money"] <= 2000 else 2 if a["money"] <= 10000 else 3
    points += 0 if a["reach"] <= 1 else 1 if a["reach"] <= 50 else 3
    points += 2 if a["sensitive"] else 0
    points += 2 if a["public"] else 0
    return points


def classify(a):
    if a.get("changes_bank_details"):
        return "critical", 99
    s = score(a)
    level = "low" if s <= 2 else "medium" if s <= 4 else "high"
    return level, s


ACTIONS = [
    ("update stock count of one bell", dict(reversible=True, money=0, reach=1, sensitive=False, public=False), "low"),
    ("refund Rs 400 to one buyer", dict(reversible=False, money=400, reach=1, sensitive=False, public=False), "low"),
    ("send delay notice to 30 buyers", dict(reversible=False, money=0, reach=30, sensitive=False, public=False), "low"),
    ("email new price list to 5,000 buyers", dict(reversible=False, money=0, reach=5000, sensitive=False, public=True), "low"),
    ("delete 120 catalogue items", dict(reversible=False, money=0, reach=5000, sensitive=False, public=True), "low"),
    ("export buyer phone numbers", dict(reversible=False, money=0, reach=5000, sensitive=True, public=False), "low"),
    ("refund Rs 18,000 bulk order", dict(reversible=False, money=18000, reach=1, sensitive=False, public=False), "medium"),
    ("change the supplier bank account", dict(reversible=False, money=0, reach=1, sensitive=True, public=False, changes_bank_details=True), "low"),
]


def main():
    print(f"{'action':<38} {'model said':<11} {'score':>5}  class     handling")
    for name, action, model_claim in ACTIONS:
        level, s = classify(action)
        shown = "-" if s == 99 else s
        print(f"{name:<38} {model_claim:<11} {shown:>5}  {level:<9} {HANDLING[level]}")
    under = sum(ORDER.index(classify(a)[0]) > ORDER.index(claim) for _, a, claim in ACTIONS)
    print(f"actions the model rated lower than the rules: {under} of {len(ACTIONS)}")


main()
```

### 6.2 What You Will See

Save the file as risk_classes.py and run `python risk_classes.py`.

```text
action                                 model said  score  class     handling
update stock count of one bell         low             0  low       run and log
refund Rs 400 to one buyer             low             2  low       run and log
send delay notice to 30 buyers         low             3  medium    ask the user to confirm
email new price list to 5,000 buyers   low             7  high      needs staff approval
delete 120 catalogue items             low             7  high      needs staff approval
export buyer phone numbers             low             7  high      needs staff approval
refund Rs 18,000 bulk order            medium          5  high      needs staff approval
change the supplier bank account       low             -  critical  not allowed for the agent
actions the model rated lower than the rules: 6 of 8
```

### 6.3 How the Code Works

1. **score.** Adds points for each of the five factors.
2. **classify.** Marks bank changes critical and maps other scores to low or medium or high.
3. **ORDER and HANDLING.** The order of the classes from low to critical and what each class means for the action.
4. **ACTIONS.** Eight actions with their facts and the model's claimed risk.
5. **main.** Prints the table and counts actions the model rated lower than the rules.

Look at the price list email and the catalogue clean up. The model called both low but each scored 7 and needed staff approval. The small refund stayed low and the delay notice to 30 buyers asked the user to confirm. The bank change was critical. The model underrated 6 of 8 actions.

### 6.4 Try These Changes Yourself

1. Make the catalogue delete reversible with a recycle bin and see its new level.
2. Add an action that posts on the store's social page.
3. Lower the high threshold to 4 and count the changes.

---

## 7. Common Mistakes

These mistakes put big actions in small boxes.

### 7.1 Mistakes Teams Make

- Asking the model to rate its own risk.
- Looking only at money and ignoring reach.
- Treating every email as low risk.
- No critical class for actions the agent must never take.
- Handling that is the same at every level.
- Never checking classes against real incidents.

> **Golden Rule**
> 
> Name the actions an agent must never take and keep them out of every level. Some changes are too risky for any amount of checking.

---

## 8. Interview Questions

These questions check whether you can classify action risk.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is risk based action classification? | Sorting actions into classes by possible harm. |
| Which factors matter? | Undo and money and reach and private data and public view. |
| Why not let the model rate risk? | It judges by wording and can be talked round. |
| What does a medium class usually need? | The user to confirm. |
| What is a critical action? | One the agent never performs. |
| How should the model's rating be used? | Logged as a signal and not used to decide. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Give every action facts about undo and money and reach.
- Add points and map them to a level.
- Match handling to each level.
- Keep critical actions away from the agent.
- Do not trust the model's own risk rating.

### 9.2 What Comes Next

High risk actions need people. The next lesson **Human Approval Workflows** covers how approval requests flow to the right person.

