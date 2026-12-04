# Hallucination Detection

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/hallucination-detection

The previous lesson covered relevance: whether an answer addresses the question. This lesson covers hallucination detection. Instead of only measuring quality after the fact it actively catches made up information before it reaches a user.

![A generated answer checked for unsupported or fabricated claims with hallucinations flagged](../images/hallucination-detection/1785845408172-631958840.png)

*This is exactly what hallucination detection does: it identifies claims in a generated answer that are not actually supported.*

---

## 1. Introduction

### 1.1 What is it?

Hallucination detection actively identifies fabricated or unsupported information in a generated answer. It usually combines several signals such as a faithfulness score a check for invented numbers or names and a consistency check across several sampled answers.

### 1.2 Why does it exist?

Language models generate fluent text one token at a time and nothing in that process guarantees the text is true. Even a well designed RAG prompt can produce a confident answer with a detail that is not in the documents. An active check is needed to catch such answers before users act on them.

### 1.3 Why should you learn it?

Hallucination detection turns the metrics from this module (faithfulness and relevance) into a working safety step in your application. It is one of the first things interviewers and senior engineers ask about when you show them an LLM feature.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A careful editor flags a sentence in an article that sounds plausible but cannot actually be verified against any real source before the article gets published. Hallucination detection performs this same flagging for a RAG system's answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system occasionally produces a confident well-written answer containing a fabricated detail not actually supported by any retrieved content. Hallucination detection solves this by actively flagging and blocking such answers before they reach the user.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Faithfulness and relevance scores are usually computed offline on a sample of past answers. That tells you how often things go wrong but it does not stop a bad answer reaching the user who is chatting right now. Hallucination detection runs in the request path and decides what the user actually sees.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hallucination | Confident sounding content that is not true or not supported by the given context |
| Intrinsic hallucination | Content that contradicts the given context (the context says 5 days and the answer says 2 days) |
| Extrinsic hallucination | Content that cannot be verified from the context at all (an invented cashback offer) |
| Detection signal | A specific check such as a faithfulness score used to flag a possible hallucination |
| Self-consistency check | Sampling the model several times and flagging facts that change between samples |

### 3.2 Fundamental principles

Useful detection signals include a low faithfulness score (from the faithfulness lesson) numbers names or dates in the answer that never appear in the context and disagreement between several sampled answers to the same question. The last idea comes from the SelfCheckGPT research: when a model really knows a fact it repeats it across samples and when it is guessing the details change.

![Hallucination detection signals including low faithfulness score covered earlier low context recall covered previously and model confidence or consistency checks](../images/hallucination-detection/1785796951228-688951463.png)

*Combining these different signals together is exactly what produces a more reliable robust hallucination detector than relying on any single signal alone.*

### 3.3 Important components

- A faithfulness check from earlier in this module as the core grounding signal.
- Cheap rule based checks such as numbers or entity names in the answer that are missing from the context.
- A consistency check across a few sampled answers for cases without context.
- A decision step that delivers the answer or replaces it with an honest fallback and logs the case.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Generate an answer using the RAG pipeline.
> - Run the detection checks: faithfulness, invented facts and consistency.
> - If any check fails replace the answer with an honest fallback or send it for review.
> - If all checks pass deliver the answer to the user as normal.

### 4.2 Internal processing

A generated answer runs through hallucination checks getting flagged for review or block if issues are found or delivered to the user if clean.

![A generated answer running through hallucination checks being flagged for review or block or delivered to user if clean](../images/hallucination-detection/1785796953206-434835965.png)

*This active check-and-branch flow is exactly what makes hallucination detection a production safeguard not just a passive evaluation metric.*

### 4.3 Data flow

Hallucinations have two common root causes. When retrieval misses the passage that holds the answer the model fills the gap with invented content. When the grounding instruction in the prompt is weak the model mixes in what it remembers from training instead of staying inside the context.

![Missing context from low recall covered earlier causing the model to fill gaps with invented content and weak grounding instructions causing the model to stray from provided context](../images/hallucination-detection/1785796955376-548298636.png)

*Understanding these root causes is exactly what helps a team fix the underlying issue not just detect its symptoms after the fact.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a hallucination is detected the output guardrails from the Prompt Security module can block the response before it reaches the user.

![Hallucination detected having guardrails covered in an earlier module block the response](../images/hallucination-detection/1785796956941-663337146.png)

*Hallucination detection is a specific kind of output guardrail like the ones covered in the Prompt Security module.*

### 5.2 Component interaction

