# Deterministic vs Probabilistic Execution

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-deterministic-vs-probabilistic-execution

Run a normal function twice with the same input and you get the same answer twice. Ask an LLM the same question twice and you may get two different answers. For a poem that is fine. For deciding which insurance claim gets attention first it is a real problem. This lesson explains where that variation comes from and how to control it.

![The same input through plain code gives the same output every time while the same input through an LLM that samples gives an output that may vary](../images/aad-deterministic-vs-probabilistic-execution/overview.png)

*Plain code is deterministic. An LLM is probabilistic. Good agents use each one where it fits.*

You will learn when variation helps and when it hurts and the tools to keep an agent predictable where it matters.

---

## 1. Understanding Deterministic and Probabilistic

Both words describe how repeatable a result is. One kind of execution is fully repeatable and the other is not.

- **Deterministic Execution:** Execution is deterministic when the same input always gives exactly the same output. Normal code works this way. A rule that says claims of ₹2 lakh or more are High will give High every single time for such a claim.
- **Probabilistic Execution:** Execution is probabilistic when the output is chosen with some randomness. LLMs work this way unless told otherwise. The same prompt can produce slightly different words or even a different decision on another run.
- **Why LLMs Vary:** An LLM writes one small piece of text at a time. At each step it works out how likely every possible next piece is. Then it **samples** one of them. A likely option is chosen most of the time but not every time. Small differences early on can lead to a different final answer.

> 💡 **Think of It Like This**
> 
> Think of two tea stalls outside a college in Guwahati. The first follows a written recipe. Exactly one cup of milk and two spoons of tea leaves and one spoon of sugar and boil for four minutes. Every cup tastes the same.
> 
> The second chaiwala makes tea by feel. Most days it is excellent. Some days it is a little stronger or a little sweeter depending on his mood and how busy the stall is.
> 
> **The recipe stall is deterministic. The chaiwala who cooks by feel is probabilistic. Both can make great tea but only one is predictable.**

---

## 2. A Real Story: The Claim That Changed Priority

Inconsistent answers are especially damaging when people compare notes.

### 2.1 The Problem

An insurance company in Guwahati uses an agent to sort new claims into High and Medium and Low priority. Bikash files claim CLM-101 for a bike accident worth ₹48,000. The agent marks it High. A day later a system retry runs the same claim again and the agent marks it Medium. Bikash sees his claim drop in priority for no reason and calls the helpline angry.

### 2.2 Why It Happened

The prompt used a high temperature and allowed free text labels. The model thought High was the most likely label but Medium was close behind. On some runs it sampled Medium. Once it even wrote fairly urgent which was not a valid label at all.

### 2.3 The Fix

![Comparison before and after where the same claim first got High and Medium and an invalid label and later got a stable label with rules in code and temperature 0 and fixed choices](../images/aad-deterministic-vs-probabilistic-execution/priority-compare.png)

*The same claim before and after the fix. Rules and fixed choices removed the harmful variation.*

> 💡 **Step by Step**
> 
> - The team moves clear business rules into code. Any claim of ₹2 lakh or more is High without asking the model.
> - For all other claims the model is called with temperature 0.
> - The prompt allows only three labels and the output must be one of them.
> - Code checks the label before saving it and rejects any other value.
> - Results are cached by claim ID so a retry returns the saved label instead of asking again.
> - Tests now run each sample claim 20 times and check that the labels agree.

---

## 3. Temperature and Sampling

Temperature is the main setting that controls how much an LLM varies.

### 3.1 What Temperature Does

![Likely next words with probabilities go through a temperature setting where a low value almost always picks the most likely option and a high value picks less likely options more often](../images/aad-deterministic-vs-probabilistic-execution/temperature.png)

*Temperature controls how adventurous the sampling is. Low means steady and high means varied.*

A low temperature makes the model almost always pick the most likely option. A high temperature makes less likely options appear more often. In the code later in this lesson the same claim gets the same label 65 percent of the time at temperature 1 and every time at temperature 0.

