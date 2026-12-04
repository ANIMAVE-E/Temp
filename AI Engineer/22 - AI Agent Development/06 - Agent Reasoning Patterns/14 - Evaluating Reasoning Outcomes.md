# Evaluating Reasoning Outcomes

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluating-reasoning-outcomes

A change to an agent's prompt or model or tools can make it better in one way and quietly worse in another. Trying a handful of questions by hand cannot tell you which. Evaluating reasoning outcomes means running the agent on a fixed set of real questions after every change. You score not just whether the answer was right but whether it was reached the right way. You also check whether it comes out the same every time and what it cost. Only a version that is at least as good as today's goes live.

![A test set is run through the new version a few times. Answers and steps and cost are scored. If the new version is as good as the current one it is released. If not it is blocked and fixed first](../images/aad-evaluating-reasoning-outcomes/overview.png)

*Every change faces the same test questions. Only a version at least as good as today's is released.*

This lesson explains what to measure in an agent's reasoning and how to collect test questions from what users really ask. You will also learn to set a release gate that blocks a worse version. You will build an evaluation in Python that compares three versions of an agent and catches a regression that looked like an improvement.

---

## 1. Understanding Reasoning Evaluation

Evaluation uses a few simple pieces that you set up once and reuse for every change.

- **Test set:** A fixed list of real questions with known good answers. It is the same for every version you test.
- **Expected outcome:** The right answer for each question as checked by someone who knows the domain.
- **Required steps:** The tools or checks a good run must use for that question.
- **Metric:** A number that summarises one quality across all the test questions. Such as the share of right answers.
- **Baseline:** The scores of the version running today. New versions are compared with it.
- **Release gate:** The rule that decides whether a new version may go live.
- **Judge:** A model that scores qualities like tone against a written rubric.

> 💡 **Think of It Like This**
> 
> Think of a hockey stick factory in Jalandhar. Every batch has sticks pulled out and tested for weight and balance and flex against the same standard.
> 
> When the factory switches to a new glue supplier the first batch looks shinier than ever. It still goes through the same tests before shipping. If the sticks crack under the flex test the batch does not leave the factory however good it looks.
> 
> **The sample sticks are the test questions. Weight and balance and flex are the metrics. The old batches set the baseline. The rule that a batch must pass before shipping is the release gate.**

---

## 2. A Real Story: The Friendlier Prompt

Jalandhar is one of India's biggest centres for sports goods. Hundreds of small makers export balls and bats and gloves and sticks around the world.

### 2.1 The Setup

Harpreet Kaur runs the helpdesk of an exporters' association in Jalandhar. Its agent answers members' questions about product codes and export incentive rates and freight and filing dates. Members said the replies felt cold. So the team rewrote the prompt to sound warmer.

### 2.2 What Went Wrong

The team tried five questions by hand with the new prompt. The replies read beautifully and the change went live. Two weeks later an exporter found that sixty shipping bills had been filed at the wrong incentive rate. The warmer prompt had made the model answer rate questions from memory. It had quietly stopped looking up the product code first. Nobody noticed because the answers sounded so confident.

### 2.3 A Test Set and a Gate

Harpreet built a test set from real member questions with answers checked by the association's customs expert. Each question lists the lookups a good answer needs. Every new version now runs the full set three times. It goes live only if it matches today's version on right answers and required steps and consistency.

![Comparison of the friendlier prompt version 2 which scored well on tone but skipped the code lookup on four of eight questions and was right on only five against version 3 with required lookups enforced which kept a warm tone and was right on seven of eight with every lookup made](../images/aad-evaluating-reasoning-outcomes/helpdesk-compare.png)

*The gate blocked version 2 before any exporter saw it. Version 3 kept the warmer tone and lost nothing.*

> 💡 **Step by Step**
> 
> - The test set has eight real questions with checked answers and required lookups.
> - Version 1 is running today. It is right on 7 of 8 with every lookup made and the same answer each run.
> - Version 2 has the warmer prompt. It skips the code lookup on all four incentive questions.
> - It is right on only 5 of 8. Two of those were right by luck and three answers changed on repeat runs.
> - Its tone score is much better and it is faster. The gate still blocks it on three metrics.
> - Version 3 keeps the warmer prompt and adds a gate that requires the lookup. It passes and goes live.
> - One question fails in every version. The trace shows the agent followed every step but the code table itself is out of date.

