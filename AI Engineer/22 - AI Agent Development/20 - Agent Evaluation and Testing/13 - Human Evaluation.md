# Human Evaluation

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-evaluation

Automatic checks and judge models are fast but some questions need people. Is this advice safe? Would a member understand it? Is it polite in the local way? **Human evaluation** means trained people grading agent outputs in an organised way. A good process samples replies fairly and hides which version produced each one. Several raters use the same rubric. Their agreement is measured because one person's view can be biased or simply inconsistent. Where raters disagree they discuss the case and often improve the rubric. The result is a grade that can be trusted and repeated.

![Sample replies. Hide the version and shuffle. Several raters grade with a rubric. Measure their agreement. Use the majority label and discuss disagreements](../images/aad-human-evaluation/overview.png)

*People grade best when the process is fair.*

This lesson covers how to run a fair human evaluation and how to measure rater agreement. It also covers calibration. A Python example then compares a developer's own ratings with blind ratings from three officers.

---

## 1. Understanding Human Evaluation

These words describe organising people to grade agent outputs.

- **Human evaluation:** Trained people grading agent outputs with a shared process.
- **Rater:** A person who grades outputs.
- **Blind rating:** Grading without knowing which version produced the output.
- **Inter rater agreement:** How often raters give the same grade.
- **Cohen's kappa:** An agreement score for two raters that removes the agreement expected by chance.
- **Rubric:** A written list of what a good reply must contain and what makes it poor.
- **Fleiss' kappa:** A chance corrected agreement score for three or more raters grading the same items.
- **Calibration:** A session where raters grade shared examples and align on the rubric.

> 💡 **Think of It Like This**
> 
> Think of a cooking contest at a fair in Jowai. If the cook's own cousin is the only judge the result means little. So the organisers pick three judges and hide which stall each plate came from.
> 
> Before the contest the judges taste two sample plates together and agree what good means. When their marks differ a lot they talk it through.
> 
> **Hiding the stall is blind rating. Three judges give agreement. Tasting samples together first is calibration.**

---

## 2. A Real Story: Rating Your Own Work

Jowai is the headquarters of West Jaintia Hills in Meghalaya. Its markets and the Behdienkhlam festival draw people from across the hills.

### 2.1 The Setup

A federation of women's self help groups in Jowai ran an agent that answered members' questions on savings and loans. Federation head Banteilang Suchiang wanted every new version checked by people. Developer Daphisha Rymbai rated sample replies from the old and new versions herself.

### 2.2 What Went Wrong

Daphisha knew which replies came from her new version. She rated every new reply as good and the new version went live. Members soon complained that replies were friendly but left out interest rates and repayment dates.

Field officers later checked the same replies blind. They judged most new replies as poor. In the meantime several members took loans without knowing the rate.

![The developer rated alone. She knew which version was the latest. The new version looked better. Members got replies without interest rates](../images/aad-human-evaluation/own-ratings.png)

*One rater who knows the answer is not a test.*

### 2.3 A Fair Process

Banteilang set up a proper human evaluation.

> 💡 **Step by Step**
> 
> - Twelve replies were sampled. Six came from the old version and six from the new one.
> - Version labels were hidden and the order was shuffled.
> - Three field officers rated each reply as good or poor.
> - The first round showed low agreement so a rubric was written.
> - The officers met to rate shared examples and agree on the rubric.
> - The second round used the majority label from three raters.

---

## 3. Running a Fair Evaluation

A few rules keep human grades honest.

| Rule | Why |
|---|---|
| Hide the version | Raters cannot favour the new one |
| Shuffle the order | Position does not sway grades |
| Several raters | One person's habits even out |
| Clear rubric | Everyone grades the same things |
| Fair sample | Hard and easy cases both appear |
| Raters who know the field | They spot wrong advice |

> **Golden Rule**
> 
> Never let the builder be the only rater. People who built a version see what they hoped to build and not what users receive.

---

## 4. Measuring Agreement

Agreement tells you whether the grades mean anything. If two careful raters cannot agree on a reply then a single grade on that reply is closer to a coin toss than a measurement.

- **Percent agreement:** The share of items where two raters gave the same grade. It is simple but inflated when most replies share one grade. If 90 percent of replies are good two raters who both say good to everything agree 90 percent of the time without reading anything.
- **Cohen's kappa:** For two raters. It compares observed agreement with the agreement expected by chance from each rater's own habits. 0 means chance level and 1 means perfect. It can go below 0 when raters agree less than chance.
- **Three or more raters:** Use Fleiss' kappa or average Cohen's kappa over every pair of raters. The pair average is often called Light's kappa. Krippendorff's alpha also works when some raters skip some items.
- **Rough guide:** Below 0.4 is weak. 0.4 to 0.6 is moderate. Above 0.6 is good enough to trust for most product decisions. Safety or legal grading should aim higher.
- **Low agreement:** Usually means the rubric is unclear and not that raters are careless.

### 4.1 Choosing the Rating Format

