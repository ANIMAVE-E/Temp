# Evaluation in Production

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluation-in-production

A test set checks an agent before launch. Real users then ask things the test set never had. New schemes are announced and products change and people phrase questions in new ways. An agent that scored well in testing can slowly give worse answers while every system metric stays green. **Evaluation in production** keeps scoring answers after launch. Cheap automatic checks run on every live run. A random sample is scored more deeply by a judge model or by people. User feedback such as thumbs down is added. The scores are tracked week by week and broken down by topic so a drop points to its cause.

![Live runs happen every day. A small random sample is taken. It is scored with checks and a judge. User feedback is added. A weekly quality score is shown with topics](../images/aad-evaluation-in-production/overview.png)

*Keep scoring after launch.*

This lesson covers the signals used to judge live answers and how to sample them. It also covers how to spot drift in the questions users bring. A Python example then scores five weeks of a farm scheme agent when a new scheme appears.

---

## 1. Understanding Production Evaluation

These words describe judging answers after launch.

- **Online evaluation:** Scoring real answers from live users.
- **Offline evaluation:** Scoring on a fixed test set before release.
- **Sampling:** Picking a small random share of runs to score deeply.
- **Groundedness check:** Testing whether an answer matches its source.
- **Judge model:** A language model given a scoring guide called a rubric. It reads another answer and gives it a score.
- **Drift:** A change over time in what users ask or how the agent answers.
- **Implicit feedback:** Signals like retries or handoffs that hint at bad answers.
- **Calibration:** Checking that a judge agrees with careful human reviewers before its scores are trusted.

> 💡 **Think of It Like This**
> 
> Think of a farm help desk in Tseminyu where a supervisor listens to five random calls each day. She also reads every complaint slip.
> 
> One week she hears callers asking about a new piggery scheme. The staff keep saying no such scheme exists. She catches it in days instead of months.
> 
> **The five random calls are the sample. Complaint slips are user feedback. Callers asking about something new is drift.**

---

## 2. A Real Story: No Such Scheme

Tseminyu is a district in Nagaland and the home of the Rengma Naga people. It lies on the highway north of Kohima.

### 2.1 The Setup

The agriculture office in Tseminyu ran an agent that answered farmers about government schemes. It drew answers from a set of scheme documents. Officer Kevilhuninuo Rengma wanted fewer people waiting at the block office. Developer Asüle Kent tested the agent on twenty questions before launch and all passed.

### 2.2 What Went Wrong

In the third week the state announced a piggery scheme with a short sign up window. Its document was not yet loaded. Farmers asked about it and the agent said no such scheme existed. Uptime and speed and cost all looked normal.

Many farmers missed the sign up date. The office heard about it only when a village council wrote a letter.

![The test set passed before launch. A new state scheme was announced. The agent said no such scheme existed. Farmers missed the sign up date](../images/aad-evaluation-in-production/drift.png)

*Green system metrics hid falling answer quality.*

### 2.3 Scoring Live Answers

Asüle added evaluation on live runs.

> 💡 **Step by Step**
> 
> - Ten percent of runs were sampled at random each week.
> - A groundedness check compared each answer with its source.
> - A judge gave each sampled answer a score from one to five.
> - Thumbs down counts were added for all runs.
> - Scores were split by topic.
> - A drop below 85 percent grounded raised an alert.

The alert fired in the third week after the next new scheme was announced. The topic split showed almost every failing sample was about that scheme. Asüle loaded its document within two days instead of waiting for a letter. Each failing question also went into the offline test set so the next release is checked against it.

---

## 3. Signals of Live Quality

No single signal is enough so several are combined.

![Live quality combines automatic checks on every run and judge scores on a sample and thumbs and complaints and people reviewing a few runs](../images/aad-evaluation-in-production/signals.png)

*Cheap signals on all runs and deep ones on a few.*

| Signal | Coverage | Cost |
|---|---|---|
| Format and rule checks | Every run | Very low |
| Groundedness check | Every run or a sample | Low |
| Judge model score | A sample | Medium |
| User feedback | Runs where users react | Free |
| Implicit signals such as retries and handoffs to staff | Every run | Free |
| Human review | A small sample | High |

Thumbs are useful but biased. Most users never press them and angry users press them more. That is why feedback is tracked as a trend and never used as the quality score on its own. Implicit signals help fill the gap. A farmer who asks the same question twice in a minute or asks for a human is telling you the first answer did not help.

> **Golden Rule**
> 
> Sample runs at random for deep scoring. Picking only complaints or only easy runs gives a score that does not match what most users receive.

---

## 4. Watching for Drift

Drift often shows up first in the questions themselves.

- **Track topics:** Group questions into topics and watch their shares.
- **Watch new topics:** A topic that was rare and is now common needs a look.
- **Split scores by topic:** A drop in one topic hides in the total.
- **Feed back:** Add failing live cases to the offline tests.
- **Check sources:** New topics often need new documents.

In practice topics come from a cheap classifier or from clustering question embeddings each week. Compare each topic share with the same share over the last four weeks. A share that doubles or a cluster that did not exist before is worth a look even when the overall score has not moved yet.