- Hallucination detection reuses faithfulness and relevance from earlier in this module as live signals.
- It works as a specific output guardrail of the kind covered in the Prompt Security module.
- Benchmarking covered in the next lesson lets you compare how often different models or prompts hallucinate on the same test set.

### 5.3 Scalability considerations

Running hallucination detection on every response adds compute cost so many systems apply it selectively based on risk level or sample rate.

### 5.4 Where it fits in production

Hallucination detection fits into every production RAG system as an active safety layer especially critical in high-stakes domains.

---

## 6. Examples

### 6.1 Beginner example

The context says refunds take 5 business days. The answer says refunds take 2 days. A simple rule notices that the number 2 appears in the answer but not in the context and flags the answer. This one check catches a surprising share of real support bot hallucinations because prices dates and limits are where models most often guess.

### 6.2 Intermediate example

Combine a faithfulness score with the invented number check and a self-consistency check. Flag the answer if any signal fails and show the reasons in the logs. The code in section 7 does exactly this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's loan assistant answers questions about interest rates from its rate sheet. Every answer goes through a number check and a judge model faithfulness check before it is shown. If either fails the user sees "Please check the latest rates on the rate sheet page" with a link. Flagged answers are reviewed weekly and the common ones become new test cases.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example you can run without any API key. The faithfulness check uses simple keyword matching so you can see the logic. In production you would plug in the judge model faithfulness scorer from the faithfulness lesson.

```python
import re

STOP = {"the", "a", "an", "is", "are", "of", "to", "in", "on", "and", "for", "within", "your", "you", "be", "take", "takes"}
FALLBACK = "I could not find a reliable answer to that in our documents. Let me connect you to the support team."


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def numbers(text):
    return set(re.findall(r"\d+(?:\.\d+)?", text))


def split_claims(answer):
    return [s for s in re.split(r"(?<=[.!?])\s+", answer.strip()) if s]


def faithfulness(answer, context):
    claims = split_claims(answer)
    if not claims:
        return None
    context_words = words(context)
    supported = sum(1 for c in claims if words(c) <= context_words)
    return supported / len(claims)


def self_consistency(samples):
    first = numbers(samples[0])
    agree = sum(1 for s in samples[1:] if numbers(s) == first)
    return agree / (len(samples) - 1)


def detect_hallucination(answer, context, samples, threshold=0.8):
    reasons = []
    score = faithfulness(answer, context)
    if score is not None and score < threshold:
        reasons.append(f"faithfulness {score:.2f} is below {threshold}")
    invented = sorted(numbers(answer) - numbers(context))
    if invented:
        reasons.append(f"numbers not in context: {invented}")
    consistency = self_consistency(samples)
    if consistency < 0.5:
        reasons.append(f"samples disagree, consistency {consistency:.2f}")
    return {"hallucinated": bool(reasons), "reasons": reasons}


context = "Refunds are processed within 5 business days. Refunds go back to the original payment method."

cases = {
    "grounded": (
        "Refunds are processed within 5 business days.",
        ["Refunds take 5 business days.", "About 5 business days.", "Within 5 business days."],
    ),
    "invented": (
        "Refunds are processed within 2 days. You also get a 10 percent cashback.",
        ["Refunds take 2 days.", "Around 7 days.", "Usually 3 days."],
    ),
}

for name, (answer, samples) in cases.items():
    result = detect_hallucination(answer, context, samples)
    shown = FALLBACK if result["hallucinated"] else answer
    print(name, result)
    print("  user sees:", shown)
```

Running this prints:

```text
grounded {'hallucinated': False, 'reasons': []}
  user sees: Refunds are processed within 5 business days.
invented {'hallucinated': True, 'reasons': ['faithfulness 0.00 is below 0.8', "numbers not in context: ['10', '2']", 'samples disagree, consistency 0.00']}
  user sees: I could not find a reliable answer to that in our documents. Let me connect you to the support team.
```

### 7.2 Code explanation

- faithfulness scores the share of answer sentences whose content words all appear in the context.
- The invented numbers check compares numbers in the answer with numbers in the context. Prices dates and limits are where models guess most often.
- self_consistency compares the numbers in several sampled answers. In real use you would call the model three to five times with a non zero temperature.
- detect_hallucination returns a flag and readable reasons. When flagged the user sees an honest fallback instead of the risky answer.

### 7.3 Best coding practices

