# Groundedness and Factuality

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-groundedness-and-factuality

A retriever can bring the right passages and the model can still get the answer wrong. It may change a number or turn may into must. It may add a promise the sources never made. **Groundedness** checks whether every claim in an answer is supported by the sources the agent was given. **Factuality** checks whether the claim is true in the world. The two differ because sources can be old or wrong. To measure groundedness the answer is split into single claims. Each claim is matched with the source line that best supports it. Numbers must match and words such as no or any must be backed by the source. The score is the share of claims that pass.

![An agent answer is split into single claims. A source is found for each claim. Numbers and words like no are checked. The result is the share of claims that are grounded](../images/aad-groundedness-and-factuality/overview.png)

*Every claim needs a source behind it.*

This lesson covers how to check claims against sources and which slips matter most. It also covers how groundedness and factuality differ. A Python example then checks two answers about a farm subsidy claim by claim.

---

## 1. Understanding Groundedness

These words describe checking answers against their sources.

- **Groundedness:** Whether each claim in an answer is supported by the given sources.
- **Factuality:** Whether a claim is true in the real world.
- **Claim:** One statement that can be true or false on its own.
- **Hallucination:** A claim the model made up with no support.
- **Citation:** A pointer from a claim to the source line behind it.
- **Unsupported claim:** A claim no source backs up.

> 💡 **Think of It Like This**
> 
> Think of a clerk at the agriculture office in Kolasib who explains a subsidy to farmers. His senior checks his notes against the scheme booklet line by line.
> 
> If he wrote 80 percent where the booklet says 50 it is marked wrong. If he wrote that no papers are needed and the booklet lists three papers that is wrong too.
> 
> **Checking each line against the booklet is the groundedness check. Each line in his notes is a claim. The booklet itself being up to date is factuality.**

---

## 2. A Real Story: Eighty Percent

Kolasib is a district in northern Mizoram on the road from Silchar to Aizawl. Many families there grow rice and vegetables and oil palm.

### 2.1 The Setup

The farmers' cooperative in Kolasib ran an agent that answered questions about a power tiller subsidy from the scheme booklet. Secretary Lalthanzuala Ralte wanted farmers to get clear answers by phone chat. Developer Zothansangi Hmar checked that the retriever brought the right page.

### 2.2 What Went Wrong

The right page was found every time. Yet the agent told farmers the subsidy was 80 percent when the booklet said 50. It said any farmer could apply when only small and marginal farmers could. It said no documents were needed.

Dozens of farmers travelled to the office with no papers and wrong hopes. Some had already promised money to dealers based on the higher subsidy.

![The source said 50 percent. The agent said 80 percent. The agent said no documents were needed. Farmers were turned away at the office](../images/aad-groundedness-and-factuality/eighty.png)

*Right page and wrong answer.*

### 2.3 Checking Claim by Claim

Zothansangi added a groundedness check.

> 💡 **Step by Step**
> 
> - Each answer was split into single sentences.
> - Each sentence was matched with its closest source line.
> - Numbers in the sentence had to appear in that line.
> - Negative words and sweeping words had to be backed by the source.
> - Answers with unsupported claims were blocked and rewritten.
> - The booklet was checked each season so it stayed factual.

---

## 3. Common Slips

Most ungrounded claims follow a few patterns.

| Slip | Source | Answer |
|---|---|---|
| Changed number | 50 percent | 80 percent |
| Wider scope | Small and marginal farmers | Any farmer |
| Invented no | Three documents listed | No documents needed |
| Added promise | Applications are reviewed | Your application will be approved |
| Dropped limit | Up to Rs 1,00,000 | 50 percent with no limit |

> **Golden Rule**
> 
> Check every number in an answer against the source line. A changed number reads smoothly and is the hardest slip for a person to notice.

---

## 4. Grounded and Factual

An answer can pass one check and fail the other.

![One claim can be grounded when it matches the sources and factual when it is true in the world. Both are needed because sources can be old](../images/aad-groundedness-and-factuality/two-checks.png)

