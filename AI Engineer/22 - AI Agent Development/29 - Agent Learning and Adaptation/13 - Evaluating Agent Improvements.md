# Evaluating Agent Improvements

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluating-agent-improvements

Every change to an agent is meant to make it better. A new prompt or a tuned model or extra memory is tried and a score goes up. Often that rise is luck. Thirty test cases can swing ten points from chance alone. Agents also give different answers on different runs. An overall gain can hide a big loss for one group of users. **Evaluating agent improvements** means comparing versions in a way that survives these traps. Both versions run on the same cases. The set is large and each version runs more than once to see past noise. The difference comes with a range and not one number. Results are broken down by group before anyone decides to ship.

![Run the same cases for both versions. Use a large set and several runs. Get a range for the difference. Break down by group. Decide with clear numbers](../images/aad-evaluating-agent-improvements/overview.png)

*Prove the change helped.*

This lesson covers fair comparisons and how many cases you need. It also covers ranges and group breakdowns and online tests. A Python example then compares two versions of a flood helpline agent.

---

## 1. Understanding Fair Comparison

These words describe telling real gains from luck.

- **Paired comparison:** Running both versions on exactly the same cases.
- **Sample size:** The number of cases in the comparison.
- **Noise:** Random swings in scores from chance and model randomness.
- **Confidence range:** The spread of differences that fit the data.
- **Segment:** A group of cases such as one language or one region.
- **A/B test:** Sending some live users to each version and comparing results.

> 💡 **Think of It Like This**
> 
> Think of two boatmen in Dhemaji racing to the relief camp. One wins a single trip on a calm morning. That proves little.
> 
> A fair test sends both on the same route many times in all kinds of weather. It notes who is faster against the current and who is faster with it.
> 
> **The same route is a paired comparison. Many trips is sample size. Checking each kind of weather is a segment breakdown.**

---

## 2. A Real Story: Thirty Cases

Dhemaji is a district in upper Assam on the north bank of the Brahmaputra. Floods from rivers coming down from Arunachal hit it almost every year.

### 2.1 The Setup

A disaster relief office in Dhemaji ran a helpline agent that answered flood questions in English and Assamese and Mising. Officer Bhaskar Gogoi wanted faster answers during the monsoon. Developer Anjali Pegu wrote a new prompt and tested it on thirty questions.

### 2.2 What Went Wrong

The new version scored ten points higher on the thirty cases and was shipped that day. During the next flood Assamese callers got worse answers about camp locations. The thirty cases had few Assamese questions and the gain had been luck.

The office took three days to notice and switch back.

![The new version won on thirty cases. It was shipped the same day. Assamese answers got worse. Flood calls went unanswered](../images/aad-evaluating-agent-improvements/lucky.png)

*A small test hid a real loss.*

### 2.3 Comparing Properly

Anjali set up a fairer comparison.

> 💡 **Step by Step**
> 
> - She built 800 cases with each language in its real share.
> - Both versions ran on the same cases.
> - She worked out a range for the difference and not one number.
> - Results were split by language.
> - The new version was run several times to see its spread.
> - Only versions that won overall and lost in no group were shipped.

---

## 3. Checks for a Fair Comparison

Four habits remove most false wins.

![A fair comparison uses paired cases and repeat runs and a confidence range and a group breakdown](../images/aad-evaluating-agent-improvements/checks.png)

*Habits that stop false wins.*

| Check | What It Stops |
|---|---|
| Paired cases | Wins from easier questions |
| Enough cases | Wins from small sample luck |
| Repeat runs | Wins from one lucky run |
| Confidence range | Trusting a gain that could be zero |
| Group breakdown | Hidden losses for some users |

> **Golden Rule**
> 
> Report the range of the difference and not just the two scores. A gain whose range includes zero is not yet a gain.

### 3.1 How Many Cases Are Enough

A quick sum shows why thirty cases mislead. Suppose an agent truly succeeds 80 percent of the time. The standard error of its score is the square root of 0.8 times 0.2 divided by the number of cases. With 30 cases that is about 7.3 points. So a 95 percent range is roughly 14 points either side of the true score. With 800 cases it shrinks to under 3 points.

Comparing two versions needs even more. To see a 3 point gain clearly with each version on its own set of cases you need about 1,400 cases per version. Running both on the same cases removes the noise from easier or harder questions and usually needs far fewer. That is why paired cases are the first habit in the table above.

---

## 4. Offline and Online Tests

Test sets and live traffic answer different questions.

| Test | Strength | Limit |
|---|---|---|
| Offline set | Fast and repeatable | May not match real users |
| Shadow run | Real inputs with no risk | No user reaction |
| A/B test | Real users and outcomes | Slower and needs care |

---

## 5. Reading Results

A few rules keep decisions honest.

- **Fix the cases first:** Do not change the test set after seeing results.
- **Look at losses:** List cases the new version got wrong that the old got right.
- **Weigh groups:** A loss for a vulnerable group can outweigh a small overall gain.
- **Count cost and speed:** A small gain may not justify a slower or dearer agent.
- **Write it down:** Record the numbers behind every ship decision.

---

## 6. Comparing Versions in Python

This example has two helpline versions with hidden success rates by language. Version B is better in English but worse in Assamese and Mising. A quick check on thirty cases is run first. Then both versions run on the same 800 cases. A bootstrap gives a 95 percent range for the difference. Results are split by language and B is run five more times to see its spread.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. String seeds keep each run fixed.

