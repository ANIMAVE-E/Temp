# Handling Uncertain Outcomes

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-uncertain-outcomes

Many agent actions do not have a single certain result. A shipment may arrive on time or late. A supplier may say yes or no. A customer may pick up the phone or not. An agent that plans as though the best result will always happen gets badly surprised. A careful agent lists the outcomes each choice can lead to and how likely they are. Then it decides with both the average result and the bad cases in mind.

![Handling uncertain outcomes. For a choice list the outcomes and their chances. Work out the average value and the chance of a loss. If a cheap check can reduce doubt run it and then decide. If not decide and write backups into the plan](../images/aad-handling-uncertain-outcomes/overview.png)

*Look at every outcome. Buy cheap information when it helps. Always have a backup.*

In this lesson you will compare choices using the average result and the chance of a loss. You will work out when a cheap test is worth running before deciding and you will write backup branches into a plan.

---

## 1. Understanding Uncertain Outcomes

A few simple ideas from everyday decision making cover most of what an agent needs.

- **Outcome:** One way a choice can turn out. Such as the mangoes arriving firm or over ripe.
- **Chance:** How often an outcome happens. Usually taken from past data such as last season's shipments.
- **Average value:** Each outcome's value multiplied by its chance and added up. Also called the expected value.
- **Chance of a loss:** How likely the choice is to lose money. Many businesses put a cap on it.
- **Value of information:** How much better the decision gets when a check is run first minus what the check costs.
- **Backup branch:** A step written into the plan saying what to do when an outcome goes the wrong way.

> 💡 **Think of It Like This**
> 
> Think of a farmer near Ratnagiri deciding whether to harvest a field of rice before rain that might come. Harvesting early loses a little yield. Waiting gives the full yield if the rain stays away and ruins much of the crop if it comes.
> 
> The farmer does not guess. They check the weather forecast first because it costs almost nothing. Whatever they decide they keep tarpaulin sheets ready in case the rain arrives early.
> 
> **Weighing yield against ruin is comparing outcomes. Checking the forecast is buying information. The tarpaulin sheets are the backup branch.**

---

## 2. A Real Story: Mangoes for Dubai

Alphonso mangoes from Ratnagiri ripen fast. A few extra days in transit can turn a premium fruit into a loss.

### 2.1 The Setup

Sameer exports Alphonso mangoes from Ratnagiri to importers in Dubai. Each batch is about 2 tonnes. The agent decides how to ship each batch. A sea container is cheap but takes many days. Air cargo is quick but expensive and space is not always free.

### 2.2 What Went Wrong

The first agent compared the two choices only by the profit when everything goes right. Sea always won. About 3 in 10 sea batches arrived over ripe and had to be sold at a loss. When air cargo was used and the flight had no space the agent had no backup and the fruit waited in the heat at the airport.

### 2.3 Outcomes and Chances

Sameer's team made the agent list every outcome with its chance from past seasons. A choice is allowed only when the chance of a loss is at most 10 percent. When a quick ripeness test can settle the doubt the agent runs it first. Every plan carries backup steps.

![The mango shipping agent notes that sea batches arrive over ripe 3 times in 10. It runs a ripeness test which says the batch is firm and that firm batches arrive well 95 times in 100. With a loss chance of 5 percent sea is allowed and pays more on average so it books a reefer container and keeps air cargo as a backup](../images/aad-handling-uncertain-outcomes/mango-run.png)

*A five thousand rupee test turned a risky choice into a safe one.*

> 💡 **Step by Step**
> 
> - The agent lists outcomes. Sea arrives firm 70 percent of the time and over ripe 30 percent.
> - Sea has a 30 percent chance of a loss which breaks the 10 percent limit. Without more information air would win.
> - A ripeness test costs 5000 rupees. The agent works out that the test is worth running.
> - The test says batch 7 is firm. Firm batches arrive well 95 percent of the time.
> - Now sea has a 5 percent loss chance and a higher average so the agent picks sea.
> - It books the container and writes three backups into the plan.

---

## 3. Average Value and Chance of a Loss

Drawing the choices as a small tree makes the outcomes easy to see.

