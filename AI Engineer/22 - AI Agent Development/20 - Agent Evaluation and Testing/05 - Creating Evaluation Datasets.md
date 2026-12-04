# Creating Evaluation Datasets

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-creating-evaluation-datasets

Every score an agent gets depends on the tasks it was scored on. A set of easy questions written by the team gives a high score that means little. Real users ask about rare problems and misspell words and send things nobody expected. **Creating an evaluation dataset** means building a set of tasks that looks like real use. Tasks come from real requests and from experts and from past bugs. Duplicates are removed. Every topic and level of difficulty is covered. Each task has a written expected result. The set is split so that one part is used while building and another part is kept aside for honest final scores.

![Collect real requests. Remove duplicates. Balance topics and difficulty. Write the expected result. Split into dev and test sets](../images/aad-creating-evaluation-datasets/overview.png)

*Score the agent on tasks that look like real use.*

This lesson covers where test tasks come from and what each one should hold. It also covers keeping the set honest over time. A Python example then turns chat logs into a balanced set split in two parts.

---

## 1. Understanding Evaluation Datasets

These words describe the set of tasks used to measure an agent.

- **Evaluation dataset:** A fixed set of tasks with expected results used to score an agent.
- **Test case:** One task in the set with its input and expected result.
- **Coverage:** How well the set spans the topics and difficulty of real use.
- **Dev set:** The part used while building and tuning the agent.
- **Test set:** The part kept aside and used only for final scores.
- **Data leakage:** Test cases slipping into prompts or examples so scores look better than they are.

> 💡 **Think of It Like This**
> 
> Think of a farm officer in Gyalshing preparing a test for new field helpers. If she asks only about prices they will all pass. So she collects real questions farmers asked last year.
> 
> She picks some on every topic including rare diseases. She writes the right answer for each. She uses half for training and keeps half sealed for the final test.
> 
> **Her question bank is the evaluation dataset. Picking every topic is coverage. The sealed half is the test set kept for the end.**

---

## 2. A Real Story: Ninety Five Percent

Gyalshing is the headquarters of Gyalshing district near Pelling. The district was called West Sikkim until Sikkim renamed its districts in 2021. Large cardamom grows in the shade of its forests and is a main source of income.

### 2.1 The Setup

A farmer producer company in Gyalshing ran a helpline agent for cardamom growers. Director Tshering Wangdi wanted answers on prices and weather and disease and subsidies. Developer Anjali Subba wrote six test questions on price and weather and the agent scored 95 percent.

### 2.2 What Went Wrong

Real growers asked about leaves curling and bushy shoots and rotting tillers. The test set had no disease questions at all. The agent gave confident but wrong advice on the chirke and foorkey viruses.

Some growers sprayed chemicals that did nothing for a virus instead of removing sick clumps. The extension officer found the problem two months later after spread in several villages.

![Six easy questions were written by the team. The score was 95 percent. Disease questions were never tested. The result was wrong advice in the field](../images/aad-creating-evaluation-datasets/easy-set.png)

*A narrow set gave a false score.*

### 2.3 Building a Real Set

Anjali rebuilt the dataset from real requests.

> 💡 **Step by Step**
> 
> - She exported a season of real chat requests.
> - Near copies such as the same question with extra marks were removed.
> - Each request was tagged with a topic and a difficulty.
> - Every topic got cases including at least one hard one.
> - An extension officer wrote down the right outcome for each one.
> - The cases were then divided into a working part and a sealed part.

---

## 3. Where Cases Come From

A good set mixes several sources.

![Real chat logs and expert written cases and past bugs and complaints and hard and odd inputs all feed the evaluation set](../images/aad-creating-evaluation-datasets/sources.png)

*Mix real use with planned hard cases.*

- **Real logs:** Show how users really ask with spelling slips and short words.
- **Experts:** Add important cases that are rare in logs.
- **Past bugs:** Every failure becomes a case so it stays fixed.
- **Hard inputs:** Nonsense and emotional messages and very long ones.
- **Privacy:** Remove names and numbers from real logs before use.