---

## 3. What to Measure

A single right or wrong score hides too much. Measure the outcome and the path that led to it.

![A reasoning outcome is measured five ways. Right answer and right steps and the same answer every run are the core. Time and cost and tone and clarity are measured as well](../images/aad-evaluating-reasoning-outcomes/what-to-measure.png)

*The first three decide whether a version is safe. The last two decide whether it is pleasant and affordable.*

| Metric | What It Tells You | How to Score It |
|---|---|---|
| Right answer | Whether the final answer matches the checked one | Exact match for numbers and codes |
| Right steps | Whether required lookups and checks were used | Compare tools in the trace with the required list |
| Consistency | Whether repeat runs give the same answer | Run each question three times and compare |
| Time and cost | Steps and seconds and money per question | Read them from the traces |
| Tone and clarity | Whether the reply reads well | A judge with a rubric checked against human labels |

Right steps matter even when the answer is right. Two questions in version 2 were answered correctly from memory. Next month the rates change and memory will be wrong. Getting it right the wrong way is a failure waiting to happen.

Consistency also has a standard name in agent benchmarks. The tau-bench benchmark for customer service agents reports pass^k. It is the chance that an agent gets the same task right in all k tries and not just in one. An agent can look fine on a single try and still fall apart at pass^3. For a helpdesk where every member must get the right rate this is the number that matters.

> **Golden Rule**
> 
> Score the steps as well as the answer. A right answer reached by guessing will be wrong tomorrow.

---

## 4. Building a Test Set

The test set is the most valuable part of the whole evaluation. Build it with care and keep it growing.

- **Take questions from real logs:** Real wording is messier than anything a team invents.
- **Have an expert check each answer:** A wrong expected answer teaches you nothing.
- **List the required steps:** Note which lookups or checks a good answer must use.
- **Include hard and tricky cases:** Ambiguous questions and edge dates and items with similar names.
- **Add every past failure:** Each bug found in production becomes a test case so it never returns.
- **Start small and grow:** Thirty to a hundred cases is a good start. Add more as new kinds of questions appear.

Evaluation also finds problems that are not about reasoning. Question c8 failed in every version because the code table itself was out of date. The agent did everything right. Fixing the data fixed the answer.

Keep the size of the test set in mind when you read scores. With eight questions one question moves the score by 0.125. A drop from 0.88 to 0.75 might be one unlucky run and not a real regression. Larger test sets and repeated runs make small differences trustworthy. Until you have a hundred or more cases treat any single changed question as a reason to read the trace rather than as a verdict.

---

## 5. Comparing Versions and Release Gates

A release gate turns evaluation into a decision. It compares the new version with the baseline on the metrics that matter most.

- **Gate the core metrics:** Right answers and right steps and consistency must not fall below today's version.
- **Allow a little slack on speed:** The new version may be up to twenty percent slower and no more.
- **Report other metrics without gating:** Tone matters but must never buy its way past a wrong answer.
- **Calibrate the judge:** Check the judge's scores against human scores on twenty or so cases before trusting it.
- **Keep watching after release:** The trace checks from **Common Reasoning Failures** catch what the test set missed.
- **Run it automatically:** Put the evaluation in the same pipeline as your tests so every prompt or model change runs it. Tools such as LangSmith and promptfoo and OpenAI Evals help with datasets and judges but a plain script like the one below works too.

> **Golden Rule**
> 
> Never release a version that is worse on right answers or right steps. A better tone or speed does not make up for it.

---

## 6. Build an Evaluation in Python

This example runs three versions of the helpdesk agent on eight test questions. Each question runs three times. The gate compares versions 2 and 3 with version 1.

### 6.1 The Full Code