```python
import random

TRUE_RATE = {
    "A": {"English": 0.80, "Assamese": 0.78, "Mising": 0.70},
    "B": {"English": 0.86, "Assamese": 0.70, "Mising": 0.64},
}
MIX = {"English": 0.40, "Assamese": 0.45, "Mising": 0.15}


def make_cases(n, rng):
    langs = list(MIX)
    return [{"id": i, "lang": rng.choices(langs, weights=[MIX[l] for l in langs])[0]} for i in range(n)]


def run(version, cases, seed):
    rng = random.Random(f"{version}-{seed}")
    return [1 if rng.random() < TRUE_RATE[version][c["lang"]] else 0 for c in cases]


def mean(xs):
    return sum(xs) / len(xs)


def bootstrap_diff(a, b, rng, rounds=2000):
    n = len(a)
    diffs = []
    for _ in range(rounds):
        idx = [rng.randrange(n) for _ in range(n)]
        diffs.append(mean([b[i] for i in idx]) - mean([a[i] for i in idx]))
    diffs.sort()
    return diffs[int(0.025 * rounds)], diffs[int(0.975 * rounds)]


def by_lang(cases, scores):
    out = {}
    for lang in MIX:
        vals = [s for c, s in zip(cases, scores) if c["lang"] == lang]
        out[lang] = (mean(vals), len(vals))
    return out


def main():
    small = make_cases(30, random.Random(12))
    a, b = run("A", small, 12), run("B", small, 12)
    print(f"Quick check on 30 cases   A {mean(a):.0%}   B {mean(b):.0%}   B looks better by {mean(b) - mean(a):+.0%}")
    big = make_cases(800, random.Random(4))
    a, b = run("A", big, 2), run("B", big, 2)
    low, high = bootstrap_diff(a, b, random.Random(5))
    print(f"Same cases for both on 800   A {mean(a):.0%}   B {mean(b):.0%}   difference {mean(b) - mean(a):+.1%}")
    print(f"  95 percent range of the difference  {low:+.1%} to {high:+.1%}")
    print()
    print("By language")
    sa, sb = by_lang(big, a), by_lang(big, b)
    for lang in MIX:
        (ra, n), (rb, _) = sa[lang], sb[lang]
        flag = "  <- worse" if rb < ra - 0.03 else ""
        print(f"  {lang:<9} cases {n:>3}   A {ra:.0%}   B {rb:.0%}{flag}")
    print()
    print("Repeat runs of B on the 800 cases")
    print("  " + "  ".join(f"{mean(run('B', big, s)):.1%}" for s in range(10, 15)))


main()
```

### 6.2 What You Will See

Save the file as evaluate_improvements.py and run `python evaluate_improvements.py`.

```text
Quick check on 30 cases   A 77%   B 87%   B looks better by +10%
Same cases for both on 800   A 78%   B 73%   difference -4.9%
  95 percent range of the difference  -9.1% to -0.7%

By language
  English   cases 325   A 79%   B 84%
  Assamese  cases 328   A 83%   B 66%  <- worse
  Mising    cases 147   A 66%   B 65%

Repeat runs of B on the 800 cases
  76.8%  73.6%  75.0%  75.9%  75.4%
```

### 6.3 How the Code Works

1. **TRUE_RATE.** Hidden success chances for each version and language.
2. **run.** Scores a version on a list of cases with a seed.
3. **bootstrap_diff.** Resamples cases many times to get a range for the difference.
4. **by_lang.** Splits scores by language.
5. **main.** Runs the small check and the paired check and the breakdown and repeats.

Look at the quick check. B looked ten points better on thirty cases. On 800 paired cases B was about five points worse. The range ran from minus 9.1 to minus 0.7 so the loss was real. By language B gained in English but fell from 83 to 66 percent in Assamese. Five repeat runs of B ranged from 73.6 to 76.8 percent on the very same cases which shows how much one run can move.

### 6.4 Try These Changes Yourself

1. Make B equal to A in Assamese and check the range again.
2. Use 100 paired cases and see how wide the range gets.
3. Add a rule that blocks shipping when any language drops by five points.

---

## 7. Common Mistakes

These mistakes let false wins reach users.

### 7.1 Mistakes Teams Make

- Shipping after a small test.
- Different cases for each version.
- One run per version.
- Only an overall score.
- Changing the test set after seeing results.
- Ignoring cost and speed in the decision.

> **Golden Rule**
> 
> Break results down by user group before shipping. An overall gain can hide a serious loss for the users who need help most.

---

## 8. Interview Questions

These questions check whether you can evaluate improvements.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a paired comparison? | Both versions on the same cases. |
| Why can thirty cases mislead? | Chance alone can swing scores by many points. |
| What does a confidence range show? | The spread of differences that fit the data. |
| Why repeat runs? | Agents give different answers on different runs. |
| Why break down by group? | To catch losses hidden in an overall gain. |
| What does an A/B test add? | Real user outcomes. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run both versions on the same cases.
- Use many cases and several runs.
- Report a range for the difference.
- Break results down by group.
- Confirm big changes with live tests.

### 9.2 What Comes Next

Improving one thing must not break another. The last lesson of this course **Avoiding Performance Regressions** covers how to protect what already works.