How you ask raters to grade changes how much they agree. Pick the simplest format that answers your question.

| Format | How it works | Best for |
|---|---|---|
| Pass or fail | Each reply is good or poor against the rubric | Release gates and safety checks |
| Scale of 1 to 5 | Each reply gets a score per criterion such as accuracy or tone | Tracking quality over many versions |
| Pairwise preference | Raters see two replies to the same question and pick the better one | Comparing two versions head to head |
| Checklist | Raters tick items such as states the rate and states the due date | Catching missing facts in a known format |

Pass or fail and checklists give the highest agreement because each decision is small. Five point scales feel richer but raters often disagree on whether a reply is a 3 or a 4. Pairwise preference is the format behind public leaderboards such as LMArena (formerly Chatbot Arena) because people find it easier to compare than to score. For the Jowai federation a checklist would have worked well: does the reply state the interest rate and the repayment date and the penalty for late payment?

### 4.2 How Many Replies to Rate

Twelve replies are enough for a lesson but not for a release decision. With 6 replies per version one change of grade moves the pass rate by about 17 points. With 100 replies per version and a pass rate near 80 percent the 95 percent confidence range is still roughly 8 points either side. A practical plan is to rate a few hundred replies when you can afford it and to report the range with the pass rate. Human rating costs time and money so teams usually rate a sample and spend that budget on the hardest and riskiest questions.

### 4.3 Humans and Judge Models Together

The previous lesson on LLM-as-Judge needs human labels to be trusted. A common pattern is to have people grade a few hundred replies and then measure how often the judge model agrees with the human majority label using the same kappa. If agreement is good the judge grades the bulk of replies every day and people keep grading a smaller weekly sample to catch drift. Tools such as LangSmith and Langfuse provide annotation queues for this and Label Studio and Argilla are open source labelling tools that teams use for the same job.

---

## 5. Calibration

Calibration turns a group of raters into a steady team.

![Write the rubric. Calibrate on shared examples. Rate blind. Discuss the disagreements](../images/aad-human-evaluation/process.png)

*Agree on good before grading.*

- **Shared examples:** Everyone rates the same few replies first.
- **Talk through gaps:** Each disagreement shows a rule to write down.
- **Update the rubric:** Add the rules raters agreed on.
- **Repeat now and then:** Raters drift over months.

---

## 6. Measure Rater Agreement in Python

This example has twelve replies. Version A is the old agent and version B is the new one with six replies each. First the developer's own ratings are shown. Then three officers rate blind with no rubric and again after a rubric and a calibration session. For each round the code works out the average Cohen's kappa across pairs of raters. It also takes the majority label and counts replies with any disagreement. Last it prints a shuffled order for the next round.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Ratings are 1 for good and 0 for poor.

```python
import random
from itertools import combinations

VERSIONS = ["A", "B", "A", "B", "B", "A", "A", "B", "B", "A", "B", "A"]

ROUND_1 = {
    "dev": [1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0],
    "officer_1": [1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0],
    "officer_2": [1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1],
    "officer_3": [0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0, 1],
}

ROUND_2 = {
    "officer_1": [1, 0, 1, 0, 1, 1, 0, 0, 0, 1, 0, 1],
    "officer_2": [1, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 1],
    "officer_3": [1, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0, 1],
}


def kappa(a, b):
    n = len(a)
    observed = sum(x == y for x, y in zip(a, b)) / n
    pa, pb = sum(a) / n, sum(b) / n
    expected = pa * pb + (1 - pa) * (1 - pb)
    return (observed - expected) / (1 - expected) if expected < 1 else 1.0


def agreement(ratings):
    pairs = list(combinations(ratings, 2))
    return sum(kappa(ratings[x], ratings[y]) for x, y in pairs) / len(pairs)


def majority(ratings):
    raters = list(ratings.values())
    return [1 if sum(r[i] for r in raters) * 2 > len(raters) else 0 for i in range(len(VERSIONS))]


def pass_rate(labels, version):
    picked = [l for l, v in zip(labels, VERSIONS) if v == version]
    return round(100 * sum(picked) / len(picked))


def show(title, ratings):
    labels = majority(ratings)
    print(title)
    print(f"  raters {len(ratings)}  average kappa {agreement(ratings):.2f}")
    print(f"  good replies by majority  version A {pass_rate(labels, 'A')} percent  version B {pass_rate(labels, 'B')} percent")
    split = [i + 1 for i in range(len(VERSIONS)) if len({r[i] for r in ratings.values()}) > 1]
    print(f"  replies with any disagreement  {len(split)} of {len(VERSIONS)}")
    print()


def main():
    dev = ROUND_1["dev"]
    print("Developer alone and not blind")
    print(f"  version A {pass_rate(dev, 'A')} percent good  version B {pass_rate(dev, 'B')} percent good")
    print()
    show("Round 1  three officers blind with no rubric", {k: v for k, v in ROUND_1.items() if k != "dev"})
    show("Round 2  same officers after a rubric and a calibration session", ROUND_2)
    order = list(range(1, len(VERSIONS) + 1))
    random.Random(3).shuffle(order)
    print("Order shown to raters in the next round  " + " ".join(map(str, order)))


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as human_eval.py and run `python human_eval.py`.

```text
Developer alone and not blind
  version A 67 percent good  version B 100 percent good

