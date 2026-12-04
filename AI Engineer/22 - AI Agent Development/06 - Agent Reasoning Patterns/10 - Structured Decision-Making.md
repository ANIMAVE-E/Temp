# Structured Decision-Making

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-structured-decision-making

Ask a model the same question twice and you may get two different answers. For a poem that is fine. For a business choice it is a serious problem. If the agent picks one distributor on Monday and another on Tuesday from the same quotes then nobody can trust it or audit it. Structured Decision-Making turns a choice into fixed steps. The same inputs always give the same decision and every decision leaves a record of why.

![Distributor quotes go to the model which fills a fixed schema. Code removes options that break a rule and then scores the rest with agreed weights. The result is a decision and a saved record](../images/aad-structured-decision-making/overview.png)

*The model reads and extracts. Code filters and scores. The same inputs always give the same choice.*

**Reasoning and Decision-Making** in Module 2 introduced filtering on hard rules and then scoring the rest. This lesson is about making that process repeatable. You will see why free text decisions drift and how to split the work so they cannot. You will also learn to spot close calls that a person should make.

---

## 1. Understanding Structured Decisions

A structured decision has the same parts every time. Only the options change.

- **Options:** The choices on the table. Here the distributors who quoted for an order.
- **Criteria:** What each option is judged on. Price and delivery time and expiry and past fill rate and credit days.
- **Weights:** How much each criterion counts. The business sets these and they add up to one.
- **Hard filter:** A rule that removes an option before scoring. Stock with less than twelve months to expiry is out.
- **Schema:** The fixed format the model fills when it reads each quote. Every field has a name and a type.
- **Decision record:** The saved result with the scores and the removed options and the version of the weights.
- **Close call:** A decision so narrow that a small change in weights would flip it.

> 💡 **Think of It Like This**
> 
> Think of a college in Dhanbad admitting students. The merit formula is published. Sixty percent board marks and forty percent entrance score with at least fifty in maths to apply at all.
> 
> It does not matter which clerk runs the list or in what order the forms arrive. The same students get in every time. When two students tie the published tie rule decides. A rejected student can ask for their marks and see exactly why.
> 
> **The forms are the options. The formula is the criteria and weights. The maths cut off is the hard filter. The published list with every score is the decision record.**

---

## 2. A Real Story: Three Answers to One Question

Pharmacy chains buy hundreds of medicines a month from several distributors. Each quote differs on price and delivery and expiry and credit terms.

### 2.1 The Setup

A chain of nine pharmacies in Dhanbad places a monthly order for each common medicine. Four distributors quote for Metformin 500 mg. The purchase team asked an agent to read the quotes and say which one to use.

### 2.2 What Went Wrong

The agent gave a confident answer with a good reason every time. Yet the answers kept changing. The team ran the same question five times with the quotes in a different order. They got three different distributors. Twice it picked stock that expires in nine months although the chain's rule is at least twelve. When the auditor asked why May's order went to one distributor nobody could say.

### 2.3 Model Reads and Code Decides

The team split the work. The model now only reads each quote and records its facts in a set format. Code removes any option that breaks a rule. It scores the rest with weights the purchase head agreed. It also checks whether the decision is a close call.

![Comparison of asking the model which distributor to use and getting three answers in five runs against a structured decision that gives the same winner every run and removes short expiry stock and sends close calls to the purchase head](../images/aad-structured-decision-making/purchase-compare.png)

*The model still reads the quotes. Code applies the rules and weights so the choice never drifts.*

> 💡 **Step by Step**
> 
> - The model reads four quotes for Metformin and fills the schema for each one.
> - Code checks every field has the right type before using it.
> - Bokaro Health is removed because its stock expires in nine months.
> - Each criterion is scaled from 0 to 1 across the remaining three and multiplied by its weight.
> - Damodar Pharma scores 0.615 and leads Jharia Pharma by 0.103.
> - Moving any weight up or down by 0.05 does not change the winner so the order is placed.
> - For Amoxicillin the lead is only 0.023. A small change in the delivery weight flips it so it goes to the purchase head.

