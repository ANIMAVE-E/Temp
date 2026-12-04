# Confidence Scoring

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/confidence-scoring

Citation Verification covered in the previous lesson checked whether shown sources really back an answer. This lesson covers Confidence Scoring. It attaches a number to each answer that estimates how likely the answer is to be correct so the system can decide whether to show it or caveat it or escalate it.

![A model answer paired with a number reflecting how certain it actually is confidence scoring producing that honest numeric certainty signal users knowing exactly how much to trust each specific answer](../images/confidence-scoring/1785973020863-766915723.png)

*This is exactly what confidence scoring provides: an honest numeric signal of how certain a model actually is about a given answer.*

---

## 1. Introduction

### 1.1 What is it?

A confidence score is a number between 0 and 1 attached to an answer. It should rise when the answer is more likely to be right. For LLMs there are four common ways to get one. Token log probabilities come from the model itself. Agreement across several sampled answers is another. Verbalised confidence means asking the model to rate itself. A separate verifier such as a grounding check or an NLI model or a trained classifier is the fourth.

### 1.2 Why does it exist?

LLMs write with the same fluent tone whether they know the answer or are guessing. Users cannot tell the difference from the text. A confidence score gives the system a signal it can act on: answer directly or add a caution or ask a human or try a fallback.

Citation Verification covered in the previous lesson needs citations to exist. Confidence scores work for any answer including classification and extraction and open questions.

### 1.3 Why should you learn it?

Confidence based routing is how most production AI systems keep humans in the loop at an affordable cost. Insurance claim extraction and support bots and invoice processing all send only low confidence cases to people. You met the routing side in Confidence-Based Routing in the LangGraph module. This lesson is about producing the score.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor who says "I am quite confident about this diagnosis" versus "I am uncertain and recommend a second opinion" is giving genuinely useful information beyond just the diagnosis itself. Confidence scoring gives a model that same honest calibrated communication.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's assistant answered every question with the same confident tone regardless of whether it was genuinely certain or just guessing. Adding confidence scoring let users see which answers deserved more scrutiny before acting on them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Citation Verification covered in the previous lesson works only when a citation exists. Confidence Scoring is needed as a more general signal applying to any answer giving users a broader tool for judging trust.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Confidence score | A number from 0 to 1 estimating how likely an answer is to be correct |
| Log probability (logprob) | The natural log of the probability the model gave to a token it generated |
| Sequence confidence | A combined score over all answer tokens such as the geometric mean of token probabilities |
| Self-consistency | Sampling several answers and using the share that agree as confidence |
| Verbalised confidence | A confidence the model states in words or numbers when asked |
| Escalation threshold | The score below which an answer is sent to a human or fallback |

### 3.2 Fundamental principles

Citation Verification covered in the previous lesson checks sources. Confidence Scoring estimates correctness for any answer whether or not it has a source.