Round 1  three officers blind with no rubric
  raters 3  average kappa 0.13
  good replies by majority  version A 83 percent  version B 33 percent
  replies with any disagreement  8 of 12

Round 2  same officers after a rubric and a calibration session
  raters 3  average kappa 0.78
  good replies by majority  version A 83 percent  version B 17 percent
  replies with any disagreement  2 of 12

Order shown to raters in the next round  2 8 11 1 7 12 5 6 3 9 10 4
```

### 6.3 How the Code Works

1. **VERSIONS.** Which version produced each reply and raters never see it.
2. **kappa.** Compares two raters and removes the agreement expected by chance.
3. **agreement.** Averages kappa over every pair of raters.
4. **majority.** Takes the label most raters gave each reply.
5. **pass_rate.** Turns the labels for one version into the percent graded good.
6. **show.** Prints agreement and good rates per version and the count of split replies.
7. **main.** Prints the developer's own grades then both officer rounds and finally a shuffled order with a fixed seed so you get the same order every run.

Look at the developer's ratings. They put the new version B at 100 percent good. The officers in round 1 had a kappa of only 0.13 so their grades were barely better than chance. After calibration kappa rose to 0.78 and only two replies were split. The steady result showed version B at 17 percent good against 83 percent for version A. The new version was worse and only a blind and calibrated process showed it.

### 6.4 Checking With Libraries

In real work you do not need to write kappa yourself. scikit-learn has `cohen_kappa_score` for two raters and statsmodels has `fleiss_kappa` for three or more. This short script checks round 2 with both.

```python
from itertools import combinations

from sklearn.metrics import cohen_kappa_score
from statsmodels.stats.inter_rater import aggregate_raters, fleiss_kappa

ROUND_2 = {
    "officer_1": [1, 0, 1, 0, 1, 1, 0, 0, 0, 1, 0, 1],
    "officer_2": [1, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 1],
    "officer_3": [1, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0, 1],
}

for x, y in combinations(ROUND_2, 2):
    print(f"{x} vs {y}  Cohen's kappa {cohen_kappa_score(ROUND_2[x], ROUND_2[y]):.2f}")

by_reply = list(zip(*ROUND_2.values()))
table, _ = aggregate_raters(by_reply)
print(f"Fleiss' kappa for all three raters {fleiss_kappa(table):.2f}")
```

```text
officer_1 vs officer_2  Cohen's kappa 0.83
officer_1 vs officer_3  Cohen's kappa 0.83
officer_2 vs officer_3  Cohen's kappa 0.68
Fleiss' kappa for all three raters 0.78
```

The three pair scores average to 0.78 which matches the hand written code. Fleiss' kappa also comes out at 0.78 here. The two numbers are not always equal but they are usually close when raters grade every item. The pair scores also show that officer 2 and officer 3 agree a little less than the others so their split replies are the first ones to discuss.

### 6.5 Try These Changes Yourself

1. Add the developer to round 2 and see how kappa changes.
2. Change one officer's round 2 ratings to all 1 and watch kappa.
3. Add a fourth officer and print each pair's kappa.

---

## 7. Common Mistakes

These mistakes make human grades unreliable.

### 7.1 Mistakes Teams Make

- The builder rating their own work.
- Showing raters which version is the latest.
- Using one rater only.
- No rubric or a vague one.
- Ignoring low agreement.
- Sampling only easy replies.
- Using a five point scale when a pass or fail checklist would answer the question.
- Rating too few replies to tell two versions apart.
- Trusting an LLM judge that was never compared with human labels.

> **Golden Rule**
> 
> Measure agreement before trusting human grades. When raters barely agree the fault is usually the rubric and the fix is calibration.

---

## 8. Interview Questions

These questions check whether you can run human evaluation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use human evaluation? | Some qualities need people to judge. |
| What is blind rating? | Grading without knowing which version made the output. |
| Why use several raters? | One person's view can be biased or inconsistent. |
| What is Cohen's kappa? | An agreement score corrected for chance. |
| What does low agreement usually mean? | The rubric is unclear. |
| What is calibration? | Raters grading shared examples to align on the rubric. |
| How do you measure agreement for three raters? | Fleiss' kappa or the average Cohen's kappa over every pair. |
| Why is pairwise preference popular? | People find it easier to pick the better of two replies than to give a score. |
| How do human ratings help an LLM judge? | They are the labels you measure the judge's agreement against. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Hide versions and shuffle the order.
- Use several trained raters.
- Write a clear rubric.
- Measure agreement with kappa.
- Calibrate before the real round.

### 9.2 What Comes Next

Once an agent works it must keep working. The next lesson **Regression Testing** covers catching things that break after a change.

