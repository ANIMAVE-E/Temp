# Small vs Large Models

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-small-vs-large-models

Models come in many sizes. Small models have fewer parameters. They reply in under a second and cost a few paise per call. Large models reason better over long and tricky inputs but they are slower and can cost twenty times more. Neither size is right for everything. A small model answers simple lookups almost as well as a large one. On questions that need several steps of reasoning it can fall far behind. **Choosing between small and large models** means finding where that gap opens for your tasks. Simple and common questions go to the small model. Hard questions where a wrong answer causes harm go to the large one.

![Sort questions by difficulty. Send simple ones to a small model and hard ones to a large model. Measure accuracy per level. The result is fast and cheap and right where it counts](../images/aad-small-vs-large-models/overview.png)

*Use each size where it earns its cost.*

This lesson compares the two sizes and shows how to find where the gap opens. A Python example then measures both on simple and medium and hard questions from strawberry farmers and prices three plans for a day.

---

## 1. Understanding Model Size

These words describe how models differ by size.

- **Parameters:** The learned numbers inside a model. More usually means more skill.
- **Small model:** A fast low cost model good at simple and narrow tasks.
- **Large model:** A slower costly model good at reasoning and long inputs.
- **Difficulty level:** How much reasoning a question needs.
- **Accuracy gap:** How much better the large model does at a given level.
- **Distilled model:** A small model trained to copy a large one on certain tasks.

> 💡 **Think of It Like This**
> 
> Think of a strawberry collection centre in Mahabaleshwar. A young helper at the gate tells farmers the opening time and the day's rate. An experienced agronomist visits twice a week.
> 
> Nobody asks the agronomist the opening time. Nobody asks the gate helper whether two sprays can be mixed.
> 
> **The helper is the small model. The agronomist is the large model. Knowing which question goes to whom is the skill this lesson teaches.**

---

## 2. A Real Story: The Spray Question

Mahabaleshwar is a hill station in Satara district of Maharashtra. Its farms grow much of the strawberry crop of India.

### 2.1 The Setup

A strawberry growers company in Mahabaleshwar ran an agent for its members on chat. It answered rates and timings and grading and crop care. Director Sandeep Bhilare asked for the model bill to come down. Developer Snehal Dalvi moved every question from a large model to a small one and the bill fell by more than ninety percent.

### 2.2 What Went Wrong

Rates and timings stayed correct. Then a farmer asked whether a new fungicide could be mixed with a spray used the week before. The small model said yes with confidence. The mix burned the leaves on two farms during the peak picking weeks.

Members stopped trusting the agent for any crop advice.

![Every question was switched to a small model. Simple answers stayed fine. Spray mixing advice went wrong. Leaves burned on two farms](../images/aad-small-vs-large-models/spray.png)

*Cheap everywhere was costly in one place.*

### 2.3 Finding the Gap

Snehal measured both sizes by difficulty.

> 💡 **Step by Step**
> 
> - Past questions were sorted into simple and medium and hard.
> - Both models answered 200 questions at each level.
> - On simple questions the gap was three points.
> - On hard questions the gap was over thirty points.
> - Hard crop care questions went back to the large model.
> - Everything else stayed on the small one.

---

## 3. Comparing the Two Sizes

Each size has strengths and costs.

![A small model replies in under a second for paise but is weak on reasoning. A large model takes several seconds and rupees per call but is strong on reasoning](../images/aad-small-vs-large-models/compare.png)

*Two tools with different jobs.*

| Point | Small Model | Large Model |
|---|---|---|
| Speed | Under a second | Several seconds |
| Cost per call | Paise | Rupees |
| Simple lookups | Nearly as good | Very good |
| Multi step reasoning | Often weak | Strong |
| Long documents | May lose track | Handles them better |
| Running on own servers | Often possible | Hard and costly |

> **Golden Rule**
> 
> Measure the accuracy gap at each difficulty level before choosing. The average gap hides the one level where the small model fails badly.

---

## 4. Where Small Models Shine

Small models fit many agent jobs well.

- **Classifying intent:** Is this about rates or grading or crop care.
- **Pulling fields:** Name and phone and plot number from a message.
- **Short replies from known facts:** Timings and rates from a table.
- **Formatting:** Turning results into a neat message.
- **First checks:** Spotting spam or empty messages.

---

## 5. Where Large Models Are Worth It

Some tasks justify the cost.

- **Multi step plans:** Picking plans across plots and weather.
- **Safety questions:** Chemicals and health and money.
- **Long inputs:** Contracts and reports with many pages.
- **Tricky tool use:** Choosing among many tools with complex arguments.
- **Rare cases:** Questions unlike anything seen before.

---

## 6. Small and Large in Python

This example gives a small and a large model a skill for each difficulty level. Each model answers 200 questions at every level and the accuracy is printed. A day of 1000 questions is then priced three ways. These are the small model for all and the large model for all and the small model for simple and medium questions with the large one for hard questions.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Costs and skills are made up for teaching.