---

## 3. Why Free Text Decisions Drift

A model asked to pick the best option in free text is affected by things that should not matter.

| Cause | What Happens | Structured Fix |
|---|---|---|
| Order of options | The model leans toward what it reads first | Code scores every option the same way |
| Wording of the question | Small changes in phrasing change the pick | The criteria and weights are fixed |
| Randomness in sampling | Two runs can simply differ | Scoring is plain arithmetic |
| Forgotten rules | A hard rule in a long prompt is skipped | Filters run as code before scoring |
| No record | The reason is a paragraph that changes each run | Scores and weights are saved |

None of these causes is a bug in the model. They are how free text generation works. Setting temperature to zero helps but does not fix it. Hosted models can still return different text for the same prompt and the order and wording problems remain. The fix is to stop asking the model for the final choice.

> **Golden Rule**
> 
> Let the model extract facts into a schema. Let code apply the rules and weights to make the choice.

---

## 4. Who Does What

Each part of the decision has a clear owner. Mixing them is what makes decisions drift.

- **The model reads:** Quotes arrive as PDFs and WhatsApp messages and emails. The model turns each one into the schema.
- **Code validates:** Every field must be present and of the right type. A missing price stops the decision instead of being guessed.
- **Code filters and scores:** Hard rules first and then the weighted score. Same inputs and same output every time.
- **The business owns the weights:** The purchase head agreed them and their version is saved with every decision.
- **A person takes close calls:** When the scores are too near the decision goes to someone with authority.

Here is the schema the model fills for the Damodar Pharma quote.

```json
{
  "name": "Damodar Pharma",
  "price": 18.0,
  "delivery_days": 2,
  "expiry_months": 22,
  "fill_rate": 94,
  "credit_days": 21
}
```

Most model APIs can now enforce a schema like this during generation. The OpenAI Responses API takes a Pydantic model through `text_format` and Anthropic and Gemini offer similar structured output modes. That guarantees the shape and the types. It does not guarantee the values. The model can still read 18.0 as 81.0 or copy the expiry from the wrong line. So keep simple range checks in code such as a price within 30 percent of last month and send anything odd back for a second read.

---

## 5. Spotting Close Calls

A winner by a large margin is a safe automatic decision. A winner by a hair depends on exact weights that nobody chose that precisely.

![After a winner is found each weight is moved a little up and down. If the winner never changes the order is placed. If it changes the decision is a close call and goes to a person](../images/aad-structured-decision-making/close-call.png)

*If a small nudge to any weight changes the winner then a person should decide.*

This check is called a sensitivity test. It costs only a few extra scoring runs in code. For Metformin no nudge changed the winner. For Amoxicillin lowering the delivery weight by 0.05 handed the win to Damodar Pharma. Two good options that close are a business call and not an agent's.

One more trap sits inside the scoring itself. The code scales each criterion between the best and worst option on the table. That means the scores depend on which options are present. Removing a weak option can change the gap between the top two and sometimes their order. This is why the hard filter runs before scaling and why the record saves the full list of options that were scored. If your options change often use fixed ranges agreed with the business instead. For example price scaled between Rs 15 and Rs 25 for every Metformin decision.

> **Golden Rule**
> 
> Send close calls to a person. A decision that flips with a small weight change was never clear in the first place.

---

## 6. Build a Structured Decision in Python

This example first shows a free text style pick changing with the order of quotes. It then runs the structured decision for two medicines and prints each decision record.

### 6.1 The Full Code