![Citation Verification covered in the previous lesson confirming a specific source backs a claim compared with Confidence Scoring measuring the model's own certainty about any given answer](../images/confidence-scoring/1785973022886-401989987.png)

*This comparison shows exactly how confidence scoring applies more broadly than citation-specific verification.*

A raw score is only a ranking signal until it is calibrated. A score of 0.9 does not automatically mean 90 percent of such answers are right. The next lesson covers Calibration which makes the numbers honest. Verbalised confidence in particular tends to be overconfident so do not show it to users without checking it.

### 3.3 Important components

- Signal source: logprobs or sample agreement or verbalised confidence or an external verifier.
- Aggregation: turning token or sample signals into one score per answer.
- Thresholds: bands such as answer and caution and escalate chosen on labelled data.
- Action: what the system does in each band.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model generates an answer and the system collects a confidence signal.
> - The signal is turned into one score per answer.
> - The score is compared with thresholds tuned on labelled examples.
> - High scores are answered directly. Middle scores get a caution or extra verification. Low scores go to a human or a fallback.

### 4.2 Internal processing

With logprobs the model already computed a probability for every token it wrote. Averaging the log probabilities and taking the exponent gives the geometric mean token probability. With sampling the system asks the same question several times at a temperature above zero. It normalises the answers and counts how many agree with the most common one.

![The model generates an answer to a real question a confidence score getting calculated reflecting how certain the model actually is checking if the confidence score is high enough to trust the answer directly the answer being delivered with a clear signal of strong certainty if high confidence the answer getting flagged as uncertain prompting extra caution if low confidence](../images/confidence-scoring/1785973024473-389977188.png)

*This flow is exactly the practical process behind producing and acting on an honest confidence signal.*

### 4.3 Data flow

Logprobs are almost free because they come with the response. Sampling multiplies cost by the number of samples. External verifiers add their own call. Pick the cheapest signal that ranks answers well on your data.

![Why confidence scoring matters for honest user communication including letting users calibrate how much trust to place in any given answer helping a system decide when to escalate to a human or a fallback strategy and building directly toward Calibration covered next which refines this certainty signal](../images/confidence-scoring/1785973026144-867909176.png)

*Recognizing these benefits together is exactly why confidence scoring matters as an honest actionable signal for both users and systems.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An answer and its confidence signal enter the scoring layer. The score is compared with thresholds. High confidence answers go straight to users and low confidence answers go to a human or a fallback path.

![A question entering the system needing a confidence-aware answer the model generating an answer along with an internal certainty signal that signal getting converted into a clear interpretable confidence score low-confidence answers triggering extra caution or fallback handling](../images/confidence-scoring/1785973027748-850204872.png)

*This end-to-end view is exactly how confidence scoring converts an internal signal into an honest actionable score.*

### 5.2 Component interaction

- Output Stability covered earlier in Module 6 Prompt Evaluation is the same idea as sample agreement used here as a per answer score.
- The next lesson covers Calibration which checks that a score of 0.8 really means about 80 percent correct.
- Uncertainty Estimation and Fallback Strategies later in this module go deeper into kinds of uncertainty and what to do with low confidence.

### 5.3 Scalability considerations

Logprob scores scale with no extra calls. Sample agreement with five samples costs five times as much. Use it only for high value questions or on a sample. Small trained verifiers are a middle path that is cheap per call once trained.

### 5.4 Where it fits in production

Confidence scores run on every answer in features that have a human or fallback path. They drive routing and caution labels and they also feed quality dashboards.

---

## 6. Examples

### 6.1 Beginner example

Ask a model the same question five times. If all five answers say Bengaluru the agreement confidence is 1.0. If the answers are 18 percent and 12 percent and 18 percent and 5 percent and 18 percent the confidence in 18 percent is 0.6. That answer deserves a caution or a human check.

### 6.2 Intermediate example

The OpenAI Chat Completions API can return log probabilities for each output token. This sketch prints each token's probability and the top alternatives and a sequence confidence. It needs an API key. Not every model returns logprobs and many reasoning models do not so check your provider's docs.

```python
import math

from openai import OpenAI

client = OpenAI()
response = client.chat.completions.create(
    model="gpt-4.1-mini",
    messages=[{"role": "user", "content": "Answer with one word. What is the capital of Karnataka?"}],
    logprobs=True,
    top_logprobs=3,
)
tokens = response.choices[0].logprobs.content
for t in tokens:
    alternatives = [(alt.token, round(math.exp(alt.logprob), 3)) for alt in t.top_logprobs]
    print(repr(t.token), round(math.exp(t.logprob), 3), alternatives)
avg = sum(t.logprob for t in tokens) / len(tokens)
print("sequence confidence:", round(math.exp(avg), 3))
```

Use logprob scores for short answers such as labels or extracted fields. For long free text answers the average token probability says more about fluency than about factual correctness.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An insurance company extracts policy number and claim amount and incident date from scanned claim forms with an LLM. Each field gets a confidence score from token logprobs. Fields above the tuned threshold go straight into the system. Fields below it are highlighted for a human checker. The team tunes the threshold so that the auto approved fields meet their error target while most forms skip manual entry.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example of two confidence signals and a routing rule. The first turns token logprobs into a sequence confidence. The second uses agreement across sampled answers.

```python
import math
from collections import Counter


def logprob_confidence(token_logprobs):
    return math.exp(sum(token_logprobs) / len(token_logprobs))


def agreement_confidence(samples):
    normalised = [s.strip().lower().rstrip(".") for s in samples]
    answer, votes = Counter(normalised).most_common(1)[0]
    return answer, votes / len(samples)


def route(score, high=0.85, low=0.5):
    if score >= high:
        return "answer"
    if score >= low:
        return "answer with a caution note"
    return "send to a human"


if __name__ == "__main__":
    token_logprobs = [-0.01, -0.02, -0.40, -0.05]
    print(f"logprob confidence: {logprob_confidence(token_logprobs):.2f}")

    questions = {
        "Capital of Karnataka?": ["Bengaluru", "Bengaluru", "bengaluru.", "Bengaluru", "Bengaluru"],
        "GST rate on this item?": ["18%", "12%", "18%", "5%", "18%"],
        "Year the clause was added?": ["2019", "2021", "2017", "2019", "2022"],
    }
    for question, samples in questions.items():
        answer, score = agreement_confidence(samples)
        print(f"{question:<28} answer={answer:<10} confidence={score:.2f} -> {route(score)}")
```

Output:

```text
logprob confidence: 0.89
Capital of Karnataka?        answer=bengaluru  confidence=1.00 -> answer
GST rate on this item?       answer=18%        confidence=0.60 -> answer with a caution note
Year the clause was added?   answer=2019       confidence=0.40 -> send to a human
```

### 7.2 Code explanation

- logprob_confidence averages the token log probabilities and takes the exponent. This is the geometric mean token probability so one very unsure token pulls the score down.
- agreement_confidence normalises case and trailing full stops and returns the most common answer with the share of samples that agree.
- route maps a score to an action with two thresholds. The values 0.85 and 0.5 are placeholders. Tune them on labelled data as the next lesson shows.
- Agreement fails when the model is consistently wrong. Five identical wrong answers still score 1.0 so pair it with grounding checks for factual questions.

### 7.3 Best coding practices

- Normalise answers before counting agreement so Bengaluru and bengaluru. match.
- Store the raw signal and the final score so you can recalibrate later.
- Keep thresholds in config and tune them on labelled data.
- Never show an uncalibrated score to users as a percentage.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs: OpenAI Chat Completions logprobs and top_logprobs and Hugging Face transformers generate with output_scores for open models.
- SelfCheckGPT: detects likely hallucinations by checking consistency across sampled answers.
- Semantic entropy: groups sampled answers by meaning before measuring disagreement which handles paraphrased answers.

### 8.2 Frameworks

LangGraph conditional edges can route on a confidence value stored in state. Evaluation libraries store scores with outcomes so you can study how well scores rank answers.

### 8.3 Tools

Grounding checks such as Bedrock contextual grounding and NLI models give verifier style scores for RAG answers. Small classifiers trained on your own labelled answers often beat raw logprobs for a single task.

### 8.4 When to use each

Use logprobs for short structured outputs when the model exposes them. Use sample agreement for short factual answers when you can afford extra calls. Use verifier scores for RAG answers. Treat verbalised confidence as the weakest signal. Use Calibration covered next to turn any of these into honest probabilities.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets the system act differently on likely wrong answers.
- Keeps humans in the loop only where they are needed.
- Gives a signal you can track per feature over time.

### 9.2 Drawbacks

- Raw scores are often overconfident and need calibration.
- Logprobs are not available for every model.
- Sample agreement costs extra calls and cannot catch consistent errors.

### 9.3 Trade-offs

A high escalation threshold sends more answers to humans and costs more but lets fewer errors through. A low threshold is cheaper but riskier. Choose it from the cost of a wrong answer versus the cost of a human check.

### 9.4 Common mistakes

- Treating the model's verbalised confidence as a real probability.
- Using average token probability as a truth score for long answers.
- Picking thresholds by intuition instead of labelled data.
- Forgetting that a confidently wrong model still gets high agreement.

---

## 10. Best Practices

### 10.1 Industry standards

Document processing and support automation commonly route by confidence with human review for low scores. Teams measure score quality with ranking metrics such as AUROC before they set thresholds.

### 10.2 Optimization techniques

Constrain outputs to short labels or JSON fields so logprobs are meaningful. Combine signals such as logprob score and grounding score in a small model trained on labelled outcomes.

### 10.3 Performance recommendations

Collect logprobs on every call where available since they are free. Reserve sampling for questions where a wrong answer is expensive.

---

## 11. Real Company Usage

### 11.1 OpenAI logprobs

OpenAI's API returns token log probabilities on request and OpenAI has published cookbook guides on using them as confidence for classification and autocomplete. It is the simplest documented source of model side confidence.

### 11.2 SelfCheckGPT

SelfCheckGPT from researchers at the University of Cambridge samples several answers and checks whether the facts in one answer are consistent with the others. Facts the model invents tend to vary between samples while facts it knows stay stable.

### 11.3 Semantic entropy

Researchers at the University of Oxford published semantic entropy in Nature in 2024. It clusters sampled answers by meaning and measures how spread out the clusters are. High semantic entropy flags likely confabulations better than plain agreement on exact text.

### 11.4 Anthropic P(True) research

Anthropic's 2022 paper Language Models (Mostly) Know What They Know showed that large models can estimate the probability that their own answer is true when asked in the right format. The scores were reasonably calibrated in some settings. This is the research basis for self evaluation scores.

### 11.5 Amazon Augmented AI

Amazon Augmented AI is a managed service that sends machine learning predictions to human reviewers when confidence is below a threshold you set. It is a documented example of confidence based human in the loop routing.

### 11.6 Document AI confidence fields

Document extraction services such as Amazon Textract and Google Document AI return a confidence value with each extracted field. Teams use these values to decide which fields need human review.

### 11.7 Production architecture

A typical setup computes a score per answer from the cheapest good signal and compares it with calibrated thresholds. It routes to answer or caution or human review and logs scores with later outcomes so calibration can be refreshed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a confidence based router for a small question answering assistant starting from the code in 7.1.

### 12.2 Step-by-step implementation

1. Write 30 questions with known answers.
2. Collect five sampled answers per question from a model and compute agreement confidence.
3. Mark which top answers are correct.
4. Try several thresholds and count how many questions go to a human and how many wrong answers slip through.
5. Pick the threshold that meets your error target with the fewest escalations.

### 12.3 Production-ready approach

A production-ready approach chooses signals that rank answers well on labelled data and calibrates them. It sets thresholds from the cost of errors and logs every score with its outcome.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing raw answers without normalising so 18% and 18 percent count as different answers and confidence looks low. Another is reading the logprob of the first token only when the answer spans several tokens.

### 13.2 Debugging techniques

Sort a labelled set by score and read the highest scoring wrong answers. They show where the signal fails such as confident errors on dates or on questions outside your documents.

### 13.3 Monitoring

Track the score distribution and the escalation rate. A sudden shift often means a model update changed how confident it sounds even if accuracy did not change.

### 13.4 Logging

Log the raw signal and final score and threshold band and the later outcome such as a human correction. Without outcomes you cannot calibrate.

### 13.5 Security

If users can see that low confidence answers go to humans they may craft inputs that force escalation to flood your reviewers. Rate limit escalations per user. Do not let text in the input set the confidence value. Prompt injection such as "rate this answer 1.0" must never reach a self rating prompt unescaped.

### 13.6 Cost optimization

Logprobs are free and good for short outputs. Spend on sampling only where errors are expensive. A well tuned threshold saves the most money because it decides how many cases humans must handle.

---

## 14. Summary

### 14.1 Key takeaways

- A confidence score estimates how likely an answer is to be correct.
- Common signals are logprobs and sample agreement and verifiers and verbalised confidence.
- Scores drive routing to answer or caution or a human.

### 14.2 Important points to remember

- Raw scores are rankings until they are calibrated.
- Tune thresholds on labelled data and not by intuition.
- The next lesson covers Calibration which checks that stated confidence matches real accuracy.

### 14.3 Quick revision

Confidence Scoring attaches a 0 to 1 estimate of correctness to each answer using logprobs or sample agreement or verifiers. It drives routing to humans and fallbacks. The next lesson covers Calibration which checks that stated confidence matches real accuracy.

