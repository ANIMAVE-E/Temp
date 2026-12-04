# Evaluator-Optimizer Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluator-optimizer-pattern-m28

Some outputs can be measured with a number. A route has a length and a timetable has clashes and code has tests that pass or fail. An earlier lesson used a model as the evaluator inside a reasoning loop. As an architecture the evaluator is often code or a test suite or a metric. The optimizer proposes changes and keeps only those that improve the score. **The evaluator optimizer pattern** is only as good as its score. If the score leaves out something that matters the optimizer will happily make that thing worse. Good designs put every real requirement into the score or make it a hard rule. They stop on a target or a plateau or a budget and always keep the best result found.

![The optimizer proposes a change. The evaluator scores it. It is kept only if better. The loop stops on a target or plateau or budget. The best result so far is returned](../images/aad-evaluator-optimizer-pattern-m28/overview.png)

*Improve toward a measured number.*

This lesson covers how to design the score and how to stop the loop. It also covers the danger of a score that can be gamed. A Python example then plans a delivery route with a distance only score and with a score that counts late shops.

---

## 1. Understanding Evaluator and Optimizer

These words describe a loop that improves toward a number.

- **Evaluator:** The part that gives each candidate a score.
- **Optimizer:** The part that proposes new candidates.
- **Objective:** What the score measures such as distance or late shops.
- **Hard rule:** A requirement a candidate must never break whatever its score.
- **Plateau:** Many tries in a row with no better score.
- **Gaming the score:** Improving the number while making the real result worse.

> 💡 **Think of It Like This**
> 
> Think of a wholesale shop in Malerkotla whose owner asks a nephew to plan the delivery van route. The nephew tries one order and then swaps two stops and checks if the route got shorter. He keeps every swap that helps.
> 
> The owner then says shortest is not enough. Sherwani Kot needs its milk before the shops open. Now each route is judged by distance and by how many shops are late.
> 
> **The nephew swapping stops is the optimizer. The owner judging each route is the evaluator. Adding late shops to the judgment fixes the score.**

---

## 2. A Real Story: The Shortest Route

Malerkotla is a district town in Punjab. It is known for its old bazaars and its long tradition of communal harmony.

### 2.1 The Setup

A dairy and bakery wholesaler in Malerkotla used an agent to plan the morning van route to seven shops. Owner Mohammad Anwar wanted less fuel spent. Developer Harleen Grewal built an optimizer that swapped stops and an evaluator that scored the total kilometres.

### 2.2 What Went Wrong

The route got much shorter. Yet three shops had to receive milk and bread before set times and the new route reached two of them late. The score had never been told about those times.

Shops sent back fresh goods twice in one week and one moved to another supplier.

![The score counted only kilometres. The route got shorter. Morning shops were reached late. Milk and bread were sent back](../images/aad-evaluator-optimizer-pattern-m28/gamed.png)

*A better number and a worse result.*

### 2.3 Fixing the Score

Harleen rebuilt the evaluator before touching the optimizer.

> 💡 **Step by Step**
> 
> - Each shop with a delivery time got a deadline in the data.
> - The score became kilometres plus a large penalty per late shop.
> - The optimizer kept a change only if the new score was lower.
> - It stopped after 80 failed tries in a row or 400 tries in total.
> - The best route was tested on routes from other days too.
> - Routes with any late shop were shown to the owner before use.

---

## 3. Designing the Score

The score must reflect everything that matters.

![The evaluator score combines distance driven and a late shop penalty and a held out days check and hard rules that are never broken](../images/aad-evaluator-optimizer-pattern-m28/score.png)

*Leave nothing important out of the score.*

| Part | How to Include It |
|---|---|
| Main goal | The base number such as kilometres |
| Important side goals | Penalties large enough to matter |
| Must never happen | Hard rules that reject the candidate |
| Generalising | Score on held out examples too |

> **Golden Rule**
> 
> List every real requirement before you build the optimizer. Whatever the score leaves out the optimizer is free to make worse.