```python
import json
import random

WEIGHTS = {"price": 0.35, "delivery_days": 0.20, "expiry_months": 0.15, "fill_rate": 0.20, "credit_days": 0.10}
LOWER_IS_BETTER = {"price", "delivery_days"}
MIN_EXPIRY = 12
SCHEMA = {"name": str, "price": float, "delivery_days": int, "expiry_months": int, "fill_rate": int, "credit_days": int}

QUOTES = {
    "Metformin 500 mg": [
        {"name": "Jharia Pharma", "price": 18.4, "delivery_days": 1, "expiry_months": 20, "fill_rate": 96, "credit_days": 15},
        {"name": "Koylanchal Medical", "price": 17.6, "delivery_days": 3, "expiry_months": 14, "fill_rate": 88, "credit_days": 30},
        {"name": "Bokaro Health", "price": 17.2, "delivery_days": 2, "expiry_months": 9, "fill_rate": 92, "credit_days": 21},
        {"name": "Damodar Pharma", "price": 18.0, "delivery_days": 2, "expiry_months": 22, "fill_rate": 94, "credit_days": 21},
    ],
    "Amoxicillin 500 mg": [
        {"name": "Jharia Pharma", "price": 62.0, "delivery_days": 1, "expiry_months": 18, "fill_rate": 95, "credit_days": 15},
        {"name": "Damodar Pharma", "price": 61.0, "delivery_days": 2, "expiry_months": 18, "fill_rate": 93, "credit_days": 21},
        {"name": "Koylanchal Medical", "price": 64.0, "delivery_days": 3, "expiry_months": 16, "fill_rate": 90, "credit_days": 30},
    ],
}


def validate(quote):
    for key, kind in SCHEMA.items():
        if not isinstance(quote.get(key), (kind, int) if kind is float else kind):
            raise ValueError(f"{quote.get('name')}: field {key} is missing or not {kind.__name__}")
    return quote


def free_text_model(quotes):
    cheapest = min(q["price"] for q in quotes)
    for q in quotes:
        if q["price"] <= cheapest * 1.03 or q["delivery_days"] == 1:
            return q["name"]


def score(quotes, weights):
    scores = {q["name"]: 0.0 for q in quotes}
    for key, w in weights.items():
        values = [q[key] for q in quotes]
        lo, hi = min(values), max(values)
        for q in quotes:
            part = 0.5 if hi == lo else (q[key] - lo) / (hi - lo)
            if key in LOWER_IS_BETTER:
                part = 1 - part if hi != lo else part
            scores[q["name"]] += w * part
    return {k: round(v, 3) for k, v in sorted(scores.items(), key=lambda kv: -kv[1])}


def flips_when_weights_move(quotes, winner, step=0.05):
    for key in WEIGHTS:
        for delta in (step, -step):
            w = dict(WEIGHTS)
            w[key] = max(0.0, w[key] + delta)
            total = sum(w.values())
            w = {k: v / total for k, v in w.items()}
            if next(iter(score(quotes, w))) != winner:
                return f"{key} {'+' if delta > 0 else '-'}{step}"
    return None


def decide(item, quotes):
    quotes = [validate(q) for q in quotes]
    removed = [f"{q['name']} expiry {q['expiry_months']} months" for q in quotes if q["expiry_months"] < MIN_EXPIRY]
    eligible = [q for q in quotes if q["expiry_months"] >= MIN_EXPIRY]
    scores = score(eligible, WEIGHTS)
    names = list(scores)
    winner, margin = names[0], round(scores[names[0]] - scores[names[1]], 3)
    flip = flips_when_weights_move(eligible, winner)
    return {
        "item": item,
        "removed": removed,
        "scores": scores,
        "winner": winner,
        "margin": margin,
        "close_call": flip,
        "action": "send to purchase head" if flip else "place order",
        "weights_version": "2026-10",
    }


random.seed(1)
item = "Metformin 500 mg"
print(f"Free text answers for {item} with the quotes in a different order each run")
answers = []
for run in range(1, 6):
    order = QUOTES[item][:]
    random.shuffle(order)
    pick = free_text_model(order)
    expiry = next(q["expiry_months"] for q in order if q["name"] == pick)
    answers.append(pick)
    print(f"  run {run}: {pick}{'  breaks the 12 month expiry rule' if expiry < MIN_EXPIRY else ''}")
print(f"  {len(set(answers))} different answers in 5 runs\n")

print("Structured decision")
winners = set()
for run in range(5):
    order = QUOTES[item][:]
    random.shuffle(order)
    winners.add(decide(item, order)["winner"])
print(f"  same winner in all 5 shuffled runs: {len(winners) == 1}")
for name in QUOTES:
    print(json.dumps(decide(name, QUOTES[name]), indent=2))
```

