# Model Selection for Agents

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-model-selection-for-agents

Every agent call goes to some model. Teams often pick the biggest and newest one and use it for everything. That choice feels safe but it has a price. Big models are slower and can cost twenty or thirty times more per token. Many agent tasks are simple and a smaller model handles them just as well. **Model selection** means choosing the model for each kind of task from evidence. You write down what each task needs in quality and speed and cost. You test several models on real examples of that task. Then you pick the lowest priced model that passes all of them. When new models come out you run the same tests again.

![Write down the needs per task. Test models on your own tasks. Measure quality and speed and price. Pick the cheapest that passes. Test again when models change](../images/aad-model-selection-for-agents/overview.png)

*Choose from evidence and not from habit.*

This lesson covers the factors that matter when choosing a model and how to compare models fairly. A Python example then tests three models on three kinds of school office questions and picks one for each.

---

## 1. Understanding Model Selection

These words come up when teams compare models.

- **Model selection:** Choosing which model handles a type of job.
- **Requirement:** A need a task must meet such as quality above 92 percent.
- **Evaluation set:** Real examples of a task with known good answers.
- **Price per token:** What a provider charges for input and output tokens.
- **p95 latency:** The time within which 95 out of 100 replies arrive.
- **Context window:** How much text a model can read in one call.

> 💡 **Think of It Like This**
> 
> Think of a boarding school office in Panchgani hiring help for the front desk. The principal does not hire a senior teacher to answer questions about visiting hours.
> 
> A trained clerk answers those well and quickly. Fee disputes go to the accounts head who knows the rules. Each job gets the person who can do it well at a fair cost.
> 
> **Each kind of question is a task. The clerk and accounts head are models of different sizes. Matching them to the work is model selection.**

---

## 2. A Real Story: The Biggest Model

Panchgani is a hill town in Satara district of Maharashtra. It is known for its boarding schools and the flat table land above the Krishna valley.

### 2.1 The Setup

A boarding school in Panchgani ran an agent that answered parents about visiting days and fees and leave for students. Bursar Vaishali Jagtap wanted parents to get answers on the school app instead of calling. Developer Omkar Shinde used the largest model from his provider for every message because it scored best in public tests.

### 2.2 What Went Wrong

Replies took up to eight seconds and parents often sent the same question twice. The bill for the model grew every month as more parents joined. Most questions were simple ones like visiting hours that any small model could answer.

Parents went back to phoning the office and the bursar asked why the app cost so much.

![The biggest model answered every question. Replies took eight seconds. The bill grew every month. Parents gave up and phoned instead](../images/aad-model-selection-for-agents/biggest.png)

*Bigger was slower and costlier with no gain on easy questions.*

### 2.3 Choosing From Evidence

Omkar tested models on the school's own questions.

> 💡 **Step by Step**
> 
> - He split messages into three kinds which were general questions and fees and leave.
> - He set needs of 92 percent quality and replies within four seconds.
> - Eighty real questions of each kind were collected with correct answers.
> - He ran three models on every question and timed them.
> - For each kind the cheapest model that met both needs was picked.
> - He saved the test so it could run again on new models.

---

## 3. What Matters When Choosing

Five factors decide most choices.

![Model choice depends on answer quality and speed of the reply and price per token and features like tools and context](../images/aad-model-selection-for-agents/factors.png)

*Weigh all four for each task.*

| Factor | Question to Ask |
|---|---|
| Quality | Does it get this task right often enough |
| Speed | Do replies arrive within the time users accept |
| Price | What does one task cost at our token counts |
| Features | Does it support tool calls and the context we need |
| Data rules | Can our data be sent to this provider |

> **Golden Rule**
> 
> Test models on your own tasks and not on public leaderboards. A model that tops a public test may still fail at your forms and your rules.

---

## 4. Comparing Models Fairly

A fair test gives every model the same chance.

- **Same examples:** Every model answers the same questions.
- **Same prompt:** Or a prompt tuned for each model with equal effort.
- **Enough examples:** At least fifty per task so one lucky answer does not decide.
- **Measure slow replies:** Look at p95 and not only the average time.
- **Count real tokens:** Price the actual prompt and answer lengths.

---

## 5. One Model or Several

Using one model for all tasks is simple. Using several saves money but adds work.

| Approach | Good Side | Cost |
|---|---|---|
| One large model | Simple and high quality | Slow and costly |
| One small model | Fast and cheap | Fails on hard tasks |
| Model per task | Right size for each job | More tests to maintain |

---

## 6. Model Selection in Python

This example uses three made up models called large and medium and small with their own prices and speeds and skill per task. It runs each model on 80 questions of three kinds. Quality and p95 time and cost are measured for each pair. The code then picks the cheapest passing model and compares the daily bill with using the large model for all.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Prices are in dollars per million tokens and are turned into rupees at 85. The numbers are made up for teaching.