```python
import random

MODELS = {
    "small": {"rs_per_call": 0.04, "seconds": 0.8, "skill": {"simple": 0.96, "medium": 0.86, "hard": 0.55}},
    "large": {"rs_per_call": 1.10, "seconds": 5.5, "skill": {"simple": 0.98, "medium": 0.96, "hard": 0.91}},
}

QUESTIONS = [
    ("simple", "What time does the collection centre open?"),
    ("simple", "What is today's rate for grade A berries?"),
    ("medium", "Which grade do berries with small marks fall in?"),
    ("medium", "How many punnets fit in one crate for Pune?"),
    ("hard", "Can I mix this fungicide with the spray I used last week?"),
    ("hard", "Plan picking for three plots with rain on Thursday."),
]

MIX = {"simple": 700, "medium": 250, "hard": 50}


def trial(model, level, rng, n=200):
    s = MODELS[model]["skill"][level]
    return sum(rng.random() < s for _ in range(n)) / n


def main():
    rng = random.Random(5)
    print("Accuracy by question level over 200 tries each")
    print("level    small  large  gap")
    acc = {}
    for level in MIX:
        a = trial("small", level, rng)
        b = trial("large", level, rng)
        acc[level] = {"small": a, "large": b}
        print(f"{level:<8} {a:>5.0%}  {b:>5.0%}  {b - a:>+4.0%}")
    print()
    print("Example questions")
    for level, q in QUESTIONS:
        print(f"  {level:<7} {q}")
    print()
    total = sum(MIX.values())
    print(f"A day of {total} questions")
    print("plan                      right  wrong  cost Rs  avg wait s")
    plans = {
        "small for all": {lvl: "small" for lvl in MIX},
        "large for all": {lvl: "large" for lvl in MIX},
        "small simple and medium": {"simple": "small", "medium": "small", "hard": "large"},
    }
    for name, plan in plans.items():
        right = sum(MIX[l] * acc[l][plan[l]] for l in MIX)
        cost = sum(MIX[l] * MODELS[plan[l]]["rs_per_call"] for l in MIX)
        wait = sum(MIX[l] * MODELS[plan[l]]["seconds"] for l in MIX) / total
        print(f"{name:<25} {right:>5.0f}  {total - right:>5.0f}  {cost:>7.0f}  {wait:>10.1f}")


main()
```

### 6.2 What You Will See

Save the file as small_vs_large.py and run `python small_vs_large.py`.

```text
Accuracy by question level over 200 tries each
level    small  large  gap
simple     95%    98%   +3%
medium     90%    96%   +7%
hard       60%    91%  +31%

Example questions
  simple  What time does the collection centre open?
  simple  What is today's rate for grade A berries?
  medium  Which grade do berries with small marks fall in?
  medium  How many punnets fit in one crate for Pune?
  hard    Can I mix this fungicide with the spray I used last week?
  hard    Plan picking for three plots with rain on Thursday.

A day of 1000 questions
plan                      right  wrong  cost Rs  avg wait s
small for all               919     81       40         0.8
large for all               973     27     1100         5.5
small simple and medium     934     66       93         1.0
```

### 6.3 How the Code Works

1. **MODELS.** Cost and wait and skill per level for each size.
2. **MIX.** How many questions of each level arrive in a day.
3. **trial.** Runs one model on 200 questions of one level.
4. **plans.** Three ways to assign levels to models.
5. **main.** Prints accuracy per level and the right answers and cost and wait for each plan.

Look at the gaps. On simple questions the large model was only three points better. On hard ones it was thirty one points better. Using the small model for all saved the most money but gave 81 wrong answers. The mixed plan cost Rs 93 instead of Rs 1100 and kept the waits near one second. About 35 of its 66 wrong answers were simple questions and about 26 were medium ones. Only about 5 were hard questions where an error can harm a crop.

### 6.4 Try These Changes Yourself

1. Raise the number of hard questions to 300 and price the plans again.
2. Add a medium sized model and a fourth plan.
3. Give each wrong hard answer a cost of Rs 500 and add it to each plan.

---

## 7. Common Mistakes

These mistakes come from treating size as a single choice.

### 7.1 Mistakes Teams Make

- Moving everything to a small model to save money.
- Keeping everything on a large model out of fear.
- Looking only at average accuracy.
- Ignoring the harm a wrong answer causes.
- Never testing small models on real questions.
- Forgetting that waiting time matters to users.

> **Golden Rule**
> 
> Keep questions about safety and money on the stronger model. Saving a rupee on a call is never worth a wrong answer that hurts someone.

---

## 8. Interview Questions

These questions check whether you understand model size trade offs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where do small models do well? | Simple lookups and classifying and pulling fields. |
| Where do large models earn their cost? | Multi step reasoning and safety questions. |
| Why is average accuracy misleading? | It hides the level where the gap is large. |
| What is a distilled model? | A small model trained to copy a large one. |
| What else besides accuracy matters? | Cost and waiting time and harm of errors. |
| How do you find the gap? | Test both sizes at each difficulty level. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Small is fast and cheap but weak at reasoning.
- Large is strong but slow and costly.
- Measure the gap by difficulty level.
- Keep risky questions on the stronger model.
- Mix sizes to cut cost without losing trust.

### 9.2 What Comes Next

Mixing sizes needs a way to send each question to the right model. The next lesson **Model Routing** covers how to build that decision into the agent.