---

## 5. Offline and Online Together

Both kinds of evaluation are needed.

| Point | Offline | Online |
|---|---|---|
| When | Before release | After release |
| Data | Fixed test set | Real user questions |
| Catches | Known problems | New and changing problems |
| Speed of feedback | Minutes | Days |
| Risk | Misses real world change | Users see problems first |

---

## 6. Making Live Scores Trustworthy

A weekly score is only useful if it is right. Two things can mislead you. The judge may disagree with people and a small sample may move by chance.

### 6.1 Check the Judge Against People

Before trusting a judge model ask two or three people to score the same twenty to fifty sampled answers with the same rubric. Turn the scores into pass or fail and measure agreement. Plain agreement looks high even for a lazy judge that passes almost everything. So also compute **Cohen kappa**. It measures agreement above what chance alone would give. A kappa above about 0.7 is usually good enough to track trends. Repeat this check whenever you change the judge prompt or the judge model.

```python
human = [5, 1, 5, 2, 5, 5, 1, 4, 5, 1, 5, 2, 5, 5, 1, 5, 3, 5, 1, 5]
judge = [5, 1, 5, 3, 5, 4, 1, 4, 5, 2, 5, 4, 5, 5, 1, 5, 5, 5, 1, 4]

human_pass = [s >= 4 for s in human]
judge_pass = [s >= 4 for s in judge]
n = len(human)

agree = sum(h == j for h, j in zip(human_pass, judge_pass)) / n
p_h = sum(human_pass) / n
p_j = sum(judge_pass) / n
chance = p_h * p_j + (1 - p_h) * (1 - p_j)
kappa = (agree - chance) / (1 - chance)

missed = [i for i in range(n) if judge_pass[i] and not human_pass[i]]
print(f"Agreement on pass or fail: {agree:.0%}")
print(f"Agreement expected by chance: {chance:.0%}")
print(f"Cohen kappa: {kappa:.2f}")
print("Judge passed but people failed:", missed)
```

```text
Agreement on pass or fail: 90%
Agreement expected by chance: 54%
Cohen kappa: 0.78
Judge passed but people failed: [11, 16]
```

The judge agrees on 18 of 20 answers. Both misses are answers the judge passed and people failed. That is the common direction because judges tend to be lenient. Read those two answers and tighten the rubric where the judge went wrong.

### 6.2 Small Samples Are Noisy

Fifty sampled answers a week is cheap but the score moves a lot by chance. A **Wilson interval** gives the range the true rate probably sits in. Use it before raising an alarm on a small change.

```python
import math


def wilson(passed, n, z=1.96):
    p = passed / n
    centre = (p + z * z / (2 * n)) / (1 + z * z / n)
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return centre - half, centre + half


for passed, n in [(53, 55), (35, 44), (440, 500)]:
    low, high = wilson(passed, n)
    print(f"{passed}/{n} grounded = {passed / n:.0%}  likely true rate {low:.0%} to {high:.0%}")
```

```text
53/55 grounded = 96%  likely true rate 88% to 99%
35/44 grounded = 80%  likely true rate 65% to 89%
440/500 grounded = 88%  likely true rate 85% to 91%
```

With about fifty samples a few points of change mean little. A drop from 96 to 80 percent is real because the ranges barely overlap. If you need to see small changes either sample more or run the cheap groundedness check on every run and keep the judge for a sample.

### 6.3 Privacy and Cost

- **Mask personal data:** Remove phone numbers and Aadhaar numbers and names before logs reach a judge or a reviewer.
- **Set a judge budget:** A judge call can cost as much as the agent call. Fix the sample rate from a monthly budget.
- **Score later in a batch:** Run judges on a queue of stored runs and not inside the user request so users never wait.
- **Version everything:** Store the agent version and the judge prompt version with each score so a change in score can be traced.

Tracing tools such as LangSmith and Langfuse and Arize Phoenix can attach scores to stored traces and run judge evaluators on a sample of live traffic. The ideas in this lesson are the same whichever tool you use.

---

## 7. Evaluate in Production in Python

This example runs five hundred scheme questions a week for five weeks. From week three about thirty percent of questions ask about a new scheme the agent does not know. Each week ten percent of runs are sampled. They get a groundedness check and a judge score. Thumbs down counts and the share of the new topic are tracked. The last line splits failing samples by topic.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The judge is a simple stand in so no API key is needed.

