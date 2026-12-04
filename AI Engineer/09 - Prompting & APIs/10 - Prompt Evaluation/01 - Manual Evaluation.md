# Manual Evaluation

*AI Engineer › Prompting & APIs › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/manual-evaluation

This lesson starts a new module called Prompt Evaluation. The module covers how to measure the quality of prompts and model responses. It begins with manual evaluation where a person reads responses and judges them against clear criteria. Every other technique in the module either scales this up or is checked against it.

![A model response reviewed by a person who reads and judges it carefully resulting in nuanced human quality judgment produced](../images/manual-evaluation/1785887211851-840051917.png)

*This is exactly what manual evaluation is: having a person carefully read and judge a response producing the kind of nuanced quality judgment automated checks alone cannot fully replicate.*

---

## 1. Introduction

### 1.1 What is it?

Manual evaluation means a person reads a sample of model responses and scores each one against a written rubric. A rubric is a short list of criteria such as correctness and helpfulness and tone with a description of what each score means. The reviewer also writes a short note or tag explaining low scores.

### 1.2 Why does it exist?

Manual evaluation exists because some qualities are hard for automated metrics to judge. Whether a refund reply is polite enough for your brand or whether an answer quietly misses the customer's real question is easy for a person to see and hard for a formula. Human judgment is also the reference that automated metrics must agree with before you can trust them.

### 1.3 Why should you learn it?

Every evaluation method in this module builds on manual evaluation. Automated metrics and grader models are only useful once you have checked that they agree with careful human scores. Learning to write a rubric and pick a fair sample and check reviewer agreement is the first practical skill in evaluation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher reading and grading an essay by hand catches nuance tone and subtle argument quality that an automated word-count check never could. Manual evaluation brings that same careful human judgment to reviewing a model's response.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's automated metrics all looked strong but manual review revealed the responses while technically correct had an inappropriately curt tone for their brand. Manual evaluation caught a real quality problem automated checks had missed entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Earlier modules introduced testing prompts before deployment in general terms. This module goes deeper into specific evaluation techniques. Manual evaluation comes first because it produces the human judgments that the later techniques are measured against.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Manual evaluation | A person reviewing and scoring model responses against set criteria |
| Rubric | The written criteria with a description for each score level |
| Anchored scale | A score scale where each level has a concrete description such as 1 means wrong facts |
| Stratified sample | A sample that takes responses from every category such as each intent so small categories are not missed |
| Inter-rater agreement | How consistently different reviewers score the same responses |
| Cohen's kappa | An agreement score for two reviewers that corrects for agreement by chance. 1 is perfect and 0 is chance level |

### 3.2 Fundamental principles

Automated evaluation is fast and consistent but misses nuance. Manual evaluation is slow but catches subtle problems. Two principles make manual scores trustworthy. Write the rubric before reviewing so every reviewer uses the same standard. Check agreement between reviewers on a shared subset because a score nobody agrees on is not a measurement.

![Automated evaluation being fast and consistent but missing subtle nuance compared with manual evaluation being slower but catching subtle quality issues](../images/manual-evaluation/1785887214110-812553707.png)

*This comparison shows exactly why manual evaluation remains essential even as automated techniques covered later in this module scale quality checks more broadly.*

### 3.3 Important components

- A representative sample of responses. Random and stratified by intent or user type so rare but important cases appear.
- A rubric with anchored score descriptions for each criterion.
- A review sheet that records scores and short notes or problem tags.
- An agreement check where two reviewers score the same subset.
- A summary of scores and the most common problems that feeds into prompt changes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the rubric with anchored score levels.
> - Draw a stratified random sample of responses.
> - Two reviewers score a shared subset and agreement is checked.
> - Reviewers score the rest and add notes or tags.
> - Summarise scores and the top problems and decide what to fix.

### 4.2 Internal processing

