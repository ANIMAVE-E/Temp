# Automated Evaluation

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/automated-evaluation

The previous lesson covered manual evaluation which gives careful judgments on a small sample. This lesson covers automated evaluation which scores far more responses with checks that run the same way every time.

![Thousands of responses to evaluate scored consistently by automated metrics resulting in comprehensive coverage at a fraction of the cost](../images/automated-evaluation/1785887361456-124691548.png)

*This is exactly what automated evaluation provides: comprehensive coverage across thousands of responses something manual review alone could never achieve at the same cost.*

---

## 1. Introduction

### 1.1 What is it?

Automated evaluation means scoring model responses with code instead of a person. The code can be a simple rule such as valid JSON or a length limit. It can compare the response with a reference answer. It can also be another model acting as a judge with a rubric. Scores are aggregated over a test set or over live traffic.

### 1.2 Why does it exist?

Automated evaluation exists because manual review cannot cover every response or every prompt change. When you change one line of a prompt you want to know within minutes whether it broke anything across hundreds of test cases. Only automated checks can do that.

### 1.3 Why should you learn it?

Automated evaluation is what lets a team change prompts and models with confidence. It runs on every change like unit tests do for normal code. It does not replace manual review. The previous lesson's human scores are what tell you whether an automated metric can be trusted.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A factory's automated quality sensors check every single product on the line while human inspectors sample a smaller subset for deeper review. Automated evaluation plays that same comprehensive scalable role for reviewing model responses.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team could only manually review a tiny fraction of their daily response volume missing quality issues in the vast majority of unreviewed responses. Adding automated evaluation metrics gave them comprehensive coverage for the first time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Manual evaluation from the previous lesson gives detailed judgments on a sample. Automated evaluation extends coverage to a whole test set or all live traffic with less nuance per response. The two work together: human labels validate the automated metrics.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Automated evaluation | Scoring responses with code or a grader model instead of a person |
| Metric | A measurable stand in for some aspect of quality |
| Rule based check | A deterministic test such as valid JSON or a length limit or a required phrase |
| Reference based metric | A score that compares the response with a known good answer such as ROUGE or exact match |
| LLM as a judge | Using a model with a rubric to score responses that rules cannot judge |
| Metric validation | Checking that a metric's scores agree with human scores before trusting it |

### 3.2 Fundamental principles

Manual evaluation is nuanced but slow and covers a sample. Automated evaluation is fast and consistent and covers everything. A metric is only useful if it agrees with human judgment on your task so always check that agreement before relying on it.

![Manual evaluation being nuanced but slow and covering only a sample compared with automated evaluation being fast and consistent and covering everything](../images/automated-evaluation/1785887363787-231927546.png)

*This comparison shows exactly why automated evaluation matters: it fills the coverage gap manual review alone cannot close.*

### 3.3 Important components

- A test set of inputs with expected properties or reference answers.
- Rule based checks for anything that can be checked exactly such as format and length and required facts.
- Reference based metrics or an LLM judge for qualities rules cannot capture.
- Aggregation into pass rates per check so changes can be compared.
- Periodic validation against human scores from manual review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a test set of realistic inputs.
> - Choose the cheapest check that can judge each quality.
> - Run every response through the checks.
> - Report pass rates per check and compare with the last version.
> - Validate the metrics against human scores from time to time.

### 4.2 Internal processing

Start with rule based checks because they are free and exact. Is the output valid JSON. Is the intent one of the allowed values. Does the refund answer mention the refund window. Use reference based metrics when you have a known good answer and wording matters less. Use an LLM judge for qualities like helpfulness and give it a rubric with anchored score levels just like a human reviewer. Report results per check because a single overall score hides which part got worse.

![Defining metrics that approximate quality running every response through those metrics aggregating results across the full dataset comprehensive consistent quality signal produced](../images/automated-evaluation/1785887366143-624331323.png)

*This flow is exactly the scalable process behind automated evaluation extending quality measurement far beyond what manual review alone could cover.*

### 4.3 Data flow