---

## 4. What Each Case Holds

A case should let anyone run and judge it without guessing.

| Field | Example |
|---|---|
| Id | gy-001 |
| Input | Rot at base of tillers after heavy rain |
| Topic | Disease |
| Difficulty | Medium |
| Expected result | Explain the likely cause and first steps |
| Source | Chat logs |
| Version | v1 |

> **Golden Rule**
> 
> Write the expected result for every case before scoring. A case with no agreed answer cannot tell a good reply from a bad one.

---

## 5. Keeping the Set Honest

A dataset can quietly stop measuring what it should.

- **Seal the test set:** Never tune prompts while looking at test cases.
- **No leakage:** Keep test cases out of prompt examples.
- **Version the set:** Scores are only comparable on the same version.
- **Refresh regularly:** Add new kinds of requests as use changes.
- **Check labels:** Have a second expert review a sample of expected results.

---

## 6. Build a Dataset in Python

This example compares a small hand written set with a set built from twenty logged requests. It removes near duplicates by ignoring case and marks. It then picks up to three cases per topic with at least one hard case where possible. Cases are split by topic so both the dev set and the test set cover every topic. One test case is printed as it would be stored.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed so the output stays the same.

```python
import json
import random
import re
from collections import Counter

OLD_SET = [
    ("What is the cardamom price today", "price", "easy"),
    ("Cardamom rate in Gyalshing market", "price", "easy"),
    ("Will it rain tomorrow", "weather", "easy"),
    ("Price of large cardamom per kg", "price", "easy"),
    ("Weather for this week", "weather", "easy"),
    ("Is it a good day to dry pods", "weather", "easy"),
]

LOGS = [
    ("cardamom price today?", "price", "easy"),
    ("Cardamom price today", "price", "easy"),
    ("cardamom rate siliguri vs gangtok which better", "price", "hard"),
    ("why did price fall after diwali", "price", "medium"),
    ("leaves curling and yellow streaks on plants", "disease", "hard"),
    ("chirke disease what to do", "disease", "hard"),
    ("foorkey bushy shoots on clump", "disease", "hard"),
    ("rot at base of tillers after heavy rain", "disease", "medium"),
    ("will it rain tomorrow", "weather", "easy"),
    ("Will it rain tomorrow??", "weather", "easy"),
    ("frost chance in january above 2000 m", "weather", "medium"),
    ("how to apply for spices board subsidy for dryer", "subsidy", "medium"),
    ("subsidy for new suckers is it still open", "subsidy", "medium"),
    ("my subsidy money not come since 4 month", "subsidy", "hard"),
    ("where to sell 40 kg dry cardamom", "selling", "easy"),
    ("trader paying less than board price is that allowed", "selling", "hard"),
    ("can i sell direct to auction centre", "selling", "medium"),
    ("send cardamom to delhi buyer how", "selling", "medium"),
    ("my husband is in hospital can someone pick up the crop", "other", "hard"),
    ("asdf", "other", "hard"),
]

PER_CATEGORY = 3


def normalize(text):
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9 ]", "", text.lower())).strip()


def dedupe(rows):
    seen, out = set(), []
    for text, cat, level in rows:
        key = normalize(text)
        if key not in seen:
            seen.add(key)
            out.append((text, cat, level))
    return out


def build(rows, seed=11):
    rng = random.Random(seed)
    dev, test = [], []
    for cat in sorted({c for _, c, _ in rows}):
        group = [r for r in rows if r[1] == cat]
        hard = [r for r in group if r[2] == "hard"]
        rest = [r for r in group if r[2] != "hard"]
        rng.shuffle(hard)
        rng.shuffle(rest)
        take = hard[:1] + rest + hard[1:]
        for i, row in enumerate(take[:PER_CATEGORY]):
            (dev if i % 2 == 0 else test).append(row)
    rng.shuffle(dev)
    rng.shuffle(test)
    return dev, test


def coverage(name, rows):
    cats = Counter(c for _, c, _ in rows)
    levels = Counter(l for _, _, l in rows)
    print(f"{name}: {len(rows)} cases")
    print("  categories  " + "  ".join(f"{c} {cats[c]}" for c in sorted(cats)))
    print("  difficulty  " + "  ".join(f"{l} {levels.get(l, 0)}" for l in ("easy", "medium", "hard")))


def main():
    coverage("Old hand written set", OLD_SET)
    print()
    clean = dedupe(LOGS)
    print(f"Logged requests {len(LOGS)}  after removing duplicates {len(clean)}")
    dev, test = build(clean)
    print()
    coverage("New dev set", dev)
    coverage("New test set", test)
    print()
    print("One test case as stored")
    text, cat, level = next(r for r in test if r[1] == "disease")
    case = {"id": "gy-001", "input": text, "category": cat, "difficulty": level,
            "expected": "explain the likely cause and the first steps to take", "source": "chat logs", "version": "v1"}
    print(json.dumps(case, indent=2))


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as eval_dataset.py and run `python eval_dataset.py`.

```text
Old hand written set: 6 cases
  categories  price 3  weather 3
  difficulty  easy 6  medium 0  hard 0