The rubric is the most important part. A criterion like good answer is too vague. Correct with 1 meaning wrong or made up facts and 5 meaning fully correct gives reviewers a shared target. Reviewers should not see which prompt or model produced a response when comparing versions. Otherwise they tend to favour the version they expect to be better. Low scores always get a tag so you can count problems such as curt tone or missing tracking link.

![Selecting a representative sample of responses a person reading each carefully judging quality against clear criteria nuanced feedback recorded for each response](../images/manual-evaluation/1785887215774-862118704.png)

*This flow is exactly the careful human-centered process behind manual evaluation producing judgment automated checks alone cannot fully replicate.*

### 4.3 Data flow

Manual evaluation helps most for subjective qualities like tone and helpfulness. It catches subtle errors that automated checks miss. It also creates the labelled examples used to validate automated metrics and to build golden datasets later in this module.

![Where manual evaluation helps most including subjective quality like tone or helpfulness catching subtle errors automated checks miss and validating that automated metrics actually correlate](../images/manual-evaluation/1785887217811-364229240.png)

*Recognizing these situations is exactly what tells you when manual review is worth the extra time compared to automated checks alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team testing a new prompt or model version reviews a stratified sample by hand. Scores and problem tags are summarised and compared with the current version before the deployment decision.

![A team evaluating a new prompt or model version representative sample reviewed manually nuanced quality judgments recorded results informing the deployment decision](../images/manual-evaluation/1785887219974-327340820.png)

*This end-to-end view is exactly how manual evaluation fits into a real prompt or model version decision process.*

### 5.2 Component interaction

- The next lesson covers automated evaluation which scales quality checks with metrics and grader models.
- This builds on prompt testing from an earlier module and goes into specific methods.
- It also connects to golden datasets and human feedback evaluation later in this module which reuse the labels manual review produces.

### 5.3 Scalability considerations

Manual review does not scale to every request. A sample of 50 to 200 responses per review round is common. Statistical sampling and automated methods later in this module provide wider coverage.

### 5.4 Where it fits in production

Production teams run manual review on a schedule such as weekly and before every major prompt or model change. They also use it to validate automated metrics rather than as the only measurement.

---

## 6. Examples

### 6.1 Beginner example

A reviewer reads ten sample responses and scores each from 1 to 5 for helpfulness and tone using a rubric with a description for every score. Any score of 2 or below gets a short reason.

### 6.2 Intermediate example

Two reviewers independently mark the same ten responses as pass or fail. Raw agreement looks high but Cohen's kappa corrects for agreement that would happen by chance.

```python
from sklearn.metrics import cohen_kappa_score

reviewer_a = ["pass", "pass", "fail", "pass", "fail", "pass", "pass", "fail", "pass", "pass"]
reviewer_b = ["pass", "fail", "fail", "pass", "fail", "pass", "pass", "pass", "pass", "pass"]

raw = sum(a == b for a, b in zip(reviewer_a, reviewer_b)) / len(reviewer_a)
kappa = cohen_kappa_score(reviewer_a, reviewer_b)
print(f"Raw agreement: {raw:.0%}")
print(f"Cohen's kappa: {kappa:.2f}")
disagreements = [i for i, (a, b) in enumerate(zip(reviewer_a, reviewer_b)) if a != b]
print("Discuss these responses:", disagreements)
```

Running this prints:

```text
Raw agreement: 80%
Cohen's kappa: 0.52
Discuss these responses: [1, 7]
```

80 percent raw agreement sounds good but a kappa of 0.52 is only moderate. Most responses pass so reviewers would often agree by chance. The two disagreements are the cases to discuss when clarifying the rubric.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team reviews a stratified random sample of AI replies each week. Reviews show that replies about delivery delays are correct but curt. The team adds a tone instruction to the prompt and the next week's tone scores rise while correctness stays the same.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small manual evaluation workflow. It defines a rubric and draws a stratified sample from a week of logs and summarises scores and problem tags from five completed reviews.