![Decision tree for shipping. Sea leads to arriving firm 70 percent of the time with a profit of 4.2 lakh or over ripe 30 percent of the time with a loss of 1.5 lakh. Air leads to space today 90 percent of the time with a profit of 2.8 lakh or next morning 10 percent with a profit of 2.0 lakh](../images/aad-handling-uncertain-outcomes/mango-tree.png)

*Sea pays more when it goes well. Air never loses money.*

| Choice | Average Value | Chance of a Loss | Allowed? |
|---|---|---|---|
| Sea without a test | Rs 2,49,000 | 30 percent | No |
| Air | Rs 2,72,000 | 0 percent | Yes |
| Sea after a firm test | Rs 3,91,500 | 5 percent | Yes |

The average alone is not enough. A choice with a good average can still lose money too often for a small business. A limit on the chance of a loss protects against that. Within the limit pick the choice with the best average.

> **Golden Rule**
> 
> Never judge a choice only by its best outcome. Look at the average and at how often it goes wrong.

---

## 4. Buying Information and Writing Backups

Doubt is not always fixed. Often a cheap check can shrink it before the agent commits.

- **When to run a check:** When its result could change the decision and it costs less than the improvement it brings. The ripeness test costs 5000 rupees and adds 66700 rupees on average.
- **When to skip a check:** When every possible result leads to the same choice. Then the check is wasted money.
- **When to ask a person:** When the chances are unknown and the stakes are high. Guessed numbers make the maths look more certain than it is.
- **Where the chances come from:** In an LLM agent the model should not invent the numbers. Language models are often poorly calibrated when asked how likely something is. Take chances from records such as past shipments and let plain code do the maths. The model can describe the options and explain the choice.
- **Backups in the plan:** Each risky step gets a backup written down in advance. Such as moving to air cargo when the container misses the vessel.
- **Prefer steps that can be undone:** While doubt remains choose bookings that can be cancelled over ones that cannot.

---

## 5. Build an Uncertain Choice in Python

Here is Sameer's decision. It compares sea and air with and without the ripeness test and prints a plan with backups for the firm batch. All numbers are examples.

### 5.1 The Full Code

```python
MAX_LOSS_CHANCE = 0.10
TEST_COST = 5000
P_FIRM = 0.6

AIR = [("cargo space on the evening flight", 0.90, 280000), ("no space so next morning flight", 0.10, 200000)]


def sea(p_good):
    return [("arrives firm and sells well", p_good, 420000), ("arrives over ripe", 1 - p_good, -150000)]


def expected(outcomes):
    return sum(p * value for _, p, value in outcomes)


def loss_chance(outcomes):
    return sum(p for _, p, value in outcomes if value < 0)


def choose(options, label):
    print(label)
    allowed = {}
    for name, outcomes in options.items():
        ev, risk = expected(outcomes), loss_chance(outcomes)
        ok = risk <= MAX_LOSS_CHANCE
        print(f"  {name:<4} average Rs {ev:>9,.0f}  chance of a loss {risk:>6.1%}  {'allowed' if ok else 'too risky'}")
        if ok:
            allowed[name] = ev
    pick = max(allowed, key=allowed.get)
    print(f"  pick {pick}")
    return pick, allowed[pick]


p_good = 0.70
_, value_without_test = choose({"Sea": sea(p_good), "Air": AIR}, "Without a ripeness test")

p_good_if_firm = 0.95
p_good_if_soft = (p_good - P_FIRM * p_good_if_firm) / (1 - P_FIRM)
print(f"\nThe test says firm 60 percent of the time. Sea success becomes {p_good_if_firm:.0%} if firm and {p_good_if_soft:.1%} if soft\n")
_, if_firm = choose({"Sea": sea(p_good_if_firm), "Air": AIR}, "If the test says firm")
_, if_soft = choose({"Sea": sea(p_good_if_soft), "Air": AIR}, "If the test says soft")

value_with_test = P_FIRM * if_firm + (1 - P_FIRM) * if_soft - TEST_COST
print(f"\nAverage without the test Rs {value_without_test:,.0f}")
print(f"Average with the test    Rs {value_with_test:,.0f}")
print(f"The test is worth Rs {value_with_test - value_without_test:,.0f} more than it costs" if value_with_test > value_without_test
      else "The test is not worth its cost")

print("\nPlan with backups for the firm batch")
plan = [
    ("Book a reefer container on the 14 May vessel", "If the container misses the vessel then move the batch to air cargo"),
    ("Log the container temperature every 6 hours", "If it rises above 14 C then alert Sameer and the shipping line"),
    ("Confirm the importer's cold store slot in Dubai", "If no slot by 20 May then ask the importer for a second buyer"),
]
for step, backup in plan:
    print(f"  {step}\n    backup: {backup}")
```