- Combine multiple detection signals rather than relying on a single check for more reliable flagging.
- Provide a clear honest fallback response when hallucination gets detected rather than silently failing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAGAS and DeepEval provide faithfulness metrics that work as the main grounding signal.
- SelfCheckGPT is an open research method and code for detecting hallucinations by comparing sampled answers.
- Vectara's open HHEM model scores whether a summary is consistent with its source document and is used in their public hallucination leaderboard.
- Guardrails AI and NVIDIA NeMo Guardrails let you run such checks as output rails around a model call.

### 8.2 Frameworks

Most production-grade RAG frameworks now include hallucination detection as a standard configurable safety component.

### 8.3 Tools

Automated monitoring dashboards can track hallucination detection rates continuously across production traffic.

### 8.4 When to use each

Apply hallucination detection actively in every production RAG system especially in high-stakes domains where a fabricated answer carries real consequences.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Actively protects users from receiving fabricated confidently-worded but unsupported information.
- Combines multiple evaluation signals into a more robust reliable detection mechanism.

### 9.2 Drawbacks

- Adds compute cost from running detection checks on every response.
- Can occasionally produce false positives flagging genuinely correct answers.

### 9.3 Trade-offs

Hallucination detection trades some added cost and occasional false positives for significantly reduced risk of delivering fabricated content to users.

### 9.4 Common mistakes

- Relying on a single detection signal missing cases a combined approach would have caught.
- Not providing a clear honest fallback response when hallucination gets flagged.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice combines multiple detection signals and provides an honest clear fallback when hallucination gets flagged.

### 10.2 Optimization techniques

Apply full hallucination detection selectively based on risk level using lighter checks for lower-stakes responses.

### 10.3 Performance recommendations

Monitor false positive and false negative rates regularly tuning detection thresholds based on real production outcomes.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's check grounding API in Vertex AI scores how well an answer is supported by facts you provide and returns citations for supported claims.

### 11.2 OpenAI

OpenAI published the SimpleQA benchmark to measure how often models answer short factual questions wrongly versus admitting they do not know.

### 11.3 Amazon

Amazon Bedrock Guardrails include a contextual grounding check that blocks responses not grounded in the source. Bedrock also offers Automated Reasoning checks that verify answers against rules written as formal logic.

### 11.4 Microsoft

Azure AI Content Safety offers groundedness detection that flags ungrounded sentences in an answer by comparing it with the source documents.

### 11.5 Vectara

Vectara maintains a public hallucination leaderboard that measures how often popular models add unsupported content when summarising documents.

### 11.6 Production architecture

A typical high stakes RAG system runs cheap rule checks on every answer and a judge model faithfulness check on every answer or a risk based sample. Failing answers are replaced with a fallback and logged for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a hallucination detection system and test it on both grounded and intentionally fabricated answers.

### 12.2 Step-by-step implementation

1. Write ten questions with a short context each. For half of them write a grounded answer and for the other half add an invented number or a made up policy.
2. Implement a hallucination detector combining faithfulness an invented number check and a consistency check.
3. Run the detector across all test answers and count true and false flags.
4. Tune the threshold until fabricated answers are caught without blocking grounded ones.

### 12.3 Production-ready approach

A production-ready approach applies hallucination detection continuously in production monitoring flag rates and tuning thresholds based on real outcomes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not tuning detection thresholds carefully producing either too many false positives or missing genuine hallucinations.

### 13.2 Debugging techniques

If a hallucination detector flags too many genuinely correct answers review and adjust its threshold and combined signal weighting.

### 13.3 Monitoring

Monitor hallucination flag rates continuously watching for spikes that might indicate a broader retrieval or grounding regression.

### 13.4 Logging

Log every flagged response along with its detection signals making it easier to audit and improve detection accuracy over time.

### 13.5 Security

Treat hallucination detection as a critical safety control especially in high-stakes domains where fabricated answers could cause real harm.

### 13.6 Cost optimization

Apply full hallucination detection selectively based on risk level using lighter cheaper checks for lower-stakes responses.

---

## 14. Summary

### 14.1 Key takeaways

- Hallucination detection actively identifies fabricated or unsupported content in generated answers.
- It combines faithfulness rule based checks and consistency across samples into one decision.
- It runs in the request path as a safety layer and not only as an offline metric.

### 14.2 Important points to remember

- Combine multiple detection signals for more reliable flagging.
- Provide a clear honest fallback response when a hallucination is flagged.
- The next lesson covers benchmarking: comparing models and prompts on a shared test set.

### 14.3 Quick revision

Hallucination detection combines faithfulness rule based checks and consistency signals into a production safety step that blocks or flags risky answers before they reach users. The next lesson covers benchmarking which lets you compare candidates fairly on the same tasks.