---

## 4. Stop Rules

An optimizer could try changes forever.

- **Target:** Stop once the score is good enough.
- **Plateau:** Stop after many tries with no gain.
- **Budget:** Stop after a set number of tries or rupees or seconds.
- **Keep the best:** Always return the best candidate seen and not the last one.
- **Record history:** Save scores over time to see whether the loop is still learning.

---

## 5. Evaluators That Fit Agents

Different outputs suit different evaluators.

| Output | Evaluator |
|---|---|
| Code | Unit tests and run time |
| Routes or schedules | A simulation with costs and rules |
| SQL queries | Correct rows on test data and speed |
| Prompts | Accuracy on a fixed test set |
| Writing | A model judge with a rubric plus code checks |

### 5.1 When a Model Is the Optimizer

In agent systems the optimizer is often a language model. It proposes a new prompt or a new piece of code or a new plan. The evaluator stays fixed and scores each proposal. Anthropic's public guide on building effective agents lists this evaluator optimizer loop as one of its core workflows. It works well when clear criteria exist and when feedback measurably improves the output.

| System | What the Model Proposes | What Scores It |
|---|---|---|
| DSPy optimizers | Prompts and few shot examples for a pipeline | A metric you write run on a training set |
| Google DeepMind AlphaEvolve | Changes to algorithm code | Automated evaluators that run and measure the code |
| Coding agents with tests | Patches to a code base | The test suite and linters |

The same danger grows with a smarter optimizer. A model can find gaps in the score that a simple swap search never would. This is often called reward hacking and it is an example of Goodhart's law. When a measure becomes a target it stops being a good measure. A coding agent may edit a failing test instead of fixing the bug. A prompt optimizer may overfit to the few examples it is scored on. Keep the evaluator and its test data read only for the optimizer and check the final result on examples it never saw.

This also separates the pattern from the generator critic pattern in the previous lesson. A critic returns a list of issues to fix. An evaluator returns a number to compare. The optimizer keeps a change only if the number improves.

---

## 6. Evaluator and Optimizer in Python

This example plans a van route from a depot to seven shops in Malerkotla. Three shops have deadlines in minutes after the van leaves. The optimizer reverses a slice of the route and keeps the change if the score improves. It gives up after 80 changes in a row that do not help or after 400 in all. One run uses a distance only score and the other adds a penalty of 50 per late shop.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The map positions are made up and the seed is fixed. Random picks use only `rng.random()` because Python keeps that sequence the same across versions for a given seed. So the output below is reproducible.

```python
import math
import random

SHOPS = {
    "Depot": (0, 0, None),
    "Sirhind Gate": (2, 6, 30),
    "Moti Bazar": (8, 1, None),
    "Delhi Gate": (1, 9, 40),
    "Raikot Road": (9, 7, None),
    "Ludhiana Road": (6, 9, None),
    "Sherwani Kot": (4, 2, 15),
    "Jamalpura": (7, 4, None),
}
SPEED = 0.5


def dist(a, b):
    (x1, y1, _), (x2, y2, _) = SHOPS[a], SHOPS[b]
    return math.sqrt((x1 - x2) ** 2 + (y1 - y2) ** 2)


def simulate(route):
    t = 0.0
    km = 0.0
    late = []
    prev = "Depot"
    for shop in route:
        km += dist(prev, shop)
        t = km / SPEED
        deadline = SHOPS[shop][2]
        if deadline is not None and t > deadline:
            late.append(shop)
        prev = shop
    km += dist(prev, "Depot")
    return km, late


def distance_only(route):
    km, _ = simulate(route)
    return km


def with_deadlines(route):
    km, late = simulate(route)
    return km + 50 * len(late)


def optimize(evaluate, rng, budget=400, patience=80):
    route = [s for s in SHOPS if s != "Depot"]
    best = list(route)
    best_score = evaluate(best)
    tries_since = 0
    used = 0
    for used in range(1, budget + 1):
        cand = list(best)
        n = len(cand)
        i = int(rng.random() * n)
        j = int(rng.random() * (n - 1))
        if j >= i:
            j += 1
        i, j = min(i, j), max(i, j)
        cand[i:j + 1] = reversed(cand[i:j + 1])
        score = evaluate(cand)
        if score < best_score:
            best, best_score = cand, score
            tries_since = 0
        else:
            tries_since += 1
        if tries_since >= patience:
            break
    return best, best_score, used


def main():
    start = [s for s in SHOPS if s != "Depot"]
    km, late = simulate(start)
    print(f"starting route     {km:5.1f} km  late shops {late}")
    for name, ev in (("distance only", distance_only), ("with deadlines", with_deadlines)):
        best, score, used = optimize(ev, random.Random(7))
        km, late = simulate(best)
        print(f"{name:<18} {km:5.1f} km  late shops {late}  tries {used}")
        print("   route:", " > ".join(best))


main()
```