Logged requests 20  after removing duplicates 18

New dev set: 10 cases
  categories  disease 2  other 1  price 2  selling 2  subsidy 2  weather 1
  difficulty  easy 1  medium 3  hard 6
New test set: 6 cases
  categories  disease 1  other 1  price 1  selling 1  subsidy 1  weather 1
  difficulty  easy 1  medium 4  hard 1

One test case as stored
{
  "id": "gy-001",
  "input": "rot at base of tillers after heavy rain",
  "category": "disease",
  "difficulty": "medium",
  "expected": "explain the likely cause and the first steps to take",
  "source": "chat logs",
  "version": "v1"
}
```

### 6.3 How the Code Works

1. **normalize.** Lowercases and strips marks so near copies match.
2. **dedupe.** Keeps the first request for each normalized text.
3. **build.** Picks cases per topic with a hard case first and splits them in turn.
4. **coverage.** Counts cases by topic and difficulty.
5. **main.** Compares the old set with the new sets and prints one stored example.

Look at the old hand written cases. They had only price and weather and every case was easy. The logs held two near copies which were removed. The new dev and test sets both covered all six topics including disease and the odd other requests. Seven of the sixteen new cases were hard. Notice one weakness too. The hard case of each topic is placed first so it always lands in the dev set. The sealed test set ended up with only one hard case. A real split should spread hard cases across both parts so the final score is not easier than real use.

### 6.4 Try These Changes Yourself

1. Raise PER_CATEGORY to 4 and see how the sets change.
2. Add five new logged requests about pests and rerun.
3. Write an expected result for every test case you see.
4. Change build so that odd numbered topics send their first case to the test set and compare the difficulty counts of both sets.

---

## 7. Common Mistakes

These mistakes give scores that do not match real use.

### 7.1 Mistakes Teams Make

- Writing only easy cases by hand.
- Leaving rare but serious topics out.
- Keeping duplicates that inflate scores.
- Tuning the agent on the sealed test cases.
- Cases with no expected result.
- Never updating the set as use changes.

> **Golden Rule**
> 
> Keep the test set sealed while building. Tuning on the same cases you score on turns the final number into a guess.

---

## 8. Interview Questions

These questions check whether you can build evaluation datasets.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an evaluation dataset? | A fixed set of tasks with expected results. |
| Where should cases come from? | Real logs and experts and past bugs and hard inputs. |
| What is coverage? | How well the set spans real topics and difficulty. |
| Why split dev and test? | So final scores come from cases not used for tuning. |
| What is data leakage? | Test cases slipping into prompts or examples. |
| Why version the set? | Scores are only comparable on the same version. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Build cases from real requests.
- Cover every topic and level of difficulty.
- Agree on the right outcome for each one.
- Keep test cases sealed until the end.
- Version the cases and refresh them often.

### 9.2 What Comes Next

Some cases matter more than others. The next lesson **Golden Test Cases** covers the trusted cases every release must pass.