### 3.2 Temperature 0 Is Not a Promise

Temperature 0 makes outputs very steady. But most model providers do not promise exactly the same output every time even at temperature 0. Tiny differences in how requests are batched and computed on the GPU can still cause changes. Some reasoning models also do not let you change the temperature at all. So never rely on temperature alone for decisions that must be exact.

### 3.3 Where Variety Helps

Variation is not always bad. When an agent drafts a friendly reply or suggests ideas for a campaign some variety keeps the output fresh. A higher temperature is fine for such creative tasks. The skill is knowing which steps need variety and which need repeatability.

---

## 4. Making Agents More Predictable

Four simple controls make the important parts of an agent steady.

### 4.1 Rules in Code First

![A claim first goes to a rule in code and if a rule applies the label comes from it and otherwise the LLM at temperature 0 with fixed choices gives a label that is validated before it is saved and cached](../images/aad-deterministic-vs-probabilistic-execution/controls.png)

*Rules first. Then the model with fixed choices. Then validation and a cache.*

If a decision can be written as a clear rule write it in code. In the code later in this lesson the model would mostly call claim CLM-102 Medium. The rule makes it High every time because the amount is ₹2.5 lakh.

### 4.2 Fixed Choices

Ask the model to choose from a short fixed list instead of writing free text. Many model APIs offer structured outputs that force the reply to match a JSON schema. A schema whose label field is an enum of High and Medium and Low means the model cannot return fairly urgent. Fewer possible answers means less room for variation.

### 4.3 Validate Every Output

Check every model output in code before using it. An unknown label like fairly urgent should be rejected and retried or sent to a human.

### 4.4 Cache Repeated Answers

When the same input arrives again return the saved answer. A retry of claim CLM-101 should never produce a new opinion. Caching also saves money. **Scaling and Cost Optimization** covers caching in detail.

> **Golden Rule**
> 
> Decisions that affect money or fairness must give the same result for the same input. Use rules and fixed choices and caching to make that happen.

---

## 5. Testing Probabilistic Systems

You cannot test an LLM step with one run and call it done. You need to measure how steady it is.

### 5.1 Run Each Case Many Times

Run every important test case many times and count how often the answer agrees. This number is called the **consistency rate**. A classification step that agrees only 65 percent of the time is not ready for production.

### 5.2 What to Measure

| Measure | What It Tells You |
|---|---|
| Consistency rate | How often the same input gives the same answer |
| Valid output rate | How often the output is one of the allowed choices |
| Accuracy | How often the answer matches the correct label |
| Rule coverage | How many cases are decided by code rules instead of the model |

---

## 6. Measure Consistency in Python

This program simulates the model's sampling so you can see the effect of temperature without an API key. It runs each claim 20 times at three temperatures and reports how often the labels agree. A fixed seed makes the random numbers the same on every run of the program so you can compare results.

### 6.1 The Full Code

```python
import math
import random

CLAIMS = [
    {"id": "CLM-101", "amount": 48000, "model_scores": {"High": 0.45, "Medium": 0.40, "Low": 0.15}},
    {"id": "CLM-102", "amount": 250000, "model_scores": {"High": 0.30, "Medium": 0.60, "Low": 0.10}},
]
ALLOWED_LABELS = {"High", "Medium", "Low"}
HIGH_AMOUNT = 200000


def sample_label(scores, temperature, rng):
    if temperature == 0:
        return max(scores, key=scores.get)
    weights = {label: math.exp(math.log(p) / temperature) for label, p in scores.items()}
    pick = rng.random() * sum(weights.values())
    for label, weight in weights.items():
        pick -= weight
        if pick <= 0:
            return label
    return label


def classify(claim, temperature, rng):
    if claim["amount"] >= HIGH_AMOUNT:
        return "High"
    label = sample_label(claim["model_scores"], temperature, rng)
    if label not in ALLOWED_LABELS:
        raise ValueError(f"unexpected label {label}")
    return label


def consistency(claim, temperature, runs=20, seed=7):
    rng = random.Random(seed)
    labels = [classify(claim, temperature, rng) for _ in range(runs)]
    top = max(sorted(set(labels)), key=labels.count)
    return labels, labels.count(top) * 100 // runs


if __name__ == "__main__":
    for claim in CLAIMS:
        print(claim["id"], "amount", claim["amount"])
        for temperature in (1.0, 0.5, 0):
            labels, percent = consistency(claim, temperature)
            counts = "  ".join(f"{label} {labels.count(label)}" for label in ("High", "Medium", "Low"))
            print(f"  temperature {temperature}: {percent}% agree   {counts}")
        print()
```