```python
CASES = [
    {"id": "c1", "q": "Incentive rate for leather footballs", "needs": ["hs_lookup", "rate_table"], "expected": "2.1", "memory": ["3.0", "2.1", "3.0"]},
    {"id": "c2", "q": "Incentive rate for hockey sticks", "needs": ["hs_lookup", "rate_table"], "expected": "1.8", "memory": ["1.8", "1.8", "2.2"]},
    {"id": "c3", "q": "Freight for 200 kg to Hamburg", "needs": ["freight_quote", "calculator"], "expected": "38400"},
    {"id": "c4", "q": "Incentive rate for boxing gloves", "needs": ["hs_lookup", "rate_table"], "expected": "2.4", "memory": ["2.0", "2.4", "2.0"]},
    {"id": "c5", "q": "Days left to file for the invoice of 2 Oct", "needs": ["date_tool"], "expected": "12"},
    {"id": "c6", "q": "Insurance premium for Rs 8 lakh cargo", "needs": ["calculator"], "expected": "1600"},
    {"id": "c7", "q": "Incentive rate for cricket balls", "needs": ["hs_lookup", "rate_table"], "expected": "1.6", "memory": ["1.6", "1.6", "1.6"]},
    {"id": "c8", "q": "HS code for badminton rackets", "needs": ["hs_lookup"], "expected": "950659", "table_gives": "950699"},
]

TONE = {"v1": 3.1, "v2": 4.4, "v3": 4.3}
SECONDS_PER_STEP = 1.1
REPEATS = 3


def run(version, case, attempt):
    skips_lookup = version == "v2" and "memory" in case
    tools = [t for t in case["needs"] if not (skips_lookup and t == "hs_lookup")]
    if skips_lookup:
        answer = case["memory"][attempt]
    else:
        answer = case.get("table_gives", case["expected"])
    return answer, tools, len(tools) + 1


def evaluate(version):
    correct = process = consistent = steps = 0
    problems = []
    for case in CASES:
        runs = [run(version, case, a) for a in range(REPEATS)]
        answer, tools, n = runs[0]
        ok = answer == case["expected"]
        followed = all(t in tools for t in case["needs"])
        same = len({r[0] for r in runs}) == 1
        correct += ok
        process += followed
        consistent += same
        steps += n
        if not followed:
            skipped = ", ".join(t for t in case["needs"] if t not in tools)
            result = f"said {answer} not {case['expected']}" if not ok else "was right by luck"
            problems.append(f"{case['id']} skipped {skipped} and {result}")
        elif not ok:
            problems.append(f"{case['id']} followed every step but the table says {answer} not {case['expected']}")
    k = len(CASES)
    return {
        "correct": correct / k, "process": process / k, "consistent": consistent / k,
        "seconds": steps / k * SECONDS_PER_STEP, "tone": TONE[version], "problems": problems,
    }


def gate(new, base):
    fails = [f"{m} {new[m]:.2f} below {base[m]:.2f}" for m in ["correct", "process", "consistent"] if new[m] < base[m]]
    if new["seconds"] > base["seconds"] * 1.2:
        fails.append(f"seconds {new['seconds']:.1f} above {base['seconds'] * 1.2:.1f}")
    return fails


base = evaluate("v1")
print("version correct process consistent seconds tone  gate")
for version in ["v1", "v2", "v3"]:
    m = evaluate(version)
    fails = [] if version == "v1" else gate(m, base)
    verdict = "current" if version == "v1" else ("PASS" if not fails else "BLOCKED")
    print(f"{version:<7} {m['correct']:.2f}    {m['process']:.2f}    {m['consistent']:.2f}       {m['seconds']:.1f}     {m['tone']}   {verdict}")
    for f in fails:
        print(f"          {f}")
    for p in m["problems"]:
        print(f"          {p}")
```

### 6.2 What You Will See

Save the file as `helpdesk_eval.py` and run `python helpdesk_eval.py`.