### 6.2 What You Will See

Save the file as `distributor_choice.py` and run `python distributor_choice.py`.

```text
Free text answers for Metformin 500 mg with the quotes in a different order each run
  run 1: Jharia Pharma
  run 2: Koylanchal Medical
  run 3: Jharia Pharma
  run 4: Bokaro Health  breaks the 12 month expiry rule
  run 5: Bokaro Health  breaks the 12 month expiry rule
  3 different answers in 5 runs

Structured decision
  same winner in all 5 shuffled runs: True
{
  "item": "Metformin 500 mg",
  "removed": [
    "Bokaro Health expiry 9 months"
  ],
  "scores": {
    "Damodar Pharma": 0.615,
    "Jharia Pharma": 0.512,
    "Koylanchal Medical": 0.45
  },
  "winner": "Damodar Pharma",
  "margin": 0.103,
  "close_call": null,
  "action": "place order",
  "weights_version": "2026-10"
}
{
  "item": "Amoxicillin 500 mg",
  "removed": [],
  "scores": {
    "Jharia Pharma": 0.783,
    "Damodar Pharma": 0.76,
    "Koylanchal Medical": 0.1
  },
  "winner": "Jharia Pharma",
  "margin": 0.023,
  "close_call": "delivery_days -0.05",
  "action": "send to purchase head",
  "weights_version": "2026-10"
}
```

### 6.3 How the Code Works

1. **free_text_model.** Mimics a model that settles on the first plausible option it reads. Shuffling the quotes changes its answer.
2. **validate.** Checks every schema field is present with the right type before any scoring.
3. **score.** Scales each criterion from 0 to 1 across the options and flips it where lower is better. It then adds the weighted parts.
4. **flips_when_weights_move.** Nudges each weight by 0.05 both ways and rescales them. It reports the first nudge that changes the winner.
5. **decide.** Filters short expiry stock and scores the rest and runs the sensitivity test. It returns the full decision record.

### 6.4 Try These Changes Yourself

1. Change `MIN_EXPIRY` to 8 and see Bokaro Health join the scoring.
2. Set the credit days weight to 0.30 and lower price to 0.15 and see who wins Metformin.
3. Remove the price from one quote and watch `validate` stop the decision.

---

## 7. Common Mistakes

Teams often keep the model in charge of the final pick and add structure only around it.

### 7.1 Mistakes Teams Make

- Asking the model to choose and then asking it to explain its choice.
- Putting hard rules in the prompt instead of in code that runs first.
- Letting the agent invent its own weights for each decision.
- Saving the chosen option but not the scores and weights behind it.
- Treating a winner by 0.02 the same as a winner by 0.20.
- Guessing a missing field instead of stopping the decision.

> **Golden Rule**
> 
> Save the weights version with every decision. When the weights change old decisions must still make sense.

---

## 8. Interview Questions

These questions test whether you can make an agent's choices consistent and auditable.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is structured decision-making? | Fixed criteria and weights and filters applied by code so the same inputs give the same choice. |
| Why does a free text choice keep changing? | Option order and wording and sampling all affect the model's pick. |
| What does the model do in this pattern? | It reads messy inputs and turns them into schema fields. |
| Who sets the weights? | The business. Their version is saved with each decision. |
| What is a close call? | A decision that changes when a weight moves slightly. A person should make it. |
| What goes in a decision record? | Options removed and scores and the winner and margin and the weights version. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The model extracts facts into a schema and code makes the choice.
- Hard filters run before scoring and missing fields stop the decision.
- Weights come from the business and are versioned.
- A sensitivity test finds close calls that need a person.
- Every decision leaves a record that explains it.

### 9.2 What Comes Next

Real agents also work within limits on time and money and model calls. The next lesson **Reasoning Under Constraints** shows how an agent decides how much thinking a request deserves.