### 6.2 What You Will See

Save the file as `claim_priority.py` and run `python claim_priority.py`.

```text
CLM-101 amount 48000
  temperature 1.0: 65% agree   High 13  Medium 6  Low 1
  temperature 0.5: 70% agree   High 14  Medium 5  Low 1
  temperature 0: 100% agree   High 20  Medium 0  Low 0

CLM-102 amount 250000
  temperature 1.0: 100% agree   High 20  Medium 0  Low 0
  temperature 0.5: 100% agree   High 20  Medium 0  Low 0
  temperature 0: 100% agree   High 20  Medium 0  Low 0
```

### 6.3 How the Code Works

1. **model_scores.** Each claim has made up probabilities that stand in for what an LLM might think about the label.
2. **sample_label.** At temperature 0 it always picks the most likely label. At higher temperatures it picks randomly with the scores reshaped by the temperature.
3. **classify.** Applies the rule in code first so large claims are always High. It also rejects any label outside the allowed labels.
4. **consistency.** Runs one claim 20 times and reports what percent of runs agree with the most common label.
5. **The result.** CLM-101 agrees 65 percent of the time at temperature 1 and every time at temperature 0. CLM-102 is always High because of the rule.

### 6.4 Try These Changes Yourself

1. Change the seed to another number and see how the counts at temperature 1 move around while temperature 0 stays the same.
2. Raise `HIGH_AMOUNT` to 300000. CLM-102 is no longer covered by the rule and the model's opinion now decides it.
3. Make the scores for CLM-101 equal and see how low the consistency drops at temperature 1.

---

## 7. Common Mistakes

These mistakes cause agents to behave differently on the same input.

### 7.1 Mistakes Teams Make

- Using a high temperature for classification and routing steps.
- Letting the model write free text where a fixed label is needed.
- Trusting temperature 0 to repeat itself perfectly forever.
- Asking the model again on a retry instead of reusing the saved answer.
- Testing an LLM step once and assuming it always behaves the same way.

> **Golden Rule**
> 
> Measure the consistency rate of every decision step before launch. If the same input does not give the same answer the step is not ready.

---

## 8. Interview Questions

These questions check whether you can make an AI system reliable enough for real users.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why can an LLM give different answers to the same prompt? | It samples each next piece of text from probabilities so a less likely option is sometimes chosen. |
| What does temperature control? | How often less likely options are picked. Low is steady and high is varied. |
| Is temperature 0 fully deterministic? | Not guaranteed. Most providers do not promise identical outputs every time. |
| How do you make an agent decision repeatable? | Rules in code and fixed choices and validation and caching of results. |
| How do you test a probabilistic step? | Run each case many times and measure the consistency rate and accuracy. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plain code is deterministic and LLMs are probabilistic.
- LLMs vary because they sample from probabilities.
- Low temperature makes outputs steady but is not a hard promise.
- Put clear rules in code and give the model fixed choices.
- Validate every output and cache answers for repeated inputs.
- Test decision steps many times and check how often they agree.

### 9.2 What Comes Next

You now know every part of agent architecture. The last lesson of this module **Designing an Agent Architecture from Scratch** puts all of it together into one complete design.