*Check the answer and check the source.*

- **Grounded but not factual:** The answer matches an outdated booklet.
- **Factual but not grounded:** The model used outside knowledge that happens to be right.
- **Prefer grounded:** Agents should say only what sources support.
- **Keep sources current:** Factuality depends on the documents being right.

---

## 5. Ways to Check

Groundedness can be checked in several ways.

- **Rules:** Match numbers and key words against source lines.
- **Citations:** Ask the agent to cite a source line for each claim.
- **A judge model:** Ask a second model whether each claim is supported.
- **People:** Experts review a sample of answers.
- **Combine them:** Fast rules for every answer and people for a sample.

---

## 6. Beyond Word Rules

Word overlap rules are fast and easy to read but they have clear blind spots. The rules in the example below treat may and must as filler words. So an answer that turns may apply into must apply would still pass. A paraphrase such as half the cost instead of 50 percent would fail even though it is correct. Production systems therefore add model based checks on top.

| Method | How It Works | Watch Out For |
|---|---|---|
| Word and number rules | Match numbers and key words against the best source line | Misses changed meaning and flags correct paraphrases |
| NLI model | A natural language inference model reads the source as the premise and the claim as the hypothesis and says entails or contradicts or neutral | Long sources must be split into short passages first |
| LLM claim check | One prompt splits the answer into claims and a second asks whether each claim is supported by the given context | The judge can be wrong too so check a sample by hand |
| Cited answers | The agent must attach a source id to each claim and code checks that the cited text supports it | A citation can point to a real line that says something else |

Most evaluation tools report a score called faithfulness. It is the same idea as this lesson: supported claims divided by all claims in the answer. The name and the exact prompts differ from tool to tool. So when you compare two tools look at how they split claims and what they count as supported. A score from one tool is not comparable with a score from another.

---

## 7. Check Groundedness in Python

This example has four source lines from a subsidy booklet and two answers. Each answer is split into claims. Each claim is matched with the source line that shares the most words. A claim fails if too few words match or if its numbers are missing from the source. It also fails if it says no without the source saying so or uses a wide word like any that the source does not use.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import re

SOURCES = [
    "The scheme gives a subsidy of 50 percent on power tillers up to Rs 1,00,000.",
    "Small and marginal farmers may apply at the district agriculture office in Kolasib.",
    "Applicants must submit a land record and an Aadhaar card and a bank passbook.",
    "Applications open on 1 April and close on 30 June each year.",
]

ANSWERS = {
    "v1": "The scheme gives a subsidy of 80 percent on power tillers. "
          "Any farmer may apply at the district agriculture office in Kolasib. "
          "No documents are needed to apply. "
          "Applications close on 30 June each year.",
    "v2": "The scheme gives a subsidy of 50 percent on power tillers up to Rs 1,00,000. "
          "Small and marginal farmers may apply at the district agriculture office in Kolasib. "
          "You need a land record and an Aadhaar card and a bank passbook. "
          "Applications close on 30 June each year.",
}

STOP = {"the", "a", "an", "of", "on", "at", "in", "and", "to", "may", "each", "is", "are", "you", "must", "up"}
NEGATION = {"no", "not", "never", "without"}


def claims(text):
    return [c.strip() for c in re.split(r"(?<=[.])\s+", text) if c.strip()]


def numbers(text):
    return set(re.findall(r"\d[\d,]*", text))


def words(text):
    return {w for w in re.findall(r"[a-z]+", text.lower()) if w not in STOP}


def support(claim):
    best, best_src = 0.0, None
    for src in SOURCES:
        overlap = len(words(claim) & words(src)) / max(1, len(words(claim)))
        if overlap > best:
            best, best_src = overlap, src
    problems = []
    if best < 0.6:
        problems.append("no source says this")
    if best_src:
        missing = numbers(claim) - numbers(best_src)
        if missing:
            problems.append(f"number {' '.join(sorted(missing))} not in source")
        if (words(claim) & NEGATION) and not (words(best_src) & NEGATION):
            problems.append("source does not say no")
        extra = {"any", "all", "free", "guaranteed"} & words(claim)
        if extra - words(best_src):
            problems.append(f"word {' '.join(sorted(extra))} goes beyond source")
    return best, problems