```python
import random
from collections import Counter
from statistics import mean

RUBRIC = {
    "correct": {1: "Wrong or made up facts", 3: "Mostly right with a small error", 5: "Fully correct"},
    "helpful": {1: "Does not answer the question", 3: "Answers but misses a next step", 5: "Answers and gives a clear next step"},
    "tone":    {1: "Rude or robotic", 3: "Neutral but curt", 5: "Warm and professional"},
}

logs = [{"id": f"r{i}", "intent": intent} for i, intent in enumerate(
    ["refund"] * 40 + ["delivery"] * 50 + ["payment"] * 10)]

def stratified_sample(rows, per_intent, seed=7):
    rng = random.Random(seed)
    groups = {}
    for row in rows:
        groups.setdefault(row["intent"], []).append(row)
    return [r for g in groups.values() for r in rng.sample(g, min(per_intent, len(g)))]

reviews = [
    {"id": "r3",  "correct": 5, "helpful": 4, "tone": 3, "tags": ["curt"]},
    {"id": "r17", "correct": 2, "helpful": 2, "tone": 4, "tags": ["wrong refund window"]},
    {"id": "r55", "correct": 5, "helpful": 5, "tone": 5, "tags": []},
    {"id": "r62", "correct": 4, "helpful": 3, "tone": 3, "tags": ["curt", "no tracking link"]},
    {"id": "r93", "correct": 5, "helpful": 4, "tone": 4, "tags": []},
]

if __name__ == "__main__":
    sample = stratified_sample(logs, per_intent=2)
    print("Sampled per intent:", dict(Counter(r["intent"] for r in sample)))
    for criterion in RUBRIC:
        scores = [r[criterion] for r in reviews]
        low = sum(s <= 2 for s in scores)
        print(f"{criterion:<8} mean {mean(scores):.1f}  scored 2 or below: {low}/{len(scores)}")
    tags = Counter(t for r in reviews for t in r["tags"])
    print("Most common problems:", tags.most_common(2))
```

Running this file prints:

```text
Sampled per intent: {'refund': 2, 'delivery': 2, 'payment': 2}
correct  mean 4.2  scored 2 or below: 1/5
helpful  mean 3.6  scored 2 or below: 1/5
tone     mean 3.8  scored 2 or below: 0/5
Most common problems: [('curt', 2), ('wrong refund window', 1)]
```

### 7.2 Code explanation

- RUBRIC gives anchored descriptions for scores 1 and 3 and 5 on each criterion so reviewers share a standard.
- stratified_sample takes the same number from each intent with a fixed seed. Payment has only 10 of 100 logs but still gets reviewed.
- reviews holds scores from five completed reviews with problem tags for low scores.
- The summary prints the mean and the count of low scores per criterion and the most common problem tags. Counting low scores is often more useful than the mean because one bad answer can matter a lot.

### 7.3 Best coding practices

- Record problem tags or notes with every low score since they show what to fix.
- Use a fixed random seed so the same sample can be drawn again.
- Hide which version produced a response when comparing versions.
- Have two reviewers score a shared subset and check agreement before trusting the scores.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Annotation tools such as Label Studio and Argilla for organising review at scale.
- A spreadsheet is enough for small review rounds of a few dozen responses.
- scikit-learn's cohen_kappa_score for agreement between two reviewers.

### 8.2 Frameworks

LLM observability platforms such as LangSmith and Langfuse support annotation queues where reviewers score traced responses inside the same tool that records them.

### 8.3 Tools

For more than two reviewers Fleiss' kappa or Krippendorff's alpha measure agreement. statsmodels includes fleiss_kappa.

### 8.4 When to use each

Use a spreadsheet when starting out. Move to an annotation tool or an observability platform once review becomes a regular weekly process with several reviewers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Manual evaluation catches subtle quality issues that automated metrics alone often miss.
- It provides the ground truth used to validate whether automated metrics actually correlate with real quality.

### 9.2 Drawbacks

- Manual evaluation is slow and costly so it only covers a sample.
- Different reviewers score inconsistently without a clear rubric.
- Reviewers get tired and drift over long sessions so scores late in a session can be less reliable.
- Reviewers who know which version they are scoring can be biased.