### 5.2 What You Will See

Save the file as `mango_shipping.py` and run `python mango_shipping.py`.

```text
Without a ripeness test
  Sea  average Rs   249,000  chance of a loss  30.0%  too risky
  Air  average Rs   272,000  chance of a loss   0.0%  allowed
  pick Air

The test says firm 60 percent of the time. Sea success becomes 95% if firm and 32.5% if soft

If the test says firm
  Sea  average Rs   391,500  chance of a loss   5.0%  allowed
  Air  average Rs   272,000  chance of a loss   0.0%  allowed
  pick Sea
If the test says soft
  Sea  average Rs    35,250  chance of a loss  67.5%  too risky
  Air  average Rs   272,000  chance of a loss   0.0%  allowed
  pick Air

Average without the test Rs 272,000
Average with the test    Rs 338,700
The test is worth Rs 66,700 more than it costs

Plan with backups for the firm batch
  Book a reefer container on the 14 May vessel
    backup: If the container misses the vessel then move the batch to air cargo
  Log the container temperature every 6 hours
    backup: If it rises above 14 C then alert Sameer and the shipping line
  Confirm the importer's cold store slot in Dubai
    backup: If no slot by 20 May then ask the importer for a second buyer
```

### 5.3 How the Code Works

1. **sea and AIR.** Each choice is a list of outcomes with a chance and a value in rupees.
2. **expected.** Adds up each value times its chance to give the average.
3. **loss_chance.** Adds up the chances of outcomes that lose money.
4. **choose.** Drops choices above the 10 percent loss limit and picks the best average among the rest.
5. **value_with_test.** Averages the best choice for each test result and subtracts the test cost.

### 5.4 Try These Changes Yourself

1. Raise `TEST_COST` to 80000 and see whether the test is still worth it.
2. Change `MAX_LOSS_CHANCE` to 0.35 and see what the agent picks without the test.
3. Add a third choice such as selling in the Vashi market in Navi Mumbai with its own outcomes.

---

## 6. Common Mistakes

Agents usually go wrong with uncertainty by ignoring it or by trusting numbers nobody checked.

### 6.1 Mistakes Teams Make

- Comparing choices only by their best outcome.
- Looking only at the average and ignoring how often a choice loses money.
- Making up chances with no data behind them.
- Paying for checks whose result cannot change the decision.
- Planning only the happy path with no backup steps.

> **Golden Rule**
> 
> Write a backup for every risky step before the plan starts. Deciding under pressure later leads to poor choices.

---

## 7. Interview Questions

These questions check whether you can make an agent decide sensibly when results are not certain.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is expected value? | The sum of each outcome's value times its chance. |
| Why is the average not enough on its own? | A good average can still lose money too often. |
| When is a check worth running before deciding? | When its result can change the choice and the gain beats its cost. |
| What is a backup branch? | A planned step for when an outcome goes the wrong way. |
| What should an agent do when chances are unknown and stakes are high? | Ask a person instead of guessing numbers. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- List the outcomes of each choice with their chances.
- Compare choices by average value within a limit on losses.
- Run a cheap check when it can change the decision.
- Write backup steps for risky parts of the plan.
- Ask a person when the chances are unknown and the stakes are high.

### 8.2 What Comes Next

Real plans also have to fit inside limits such as time and money and staff. In the next lesson **Planning Under Constraints** you will build plans that respect hard limits.