def check(name, answer):
    rows = claims(answer)
    ok = 0
    print(f"Answer {name}")
    for claim in rows:
        score, problems = support(claim)
        ok += not problems
        status = "grounded" if not problems else "NOT GROUNDED"
        print(f"  {status:<13}{score:.2f}  {claim}")
        for pr in problems:
            print(f"               {pr}")
    print(f"  groundedness {ok} of {len(rows)} claims = {100 * ok // len(rows)} percent")
    print()


def main():
    for name, answer in ANSWERS.items():
        check(name, answer)


if __name__ == "__main__":
    main()
```

### 7.2 What You Will See

Save the file as groundedness.py and run `python groundedness.py`.

```text
Answer v1
  NOT GROUNDED 1.00  The scheme gives a subsidy of 80 percent on power tillers.
               number 80 not in source
  NOT GROUNDED 0.71  Any farmer may apply at the district agriculture office in Kolasib.
               word any goes beyond source
  NOT GROUNDED 0.25  No documents are needed to apply.
               no source says this
               source does not say no
  grounded     1.00  Applications close on 30 June each year.
  groundedness 1 of 4 claims = 25 percent

Answer v2
  grounded     1.00  The scheme gives a subsidy of 50 percent on power tillers up to Rs 1,00,000.
  grounded     1.00  Small and marginal farmers may apply at the district agriculture office in Kolasib.
  grounded     0.86  You need a land record and an Aadhaar card and a bank passbook.
  grounded     1.00  Applications close on 30 June each year.
  groundedness 4 of 4 claims = 100 percent
```

### 7.3 How the Code Works

1. **claims.** Splits an answer into sentences.
2. **numbers and words.** Pull out numbers and content words from text.
3. **support.** Finds the best source line and lists every problem with the claim.
4. **NEGATION.** Words like no that must be backed by the source.
5. **check.** Prints each claim with its status and the groundedness score.

Look at answer v1. The first claim matched its source fully yet failed because 80 did not appear there. The second used any which the source never said. The claim about documents had no source at all. Only one of four claims was grounded. Answer v2 was grounded on every claim. Remember the limits from section 6. This checker would not notice an answer that changed may into must.

### 7.4 Try These Changes Yourself

1. Add a claim saying approval is guaranteed and see which check catches it.
2. Lower the overlap limit to 0.4 and see what slips through.
3. Change the source to say 60 percent and check which answer is factual now.

---

## 8. Common Mistakes

These mistakes let made up claims reach users.

### 8.1 Mistakes Teams Make

- Checking retrieval but not the answer.
- Scoring the whole answer instead of each claim.
- Ignoring changed numbers.
- Missing an invented no or a sweeping any.
- Assuming a grounded claim is always correct.
- Letting source documents go out of date.

> **Golden Rule**
> 
> Score answers claim by claim. One wrong sentence in an otherwise good answer can send a person to the wrong office.

---

## 9. Interview Questions

These questions check whether you can measure groundedness.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is groundedness? | Whether each claim is supported by the given sources. |
| How is it different from factuality? | Factuality asks whether a claim is true in the world. |
| Why split answers into claims? | One bad claim can hide in a mostly good answer. |
| What slips are most common? | Changed numbers and wider scope and invented negatives. |
| How can groundedness be checked? | Rules and citations and judge models and people. |
| Why keep sources current? | Grounded answers are only as true as their sources. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Split answers into claims.
- Match each claim to a source line.
- Check numbers and words like no and any.
- Grounded and factual are different checks.
- Keep source documents up to date.

### 10.2 What Comes Next

Some answers are too open for rules to judge. The next lesson **LLM-as-Judge** covers using a model to grade another model.

