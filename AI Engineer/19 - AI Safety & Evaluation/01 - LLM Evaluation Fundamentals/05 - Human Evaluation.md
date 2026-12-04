# Human Evaluation

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/human-evaluation

The previous lesson covered hallucination detection which catches fabricated information in answers. This lesson covers human evaluation: using trained people to judge answer quality in ways automated metrics cannot fully capture. The next and last lesson of this module covers A/B testing with real users.

![A RAG system's output reviewed and rated by a human giving a ground truth judgment of quality](../images/human-evaluation/1785845409666-139500977.png)

*This is exactly what human evaluation provides: a real ground truth judgment that automated metrics alone cannot fully replace.*

---

## 1. Introduction

### 1.1 What is it?

Human evaluation means people review a sample of a RAG system's answers and rate them against a written guideline. Typical questions are: is the answer correct, is it complete, is every claim supported by the cited sources, and is it clear for the user? The ratings are collected in a fixed format so they can be averaged, compared across versions and used to check automated metrics.

There are two common formats. In pointwise rating a reviewer gives one answer a score such as 1 to 5 on each dimension. In pairwise comparison a reviewer sees two answers to the same question (for example from the old and new system) and picks the better one. Pairwise judgments are usually more consistent because comparing is easier than scoring on an absolute scale.

### 1.2 Why does it exist?

Every automated metric in this module is a proxy. Faithfulness checks support from context, answer relevancy checks topic match and context recall checks coverage. None of them knows whether a tax answer is legally correct, whether the tone suits an angry customer or whether a missing caveat matters. People who understand the domain still decide whether the system actually serves users well.

### 1.3 Why should you learn it?

Human ratings are also how you know whether your automated metrics can be trusted. If faithfulness scores and human correctness ratings move together you can rely on the metric for daily checks. If they disagree you know the metric needs fixing before it guides decisions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant passes its food safety checklist every day, but the owner still tastes the dal before service because a dish can pass every rule and still taste wrong. Automated metrics are the checklist. Human evaluation is the tasting.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank's internal policy assistant scores 0.9 on faithfulness and answer relevancy. Yet branch staff complain that answers quote an old circular and skip exceptions they need. The metrics cannot see this because the old circular is still in the index and the answer is faithful to it. A week of structured review by two compliance officers finds the pattern and the team removes outdated documents.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without human evaluation a team has no direct check that its automated metrics match real quality. It can optimise a number for months while users stay unhappy.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Human evaluation | Trained people rating a system's answers against a written guideline |
| Rating dimension | One quality aspect such as correctness, completeness, groundedness or clarity |
| Rubric | Written description of what each score means with examples |
| Pointwise rating | Scoring one answer on a fixed scale such as 1 to 5 |
| Pairwise comparison | Choosing the better of two answers to the same question |
| Inter-rater agreement | How consistently different reviewers rate the same answers, often measured with Cohen's kappa |
| Calibration | Checking that an automated metric moves in step with human ratings |

### 3.2 Fundamental principles

A representative sample of answers is rated by at least two reviewers using the same rubric. Their ratings are checked for agreement and then aggregated into scores per dimension and per question type.

![A sample of answers being rated by human reviewers producing structured ratings and feedback aggregated into quality insights](../images/human-evaluation/1785797036140-207104578.png)

*This structured review process is exactly what turns individual human judgments into actionable aggregated quality insights for the whole system.*

### 3.3 Important components

- A representative sample of real questions and answers, including hard and rare cases.
- A rubric that defines each dimension and each score level with examples.
- Reviewers who know the domain, briefed on the rubric with a short practice round.
- A tool that shows the question, retrieved sources and answer side by side and records ratings.
- An analysis step that measures agreement, averages scores and compares them with automated metrics.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sample 100 to 300 real questions stratified by topic and difficulty.
> - Write a rubric for each dimension, for example correctness 5 means fully correct and 1 means wrong or harmful.
> - Run a practice round on 10 answers and discuss disagreements until reviewers read the rubric the same way.
> - Have at least two reviewers rate every answer independently without seeing each other's scores.
> - Measure inter-rater agreement and resolve large disagreements with a third reviewer.
> - Aggregate scores and compare them with automated metrics on the same answers.

### 4.2 Internal processing

Common dimensions for RAG are correctness, completeness, groundedness in the cited sources, clarity and tone. Keep the list short. Three or four well defined dimensions give more reliable ratings than ten vague ones because reviewers tire and start guessing.

![Human rating dimensions including helpfulness tone and clarity and overall satisfaction](../images/human-evaluation/1785797037697-382960747.png)

*These varied dimensions are exactly what let human evaluation capture nuanced quality aspects that a single automated score cannot fully represent.*

### 4.3 Data flow

Automated metrics from earlier in this module are fast, cheap and run on every change. Human evaluation is slow and costly but catches what metrics miss. The usual design is to run metrics continuously and run human review on a sample at fixed intervals or before big releases.

![Automated metrics covered in earlier lessons being fast cheap and scalable and human evaluation being nuanced catching what metrics miss](../images/human-evaluation/1785797039155-97560324.png)

*This complementary relationship is exactly why human evaluation remains essential even with a full suite of automated metrics available.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Human ratings are used to validate and calibrate automated metrics. If an LLM judge agrees with humans on most answers, you can trust it for daily runs. If not, you change its prompt, rubric or model.

![Human ratings being used to validate and calibrate automated metrics](../images/human-evaluation/1785797040790-778502195.png)

*This calibration role is exactly why human evaluation serves as such a fitting way to close out this evaluation module checking the reliability of everything covered before it.*

### 5.2 Component interaction

- Human ratings check whether faithfulness, answer relevancy and context metrics from earlier in this module track real quality.
- They confirm whether cases flagged by hallucination detection from the previous lesson are real problems or false alarms.
- Human labels can train or tune an LLM as a judge so later evaluation needs fewer people.
- The next lesson covers A/B testing which measures quality through real user behaviour instead of expert reviewers.

### 5.3 Scalability considerations

Human review does not scale like automated metrics. A reviewer may rate 40 to 80 RAG answers an hour when sources must be checked. That is why teams review a stratified sample, use pairwise comparisons for release decisions and use human labels to calibrate an LLM judge that then runs on everything.

### 5.4 Where it fits in production

Human evaluation sits beside the automated pipeline. It runs before major releases (new model, new retriever), on a schedule such as monthly, and on a sample of answers that users flagged with a thumbs down.

---

## 6. Examples

### 6.1 Beginner example

Ask two colleagues to rate the same 20 answers on correctness from 1 to 5 using a one page rubric. Compare their scores. Where they differ by two or more points discuss why. You will usually find a vague rubric line which you then rewrite. This small exercise teaches more about your system than any dashboard.

### 6.2 Intermediate example

Run a pairwise comparison between your current system and a new retriever. For 100 questions show reviewers both answers in random order without labels. If the new system wins 58 times, loses 30 times and ties 12 times, the win rate excluding ties is 58 out of 88 which is about 66 percent. That is a clear signal to ship, provided reviewers agreed with each other.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a legal research assistant samples 200 answers every month. Two lawyers rate correctness and completeness and a third settles big disagreements. The team then checks how well its LLM judge agrees with the lawyers. When agreement fell after a model upgrade they rewrote the judge prompt before trusting it again. The setup is illustrative but this loop of human labels calibrating automated judges is standard practice.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It stores ratings from two reviewers, averages each dimension, measures inter-rater agreement with weighted Cohen's kappa and checks whether human correctness ratings rank answers the same way as an automated faithfulness score.

```python
from dataclasses import dataclass
from statistics import mean

from scipy.stats import spearmanr
from sklearn.metrics import cohen_kappa_score

DIMENSIONS = ["correctness", "completeness", "clarity"]


@dataclass
class Rating:
    answer_id: str
    reviewer_id: str
    correctness: int
    completeness: int
    clarity: int


ratings = [
    Rating("a1", "priya", 5, 4, 5), Rating("a1", "rahul", 5, 4, 4),
    Rating("a2", "priya", 2, 2, 4), Rating("a2", "rahul", 2, 3, 4),
    Rating("a3", "priya", 4, 3, 3), Rating("a3", "rahul", 3, 3, 3),
    Rating("a4", "priya", 1, 1, 2), Rating("a4", "rahul", 1, 2, 2),
    Rating("a5", "priya", 5, 5, 4), Rating("a5", "rahul", 4, 5, 5),
]

faithfulness = {"a1": 0.95, "a2": 0.40, "a3": 0.70, "a4": 0.20, "a5": 0.90}


def dimension_averages(ratings):
    return {dim: round(mean(getattr(r, dim) for r in ratings), 2) for dim in DIMENSIONS}


def agreement(ratings, dim, reviewer_a, reviewer_b):
    a = {r.answer_id: getattr(r, dim) for r in ratings if r.reviewer_id == reviewer_a}
    b = {r.answer_id: getattr(r, dim) for r in ratings if r.reviewer_id == reviewer_b}
    shared = sorted(a.keys() & b.keys())
    return cohen_kappa_score([a[i] for i in shared], [b[i] for i in shared], weights="quadratic")


def human_vs_metric(ratings, metric, dim="correctness"):
    ids = sorted(metric)
    human = [mean(getattr(r, dim) for r in ratings if r.answer_id == i) for i in ids]
    return spearmanr(human, [metric[i] for i in ids]).statistic


print("Averages:", dimension_averages(ratings))
print(f"Correctness agreement (weighted kappa): {agreement(ratings, 'correctness', 'priya', 'rahul'):.2f}")
print(f"Human correctness vs faithfulness (Spearman): {human_vs_metric(ratings, faithfulness):.2f}")
```

Output:

```text
Averages: {'correctness': 3.2, 'completeness': 3.2, 'clarity': 3.6}
Correctness agreement (weighted kappa): 0.92
Human correctness vs faithfulness (Spearman): 1.00
```

### 7.2 Code explanation

- Rating is a dataclass so every rating has the same fields and a missing score fails loudly instead of silently being None.
- dimension_averages gives the average score for each dimension across all ratings.
- agreement pairs the two reviewers' scores for the same answers and computes quadratic weighted Cohen's kappa. Weighting treats a 4 versus 5 disagreement as smaller than 1 versus 5.
- human_vs_metric averages reviewers per answer and computes Spearman rank correlation with the faithfulness score. 1.00 here means both rank the five answers in the same order. On real data expect lower values and look at the answers where they disagree.

### 7.3 Best coding practices

- Use at least two independent reviewers per answer and measure agreement before trusting averages.
- Shuffle answers and hide which system produced them to avoid bias.
- Store reviewer ID, rubric version and timestamp with every rating.
- Validate ratings at input time so a missing or out of range score is rejected.
- Keep free text comments; they often explain a low score better than the number.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Label Studio is an open source labelling tool where you can build a rating form showing the question, sources and answer.
- Argilla is an open source tool for collecting human feedback on LLM outputs, with Python SDK support for loading records and reading back ratings.
- LangSmith and Langfuse support annotation queues where reviewers score traced runs of an LLM application.

### 8.2 Frameworks

Mature evaluation pipelines combine automated metrics with periodic human review. Frameworks like Ragas compute metrics while annotation tools collect ratings. The two are joined on answer ID for calibration.

### 8.3 Tools

For small teams a spreadsheet with locked columns and a dropdown for scores works well. Move to a dedicated annotation tool when you have several reviewers, need blind pairwise comparisons or want to track agreement automatically.

### 8.4 When to use each

Use pointwise ratings to track absolute quality over time. Use pairwise comparison to decide between two versions. Use an LLM judge calibrated on human labels for daily checks between human review rounds.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures quality aspects like correctness in a specialised domain, tone and usefulness that metrics cannot measure.
- Validates and calibrates the automated metrics from this module.
- Produces labelled data that can tune an LLM as a judge.

### 9.2 Drawbacks

- Slow and expensive compared with automated evaluation.
- Reviewers disagree, get tired and drift over time, so agreement must be measured.
- Reviewers may prefer longer or more confident answers even when they are less correct.

### 9.3 Trade-offs

Human evaluation trades speed and cost for trustworthy judgments. The practical balance is a small, well designed human review used to keep a large automated pipeline honest.

### 9.4 Common mistakes

- Relying only on automated metrics without ever checking them against people.
- Not measuring inter-rater agreement, so noise is mistaken for signal.
- Letting reviewers see which system produced an answer.
- Reviewing only easy or convenient questions instead of a representative sample.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a written rubric, two or more blind reviewers per answer, an agreement check, and a fixed schedule of human review alongside continuous automated evaluation.

### 10.2 Optimization techniques

Use human ratings to set thresholds for automated metrics. For example if humans rate almost every answer with faithfulness above 0.8 as correct, use 0.8 as the alert threshold.

### 10.3 Performance recommendations

Stratify the sample by topic, difficulty and user segment and oversample failures and thumbs down answers. A random sample of easy questions makes every system look good.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's InstructGPT work (2022) used human labellers to rank model outputs and trained a reward model on those rankings. This reinforcement learning from human feedback shows how pairwise human judgments can drive model quality.

### 11.2 LMSYS Chatbot Arena

Chatbot Arena, now LMArena, collects large numbers of pairwise human votes between anonymous models and turns them into a public leaderboard. It is a public example of blind pairwise human evaluation at scale.

### 11.3 Anthropic

Anthropic has published research that uses human preference comparisons to measure helpfulness and harmlessness, and to compare model behaviour across versions.

### 11.4 Search quality raters

Google publishes Search Quality Rater Guidelines used by human raters to evaluate search results. It is a well known example of a long written rubric used to keep human ratings consistent.

### 11.5 Annotation platforms

Companies such as Scale AI and open source tools like Label Studio and Argilla exist largely to organise human rating work for AI systems.

### 11.6 In house expert review

Teams building RAG for law, medicine or finance usually rely on their own domain experts because general crowd workers cannot judge correctness in those fields.

### 11.7 Production architecture

A typical production setup runs automated metrics on every change, sends a weekly stratified sample to an annotation queue, measures agreement and uses the results to recalibrate the LLM judge and metric thresholds.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and run a small human evaluation for a RAG system you built earlier, then compare the human ratings with automated metric scores for the same answers.

### 12.2 Step-by-step implementation

1. Sample 30 real answers across different question types.
2. Write a rubric for correctness, completeness and clarity with an example for each score level.
3. Have two reviewers rate each answer independently.
4. Compute weighted kappa per dimension and discuss answers with large disagreement.
5. Compute Spearman correlation between human correctness and your faithfulness metric and inspect the biggest mismatches.

### 12.3 Production-ready approach

A production ready approach keeps a versioned rubric, a scheduled review queue, agreement checks on every round and a dashboard that shows human scores next to automated metrics over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is averaging ratings before checking agreement. If one reviewer scores everything 4 and another scores the same answers 1 to 5, the average hides that the rubric is unclear.

### 13.2 Debugging techniques

If human ratings and automated metrics diverge, read the answers where they disagree most. Decide whether the metric is wrong (recalibrate it) or the rubric is unclear (rewrite it).

### 13.3 Monitoring

Track agreement scores and the correlation between human ratings and automated metrics across review rounds. A falling correlation means your metric no longer reflects quality, often after a model or prompt change.

### 13.4 Logging

Log each rating with reviewer ID, rubric version, system version and the automated metric scores for the same answer. This makes calibration analysis a simple join.

### 13.5 Security

Reviewers should see only data they are allowed to see. Mask personal details in user questions before sending them for review, and apply the same access rules as the underlying system.

### 13.6 Cost optimization

Spend reviewer time where it matters: stratified samples, flagged answers and release decisions. Once an LLM judge agrees well with humans, use it for routine checks and keep humans for audits.

---

## 14. Summary

### 14.1 Key takeaways

- Human evaluation uses trained reviewers and a written rubric to judge answer quality.
- Pointwise ratings track absolute quality; pairwise comparisons decide between versions.
- Inter-rater agreement must be measured before ratings are trusted.
- Human ratings validate and calibrate the automated metrics from this module.

### 14.2 Important points to remember

- Keep dimensions few and well defined with examples.
- Blind reviewers to the system version and shuffle answers.
- Review a stratified sample including failures, not only easy cases.
- The next lesson covers A/B testing which compares versions using real user behaviour.

### 14.3 Quick revision

Human evaluation uses people with a clear rubric to judge correctness, completeness and clarity. It needs agreement checks and representative samples, and its main job in production is to keep automated metrics honest. The next lesson covers A/B testing, the final lesson of the evaluation module, which compares system versions using real user behaviour.