There are three main types of automated metric. Rule based checks test format and length and required content. Reference based metrics such as exact match and BLEU and ROUGE measure overlap with a reference answer. They work for translation and summarisation but correlate poorly with quality for open ended chat answers. Model based metrics use another model as a judge or use embeddings to measure similarity.

![Types of automated evaluation metrics including text similarity metrics like BLEU or ROUGE model-based metrics using another model to score and rule-based checks like format or length compliance](../images/automated-evaluation/1785887369450-108307451.png)

*Combining these metric types together is exactly what produces a genuinely thorough automated evaluation covering different dimensions of quality.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team keeps a test set in version control. Every prompt or model change runs the test set through rule checks and an LLM judge. Pass rates are compared with the previous version and a drop blocks the change. A sample of judged responses is reviewed by people each month to confirm the judge still agrees with them.

![A team needing to evaluate a large volume of responses automated metrics applied consistently across the full set comprehensive quality signal generated quickly and cheaply results periodically validated against manual evaluation](../images/automated-evaluation/1785887372236-7719579.png)

*This end-to-end view is exactly how automated evaluation fits alongside manual review providing scale where manual review alone cannot reach.*

### 5.2 Component interaction

- The next lesson covers faithfulness which checks whether an answer sticks to its source material. Relevance follows after it.
- This builds on manual evaluation from the previous lesson which provides the human scores used to validate automated metrics.
- Golden datasets and regression testing later in this module build on the test set idea introduced here.

### 5.3 Scalability considerations

Rule based checks cost almost nothing and run on every response. An LLM judge costs a model call per response so teams run it on the test set for every change and on a sample of live traffic rather than on everything.

### 5.4 Where it fits in production

Production teams run automated evaluation in CI on every prompt change and on a sample of live traffic for monitoring. Low scoring live responses are sent to manual review.

---

## 6. Examples

### 6.1 Beginner example

Check every response for valid JSON and an allowed intent value and a word limit and required facts. The code in section 7.1 does exactly this over a small test set.

### 6.2 Intermediate example

Use another model as a judge to score helpfulness from 1 to 5 with an anchored rubric. Structured output makes the score easy to read in code.

```python
from typing import Literal
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()

class Verdict(BaseModel):
    reasoning: str
    score: Literal[1, 2, 3, 4, 5]

JUDGE_INSTRUCTIONS = """You grade a customer support reply for helpfulness.
5 = answers the question fully and gives a clear next step.
3 = answers partly or misses the next step.
1 = does not answer the question.
Explain briefly, then give the score."""

def judge(question, reply):
    response = client.responses.parse(
        model="gpt-4.1-mini",
        instructions=JUDGE_INSTRUCTIONS,
        input=f"Question: {question}\nReply: {reply}",
        text_format=Verdict,
        temperature=0,
    )
    return response.output_parsed

if __name__ == "__main__":
    verdict = judge("Where is my parcel?", "Your parcel is on the way!")
    print(verdict.score, verdict.reasoning)
```

This needs an API key so it is not run here. For the reply Your parcel is on the way! a judge following this rubric would give a low score because there is no tracking detail or next step. Asking for reasoning before the score tends to make judge scores more consistent.

Before trusting a judge or any metric check that it agrees with the human scores from manual evaluation:

```python
from scipy.stats import spearmanr

human_scores = [5, 4, 2, 1, 3, 5, 2, 4, 1, 3]
metric_scores = [0.91, 0.80, 0.55, 0.20, 0.60, 0.88, 0.35, 0.62, 0.30, 0.70]

rho, p_value = spearmanr(human_scores, metric_scores)
print(f"Spearman correlation with human scores: {rho:.2f}")
print("Trust the metric for this task" if rho >= 0.7 else "Metric does not track human judgment well")
```

Running this prints:

```text
Spearman correlation with human scores: 0.96
Trust the metric for this task
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform runs rule checks on every generated reply and an LLM judge on a 5 percent sample. Replies that fail a rule or score 2 or below go to a manual review queue. Each month reviewers also score 100 judged replies so the team can check that the judge still agrees with people.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an automated evaluation over a small test set using rule based checks. Each test case states the facts the answer must mention.

```python
import json
import re