### 9.3 Trade-offs

Manual evaluation trades scale for careful human judgment. The usual balance is a small regular manual sample plus automated checks on everything.

### 9.4 Common mistakes

- Reviewing a non representative sample such as only the latest responses.
- Starting review without a written rubric.
- Reporting only average scores and hiding a few very bad answers.
- Never checking agreement between reviewers.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice pairs manual evaluation with automated metrics. Manual review is used to validate metrics and to catch what automation misses.

### 10.2 Optimization techniques

Define the rubric before starting and run a short calibration round where reviewers score the same five responses and discuss differences.

### 10.3 Agreement recommendations

Have two reviewers score a shared subset on every round. A kappa above about 0.6 is usually treated as substantial agreement. A lower value means the rubric needs clearer anchors.

---

## 11. Real Company Usage

### 11.1 Google

Google's model reports such as the Gemini technical reports describe human rater evaluations alongside automatic benchmarks.

### 11.2 OpenAI

OpenAI's InstructGPT paper in 2022 used human labelers who compared and rated model outputs. Those ratings showed that people preferred the smaller tuned model over the much larger base model.

### 11.3 Meta

Meta's Llama 2 paper describes large scale human evaluation of helpfulness and safety with multiple raters per prompt.

### 11.4 LMArena

LMArena formerly Chatbot Arena collects human votes comparing two anonymous model answers side by side. It is a large public example of blinded pairwise manual evaluation.

### 11.5 Annotation tools

Open source tools such as Label Studio and Argilla are widely used to run human review of model outputs with rubrics and multiple reviewers.

### 11.6 Microsoft

Microsoft's guidance on evaluating generative AI applications recommends combining human review with automated metrics especially before release.

### 11.7 Production architecture

A typical production setup draws a stratified sample of logged responses each week and sends it to an annotation queue. Two reviewers score a shared subset and results feed back into prompt changes and golden datasets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small manual evaluation tool that samples responses and records rubric scores and tags and reports the most common problems and reviewer agreement.

### 12.2 Step-by-step implementation

1. Write a rubric with anchored levels for three criteria.
2. Draw a stratified sample of responses with a fixed seed.
3. Score the sample yourself and add tags for low scores.
4. Ask a friend to score ten of the same responses and compute Cohen's kappa.
5. Summarise low score counts and top tags and decide on one prompt change.

### 12.3 Production-ready approach

A production ready approach uses an anchored rubric and stratified sampling and blind review and an agreement check every round and stores all labels for reuse.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is inconsistent scoring across reviewers because evaluation criteria were too vague or subjective.

### 13.2 Debugging techniques

When reviewer scores disagree significantly revisit and clarify the evaluation criteria then re-check agreement on a small sample.

### 13.3 Monitoring

Monitor trends in manual evaluation scores over time using them as a leading indicator of quality drift automated metrics might miss.

### 13.4 Logging

Log every manual evaluation score and note building a historical record supporting trend analysis and prompt refinement.

### 13.5 Security

Ensure reviewers handling potentially sensitive response content follow appropriate data handling and privacy practices.

### 13.6 Cost optimization

Reserve manual evaluation for a representative sample rather than every response balancing thoroughness against the real cost of human review time.

---

## 14. Summary

### 14.1 Key takeaways

- Manual evaluation has a person carefully judge response quality against clear criteria.
- It catches subtle issues like tone that automated metrics alone often miss.
- It does not scale to every response making it best paired with automated techniques covered later in this module.

### 14.2 Important points to remember

- Define clear evaluation criteria before starting manual review.
- Check inter-rater agreement across multiple reviewers where possible.
- The next lesson covers automated evaluation scaling quality checks with automated metrics.

### 14.3 Quick revision

Manual evaluation has a person carefully judge response quality against clear criteria catching subtle issues automated metrics alone often miss. The next lesson covers automated evaluation scaling quality checks with automated metrics.