```python
import random

MODELS = {
    "large": {"price_in": 3.0, "price_out": 15.0, "latency": 6.0, "skill": {"faq": 0.98, "fees": 0.97, "leave": 0.96}},
    "medium": {"price_in": 0.8, "price_out": 4.0, "latency": 2.5, "skill": {"faq": 0.97, "fees": 0.93, "leave": 0.88}},
    "small": {"price_in": 0.1, "price_out": 0.4, "latency": 0.9, "skill": {"faq": 0.95, "fees": 0.78, "leave": 0.70}},
}

TASKS = {"faq": 600, "fees": 250, "leave": 150}
NEEDS = {"min_quality": 0.92, "max_p95": 4.0}
TOKENS_IN, TOKENS_OUT = 1500, 300


def evaluate(name, kind, rng, n=80):
    m = MODELS[name]
    correct = sum(rng.random() < m["skill"][kind] for _ in range(n))
    times = sorted(rng.gauss(m["latency"], m["latency"] * 0.2) for _ in range(n))
    p95 = times[int(0.95 * (n - 1))]
    cost = (TOKENS_IN * m["price_in"] + TOKENS_OUT * m["price_out"]) / 1_000_000
    return correct / n, p95, cost


def main():
    rng = random.Random(11)
    print(f"Needs: quality >= {NEEDS['min_quality']:.0%}  p95 <= {NEEDS['max_p95']} s")
    print()
    print("task   model    quality  p95 s  Rs per 1000 tasks  passes")
    picks = {}
    for kind in TASKS:
        options = []
        for name in MODELS:
            q, p95, cost = evaluate(name, kind, rng)
            ok = q >= NEEDS["min_quality"] and p95 <= NEEDS["max_p95"]
            rupees = cost * 1000 * 85
            print(f"{kind:<6} {name:<8} {q:>6.0%}  {p95:>5.1f}  {rupees:>17.0f}  {'yes' if ok else 'no'}")
            if ok:
                options.append((rupees, name))
        picks[kind] = min(options)[1] if options else "large"
        print()
    print("Picked model per task:", picks)
    big = sum(TASKS[k] for k in TASKS) * evaluate("large", "faq", random.Random(1))[2] * 85
    mixed = sum(TASKS[k] * evaluate(picks[k], k, random.Random(1))[2] * 85 for k in TASKS)
    print(f"Daily cost with large for all  Rs {big:.0f}")
    print(f"Daily cost with picked models  Rs {mixed:.0f}")


main()
```

### 6.2 What You Will See

Save the file as model_selection.py and run `python model_selection.py`.

```text
Needs: quality >= 92%  p95 <= 4.0 s

task   model    quality  p95 s  Rs per 1000 tasks  passes
faq    large       95%    8.4                765  no
faq    medium      98%    3.2                204  yes
faq    small       96%    1.2                 23  yes

fees   large       96%    8.2                765  no
fees   medium      95%    3.3                204  yes
fees   small       79%    1.2                 23  no

leave  large       96%    8.5                765  no
leave  medium      94%    3.1                204  yes
leave  small       82%    1.2                 23  no

Picked model per task: {'faq': 'small', 'fees': 'medium', 'leave': 'medium'}
Daily cost with large for all  Rs 765
Daily cost with picked models  Rs 95
```

### 6.3 How the Code Works

1. **MODELS.** Price and speed and skill per task for three models.
2. **NEEDS.** The quality and time each task must meet.
3. **evaluate.** Runs one model on 80 tasks and returns quality and p95 and cost per task.
4. **main.** Prints every result and picks the cheapest passing model for each task.

Look at the table. The large model was right often but its p95 was over eight seconds so it failed the speed need. The small model was enough for general questions. Fees and leave needed the medium model. The daily cost fell from about Rs 765 to Rs 95. Notice also that medium scored 98 percent on general questions and large scored 95 even though large has more skill. With 80 examples a gap of a few points can be pure chance. Use more examples or repeat the run before trusting a small difference.

### 6.4 Try These Changes Yourself

1. Raise the time limit to ten seconds and see which models pass.
2. Add a fourth task kind where only the large model is good enough.
3. Lower the evaluation size to 10 and run with other seeds.

---

## 7. Common Mistakes

These mistakes waste money or hurt quality.

### 7.1 Mistakes Teams Make

- Picking the biggest model out of habit.
- Trusting public scores over tests on real tasks.
- Comparing average speed and ignoring slow replies.
- Pricing with guesses instead of real token counts.
- Testing on too few examples.
- Never testing again when new models arrive.

> **Golden Rule**
> 
> Pay only for the quality a task truly requires. Extra quality that nobody uses is the most common waste in agent bills.

---

## 8. Interview Questions

These questions check whether you can choose models well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is model selection? | Choosing a model per task type from evidence. |
| Which five factors matter most? | Quality and speed and price and features and data rules. |
| Why not trust public leaderboards? | Your tasks and rules differ from theirs. |
| What is the selection rule? | The lowest priced model that passes all needs. |
| Why watch p95 latency? | Slow replies upset users even when the average is fine. |
| When should you test again? | When new models or prices appear. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Write needs for each kind of task.
- Test models on your own examples.
- Measure quality and p95 and real cost.
- Pick the cheapest that passes.
- Repeat when models change.

### 9.2 What Comes Next

Size is the biggest choice of all. The next lesson **Small vs Large Models** looks at when each size makes sense.