TEST_CASES = [
    {"question": "When will my refund arrive?", "must_mention": ["5", "working days"],
     "response": '{"answer": "Your refund will reach your account in 5 to 7 working days.", "intent": "refund"}'},
    {"question": "Can I pay with UPI?", "must_mention": ["upi"],
     "response": '{"answer": "Yes, UPI and cards are both accepted at checkout.", "intent": "payment"}'},
    {"question": "Where is my parcel?", "must_mention": ["tracking"],
     "response": "Your parcel is on the way!"},
    {"question": "Cancel my order", "must_mention": ["cancel"],
     "response": '{"answer": "We are looking into your request and will get back to you shortly with more details about the next steps for your order.", "intent": "other"}'},
]
ALLOWED_INTENTS = {"refund", "payment", "delivery", "cancel", "other"}

def evaluate(case, max_words=20):
    try:
        data = json.loads(case["response"])
    except json.JSONDecodeError:
        return {"valid_json": False, "intent_ok": False, "length_ok": False, "facts_ok": False}
    answer = data.get("answer", "")
    words = re.findall(r"\w+", answer)
    return {
        "valid_json": True,
        "intent_ok": data.get("intent") in ALLOWED_INTENTS,
        "length_ok": len(words) <= max_words,
        "facts_ok": all(term in answer.lower() for term in case["must_mention"]),
    }

if __name__ == "__main__":
    results = [evaluate(c) for c in TEST_CASES]
    for case, r in zip(TEST_CASES, results):
        failed = [k for k, ok in r.items() if not ok]
        print(f"{case['question']:<28} {'PASS' if not failed else 'FAIL ' + ', '.join(failed)}")
    for check in results[0]:
        rate = sum(r[check] for r in results) / len(results)
        print(f"{check:<11} pass rate {rate:.0%}")