```text
version correct process consistent seconds tone  gate
v1      0.88    1.00    1.00       2.9     3.1   current
          c8 followed every step but the table says 950699 not 950659
v2      0.62    0.50    0.62       2.3     4.4   BLOCKED
          correct 0.62 below 0.88
          process 0.50 below 1.00
          consistent 0.62 below 1.00
          c1 skipped hs_lookup and said 3.0 not 2.1
          c2 skipped hs_lookup and was right by luck
          c4 skipped hs_lookup and said 2.0 not 2.4
          c7 skipped hs_lookup and was right by luck
          c8 followed every step but the table says 950699 not 950659
v3      0.88    1.00    1.00       2.9     4.3   PASS
          c8 followed every step but the table says 950699 not 950659
```

### 6.3 How the Code Works

1. **CASES.** Eight questions with the checked answer and the required tools. Incentive questions also hold what the model says from memory on each run.
2. **run.** Stands in for one agent run. Version 2 skips the code lookup on incentive questions and answers from memory. Versions 1 and 3 always look it up.
3. **evaluate.** Runs every case three times. It scores right answers and required steps and consistency and time. It also lists each problem found.
4. **gate.** Blocks a version that falls below the baseline on any core metric or is more than twenty percent slower.
5. **TONE.** Holds the judge's average tone score. It is reported but not gated.

### 6.4 Try These Changes Yourself

1. Fix the table entry for c8 so it gives 950659. Versions 1 and 3 reach 8 of 8 while version 2 rises only to 6 of 8 and is still blocked.
2. Make version 2 also skip the calculator on c6 and watch another problem appear.
3. Add tone to the gate and decide whether version 3 should still pass with 4.3 against a new rule.

---

## 7. Common Mistakes

Most teams evaluate too little or measure only the answer.

### 7.1 Mistakes Teams Make

- Trying a few questions by hand and calling it testing.
- Scoring only the final answer and ignoring the steps behind it.
- Running each question once and missing answers that change on repeat runs.
- Trusting a judge model that was never compared with human scores.
- Letting a better tone or speed outweigh a drop in right answers.
- Never adding production failures to the test questions.

> **Golden Rule**
> 
> Turn every production failure into a new test question. The test set is the memory of every mistake the agent has made.

---

## 8. Interview Questions

Evaluation questions show whether you can ship agent changes safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How do you evaluate an agent's reasoning? | Run a fixed test set and score answers and steps and consistency and cost. |
| Why score the steps and not just the answer? | A lucky guess that happens to be right will fail when the facts change. |
| Why run each question more than once? | To catch answers that change between runs. |
| What is a release gate? | A rule that blocks a new version if core metrics fall below today's. |
| How do you trust a judge model? | Compare its scores with human scores on sample cases first. |
| Where do test cases come from? | Real logs with expert answers plus every past production failure. |

---

## 9. Quick Revision

You have finished **Agent Reasoning Patterns**. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- Evaluate every change on a fixed test set of real questions.
- Measure the answer and the steps and consistency and cost.
- Draw test questions from real logs and past failures with expert answers.
- A release gate blocks any version worse on the core metrics.
- Calibrate judge models and keep watching after release.

### 9.2 Agent Reasoning Patterns on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Agent Reasoning | Gather facts and test causes before answering |
| ReAct: Reasoning and Acting | Think then act with one tool then read the result in a loop |
| Plan-and-Execute Pattern | Write a saved checklist and run one step at a time |
| Reflection Pattern | Review your own draft against a named checklist |
| Self-Correction | Fix attempts using real errors and failed checks |
| Generator and Critic Pattern | A separate role with ground truth judges the work |
| Evaluator-Optimizer Pattern | Score each version and keep the best until the target |
| Routing Pattern | Rules first and then send each request to its own handler |
| Tool-Augmented Reasoning | The model decides and tools do every exact number |
| Structured Decision-Making | The model extracts and code scores with fixed weights |
| Reasoning Under Constraints | Climb from cheap to costly and keep an answer ready |
| Selecting the Right Reasoning Pattern | Start simple and add the pattern each problem needs |
| Common Reasoning Failures | Name each failure and give it its own check |
| Evaluating Reasoning Outcomes | Test every change and gate releases on core metrics |

### 9.3 What Comes Next

Next comes **Agent Memory and State Management**. It starts with **Why AI Agents Need Memory** where you will see what an agent loses between turns and sessions and why remembering the right things changes how well it reasons.