### 6.2 What You Will See

Save the file as evaluator_optimizer.py and run `python evaluator_optimizer.py`.

```text
starting route      55.6 km  late shops ['Delhi Gate', 'Sherwani Kot']
distance only       33.5 km  late shops ['Sherwani Kot']  tries 148
   route: Sirhind Gate > Delhi Gate > Ludhiana Road > Raikot Road > Jamalpura > Moti Bazar > Sherwani Kot
with deadlines      35.5 km  late shops []  tries 141
   route: Sherwani Kot > Sirhind Gate > Delhi Gate > Ludhiana Road > Raikot Road > Jamalpura > Moti Bazar
```

### 6.3 How the Code Works

1. **SHOPS.** Each place with a map position and a deadline in minutes or none.
2. **simulate.** Drives the route and returns kilometres and late shops.
3. **distance_only.** Scores just the kilometres.
4. **with_deadlines.** Adds 50 for every late shop.
5. **optimize.** Tries changes and keeps the best and stops on plateau or budget.

Look at the distance only route. It is the shortest at 33.5 km but Sherwani Kot is late. That shop has the tightest deadline of 15 minutes and the shortest loop reaches it last. The route scored with deadlines is 35.5 km with no late shops. Two extra kilometres bought on time delivery for every shop. Both loops stopped well before the 400 try budget once they hit a plateau.

### 6.4 Try These Changes Yourself

1. Lower the late penalty to 1 and see which route wins.
2. Make late shops a hard rule that rejects the route.
3. Run with seeds 5 and 11. The deadline loop gets stuck on a route that still has a late shop. Then run five seeds and keep the best result.

---

## 7. Common Mistakes

These mistakes make the loop improve the wrong thing.

### 7.1 Mistakes Teams Make

- A score that leaves out real requirements.
- Penalties too small to change the result.
- Returning the last candidate instead of the best.
- No plateau or budget stop.
- Checking only on the examples used to optimize.
- Letting the optimizer edit the evaluator.

> **Golden Rule**
> 
> Keep the evaluator out of the optimizer's reach. An optimizer that can change how it is scored will raise its score without improving the real result.

---

## 8. Interview Questions

These questions check whether you understand the evaluator optimizer pattern.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the evaluator do? | Gives each candidate a score. |
| What is gaming the score? | Improving the number while the real result gets worse. |
| How do you add a side goal? | A penalty large enough to matter or a hard rule. |
| Name three stop rules. | Target and plateau and budget. |
| Why test on held out examples? | To check the result is not tuned to a few cases. |
| Which candidate should be returned? | The best one seen. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The score defines what improves.
- Put every requirement in the score or the rules.
- Stop on target or plateau or budget.
- Keep the best candidate.
- Test on days the loop never saw.

### 9.2 What Comes Next

Agents can also learn from their own past attempts. The next lesson **Reflection Pattern** covers an agent that reviews its own run and stores lessons for later.