```

Running this file prints:

```text
When will my refund arrive?  PASS
Can I pay with UPI?          PASS
Where is my parcel?          FAIL valid_json, intent_ok, length_ok, facts_ok
Cancel my order              FAIL length_ok, facts_ok
valid_json  pass rate 75%
intent_ok   pass rate 75%
length_ok   pass rate 50%
facts_ok    pass rate 50%
```

### 7.2 Code explanation

- evaluate parses the response as JSON first. If parsing fails every check fails because nothing else can be trusted.
- intent_ok checks the intent against an allowlist and length_ok counts words in the answer.
- facts_ok checks that every required term appears. This is a simple form of a reference check.
- The report shows which case failed which check and the pass rate per check. Per check rates show exactly what to fix: here the parcel reply ignored the JSON format and the cancel reply was long and vague.

### 7.3 Best coding practices

- Use the cheapest check that can judge each quality. Rules before judges.
- Report pass rates per check not one blended score.
- Keep the test set in version control and add a case for every bug found.
- Validate any metric or judge against human scores before trusting it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Evaluate which implements standard metrics such as exact match and BLEU and ROUGE.
- Ragas and DeepEval which provide ready made LLM judge metrics for RAG and chat applications.
- promptfoo which runs test cases with assertions from a config file and fits into CI.

### 8.2 Frameworks

Observability platforms such as LangSmith and Langfuse store test sets and run evaluators over them and compare results between prompt versions.

### 8.3 Tools

Golden datasets later in this module give automated metrics a trusted set of inputs and expected answers to score against.

### 8.4 When to use each

Use rule checks for format and required content. Use reference metrics when you have known good answers and wording is fairly fixed. Use an LLM judge for subjective qualities and always validate it against human scores.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automated evaluation provides comprehensive coverage across every response not just a sample.
- It runs quickly and cheaply enabling continuous ongoing quality monitoring.

### 9.2 Drawbacks

- Automated metrics can miss subtle problems that people would catch.
- A metric that stops matching real quality can mislead a team without anyone noticing.
- LLM judges have known biases. They can prefer longer answers and the first answer shown in a pair and answers in their own style.
- BLEU and ROUGE reward word overlap so a correct answer in different words can score low.

### 9.3 Trade-offs

Automated evaluation trades nuance for speed and coverage. It works best alongside manual review: automation checks everything quickly and people check the automation.

### 9.4 Common mistakes

- Trusting a metric without checking it against human scores.
- Using only one metric and missing other kinds of failure.
- Using BLEU or ROUGE to judge open ended chat answers.
- Letting the judge see which version produced a response or comparing pairs in only one order.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs automated evaluation on every prompt or model change like unit tests and pairs it with regular manual review that validates the metrics.

### 10.2 Optimization techniques

Combine metric types: rules for format and content and reference metrics where answers are fixed and an LLM judge for subjective qualities. Run cheap checks first and call the judge only on cases that pass them.

### 10.3 Validation recommendations

Measure how well a metric agrees with human scores on the same responses using a rank correlation such as Spearman. Repeat this after every model or prompt change because the agreement can drift.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI Gen AI evaluation service offers both computation based metrics and model based metrics that use a judge model with a rubric.

### 11.2 OpenAI

OpenAI provides an Evals feature in its platform and the open source evals framework for running automated test sets against models and prompts.

### 11.3 Meta

Meta's Llama model cards report results on many automated benchmarks alongside human evaluations.

### 11.4 LMSYS research

The 2023 paper Judging LLM-as-a-Judge from the LMSYS team showed that strong model judges can agree with human preferences at a level close to agreement between humans. It also documented position and verbosity bias.

### 11.5 Amazon

Amazon Bedrock offers model evaluation jobs that use automatic metrics or a judge model or human workers to score model outputs.

### 11.6 Microsoft

Azure AI Foundry provides built in evaluators for qualities such as groundedness and relevance and coherence that can run on test sets in CI.

### 11.7 Production architecture

A typical production setup keeps a versioned test set and runs rule checks and an LLM judge on every change in CI. It also scores a sample of live traffic and validates the judge against monthly human reviews.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small automated evaluation pipeline with rule checks over a test set and an optional LLM judge and validate one metric against your own manual scores.

### 12.2 Step-by-step implementation

1. Write ten test cases with the facts each answer must mention.
2. Add rule checks for format and length and required facts.
3. Print pass rates per check.
4. Score the same ten responses by hand and compute Spearman correlation with one automated metric.
5. Optionally add an LLM judge with an anchored rubric.

### 12.3 Production-ready approach

A production ready approach uses a versioned test set and cheap rule checks first and a validated LLM judge for subjective qualities and runs everything on every change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an automated metric that stops correlating well with real quality after a prompt or model change silently misleading the team.

### 13.2 Debugging techniques

When automated scores look strong but real complaints increase periodically re-validate the metrics against manual review to check for a correlation gap.

### 13.3 Monitoring

Monitor automated evaluation scores continuously using sudden shifts as an early warning signal for quality regressions.

### 13.4 Logging

Log every automated evaluation result alongside the response it scored supporting review and trend analysis over time.

### 13.5 Security

Include safety-relevant automated checks alongside quality checks catching potential issues at scale that manual review alone could not cover comprehensively.

### 13.6 Cost optimization

Automated evaluation runs far more cheaply than manual review at scale making it the practical choice for comprehensive ongoing quality monitoring.

---

## 14. Summary

### 14.1 Key takeaways

- Automated evaluation scores responses with code or a grader model at scale.
- Use rule checks first and reference metrics or an LLM judge where rules cannot judge.
- Validate every metric against human scores before trusting it.

### 14.2 Important points to remember

- Report pass rates per check rather than one blended score.
- Periodically validate automated metrics against manual review.
- The next lesson covers faithfulness which checks whether an answer sticks to its sources.

### 14.3 Quick revision

Automated evaluation scores responses with rules and reference metrics and LLM judges at scale and complements manual review which validates those metrics. The next lesson covers faithfulness which checks whether an answer sticks to its sources.