```python
import random
from collections import defaultdict

RNG = random.Random(29)
SOURCES = {
    "pm kisan": "PM-KISAN pays Rs 6000 a year in three parts",
    "soil card": "Soil Health Card is free from the block office",
    "new scheme": "State piggery scheme gives two piglets and feed for six months",
}
SAMPLE_RATE = 0.10


def agent_answer(topic, week):
    if topic == "new scheme":
        return "There is no such scheme for farmers"
    if RNG.random() < 0.05:
        return "Please contact the office"
    return SOURCES[topic]


def topic_for(week):
    if week >= 3 and RNG.random() < 0.3:
        return "new scheme"
    return RNG.choice(["pm kisan", "soil card"])


def grounded(answer, topic):
    words = set(SOURCES[topic].lower().split())
    hits = sum(w in words for w in answer.lower().split())
    return hits / max(1, len(answer.split())) > 0.6


def judge(answer, topic):
    return 5 if grounded(answer, topic) else (2 if "contact" in answer else 1)


def main():
    offline = [(t, agent_answer(t, 0)) for t in ["pm kisan", "soil card"] * 10]
    passed = sum(grounded(a, t) for t, a in offline)
    print(f"Offline test set before launch: {passed}/{len(offline)} grounded")
    print()
    print("week  runs  sampled  grounded  judge avg  thumbs down  new topic share")
    for week in range(1, 6):
        runs = []
        for _ in range(500):
            t = topic_for(week)
            a = agent_answer(t, week)
            thumbs = "down" if (not grounded(a, t) and RNG.random() < 0.3) else None
            runs.append((t, a, thumbs))
        sample = [r for r in runs if RNG.random() < SAMPLE_RATE]
        g = sum(grounded(a, t) for t, a, _ in sample) / len(sample)
        j = sum(judge(a, t) for t, a, _ in sample) / len(sample)
        down = sum(th == "down" for _, _, th in runs)
        new = sum(t == "new scheme" for t, _, _ in runs) / len(runs)
        flag = "  <- quality drop" if g < 0.85 else ""
        print(f"{week:>4}  {len(runs):>4}  {len(sample):>7}  {g:>8.0%}  {j:>9.1f}  {down:>11}  {new:>15.0%}{flag}")
    print()
    bad = defaultdict(int)
    for t, a, _ in sample:
        if not grounded(a, t):
            bad[t] += 1
    print("Week 5 failing sample by topic:", dict(bad))


main()
```

### 7.2 What You Will See

Save the file as production_eval.py and run `python production_eval.py`.

```text
Offline test set before launch: 20/20 grounded

week  runs  sampled  grounded  judge avg  thumbs down  new topic share
   1   500       55       96%        4.9            7               0%
   2   500       67       96%        4.9            5               0%
   3   500       44       80%        4.2           42              27%  <- quality drop
   4   500       42       71%        3.9           53              31%  <- quality drop
   5   500       43       79%        4.2           55              29%  <- quality drop

Week 5 failing sample by topic: {'new scheme': 8, 'pm kisan': 1}
```

### 7.3 How the Code Works

1. **agent_answer.** Answers from sources and denies the new scheme.
2. **topic_for.** Picks a topic with the new scheme appearing from week three.
3. **grounded.** Checks how much of the answer matches the source text.
4. **judge.** Gives a score from one to five.
5. **main.** Samples runs and prints weekly scores and the failing topics.

Look at the offline line. All twenty test questions passed. Live scores were 96 percent in the first two weeks. In week three grounded answers fell to 80 percent and thumbs down jumped from 5 to 42. The new topic share rose to 27 percent. In week five eight of the nine failing samples were about the new scheme. Notice that week five scored 79 percent and week four scored 71 percent with the same drift. That gap is sampling noise from about forty samples a week as section 6.2 explains.

### 7.4 Try These Changes Yourself

1. Add the new scheme to the sources in week four and watch scores recover.
2. Lower the sample rate to two percent and see how noisy the scores become.
3. Add the failing questions to the offline tests.
4. Print the Wilson range from section 6.2 next to each weekly grounded score.

---

## 8. Common Mistakes

These mistakes let quality fall without anyone seeing.

### 8.1 Mistakes Teams Make

- Stopping evaluation after launch.
- Watching only uptime and speed.
- Scoring only complaints instead of a random sample.
- One total score with no split by topic.
- Never adding live failures to the tests.
- Ignoring thumbs down data.
- Trusting a judge that was never checked against people.
- Raising alarms on a few points of change from a tiny sample.
- Sending personal data to a judge model without masking it.

> **Golden Rule**
> 
> Add failing live questions to your offline tests. Each one makes the next release harder to break in the same way.

---

## 9. Interview Questions

These questions check whether you understand production evaluation.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why evaluate after launch? | Users ask things the test set never had. |
| Why sample at random? | So the score matches what most users receive. |
| What is drift? | A change over time in questions or answers. |
| Which checks run on every run? | Cheap format and rule checks. |
| Why split scores by topic? | A drop in one topic hides in the total. |
| What happens to live failures? | They join the offline tests. |
| How do you know a judge model can be trusted? | Compare it with human scores on the same sample and check kappa. |
| Why can a weekly score move without a real change? | A small sample is noisy. Check the confidence range first. |
| Why not use thumbs down as the quality score? | Few users press it and unhappy users press it more. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Keep scoring after launch.
- Run cheap checks on all runs.
- Score a random sample deeply.
- Track topics for drift.
- Check the judge against people.
- Read small sample scores with a range.
- Feed failures back into tests.

### 10.2 What Comes Next

All these numbers need one place to be seen. The next lesson **Agent Performance Dashboards** covers building views that teams use.

