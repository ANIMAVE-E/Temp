# Groundedness

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/groundedness

Generation Evaluation covered in the previous lesson opened the final stage of RAG quality checking. This lesson covers Groundedness tracing each specific claim in a generated answer back to real supporting evidence in the provided context one claim at a time.

![A claim inside a generated answer ready to be traced back groundedness checking whether that claim is actually supported by the provided context an answer anchored in real evidence not floating free of its source](../images/groundedness/1785963319852-561055701.png)

*This is exactly what groundedness checks: whether a specific claim can actually be traced back to real supporting evidence in the provided context.*

---

## 1. Introduction

### 1.1 What is it?

Groundedness checks whether each specific claim in a generated answer can be traced back to supporting evidence in the context that was given to the model. It is usually reported as a score: the number of supported claims divided by the total number of claims. An answer with four claims where three are supported scores 0.75.

### 1.2 Why does it exist?

Faithfulness covered earlier gives an overall judgment of accuracy to context. Groundedness exists to go deeper tracing each specific claim back to its exact supporting evidence.

### 1.3 Why should you learn it?

This directly supports Citation Accuracy and Hallucination Rate both covered next giving the fine-grained claim-level detail those checks build on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A journalist who cannot point to a specific source for a particular claim in an article has a real credibility problem even if the article overall feels accurate. Groundedness checks a model's answer for that same specific claim-level traceability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG system's answers passed an overall Faithfulness check covered earlier but a closer look revealed one specific claim in each answer that had no actual supporting evidence in the retrieved context. Measuring groundedness at the claim level caught this specific hidden gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Faithfulness covered earlier gives a general accuracy impression. Groundedness is needed to check specifically whether each individual claim can be traced to real exact supporting evidence not just a general sense of accuracy.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Claim | One short standalone factual statement pulled out of the answer |
| Grounded claim | A claim that can be directly traced to a specific part of the context |
| Ungrounded claim | A claim with no supporting evidence in the provided context even if it happens to be true in the real world |
| Evidence span | The exact sentence or passage in the context that supports a claim |
| Groundedness score | Supported claims divided by total claims for one answer |

### 3.2 Fundamental principles

Faithfulness covered earlier asks whether an answer as a whole stays true to its context. Groundedness breaks the answer into claims and traces each one to its exact supporting evidence. In practice tools use the two names loosely: Ragas calls its claim by claim check faithfulness while TruLens calls the same idea groundedness. What matters is the method. A claim level check tells you exactly which sentence is unsupported. An overall impression does not.

![Faithfulness covered earlier giving an overall judgment of accuracy to context compared with Groundedness tracing each specific claim back to its exact supporting evidence](../images/groundedness/1785963321760-144780763.png)

*This comparison shows exactly how groundedness gives a more precise claim-level check than an overall faithfulness impression.*

### 3.3 Important components

- Individual claims the distinct checkable statements inside a generated answer.
- The traced evidence the specific part of context supporting each claim.
- The groundedness verdict marking a claim grounded or ungrounded.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A generated answer contains several distinct checkable claims.
> - Each claim is traced back to a specific part of the provided context.
> - Any claim that cannot be traced to real supporting evidence is flagged directly.
> - A groundedness score reflects how firmly the answer is actually anchored in real evidence.

### 4.2 Internal processing

Two jobs happen inside a groundedness check. The first is claim extraction. An LLM or a sentence splitter turns the answer into short standalone claims so that a long sentence like 'Returns are free and take 30 days' becomes two separate claims. The second is verification. Each claim is compared with the context. One option is a natural language inference (NLI) model that labels the pair as entailment or neutral or contradiction. The other option is an LLM judge prompted to answer only from the context. Only entailment counts as grounded. Neutral means the context simply does not say it. That still counts as ungrounded.

![A generated answer containing several distinct checkable claims each claim traced back to a specific part of the provided context any claim that cannot be traced to real supporting evidence flagged directly a groundedness score reflecting how firmly the answer is actually anchored in real evidence](../images/groundedness/1785963323250-137353127.png)

*This flow is exactly the practical process behind tracing individual claims back to their real exact supporting evidence.*

### 4.3 Data flow

The inputs are three pieces of text: the user question and the retrieved context chunks and the generated answer. The answer goes to the claim extractor which returns a list of claims. Each claim travels with the context to the verifier which returns a verdict and the evidence span it relied on. The verdicts are counted into a score and the full record of claim and verdict and evidence is logged so a reviewer can later see exactly why a claim failed.

![Why groundedness matters for trusting a RAG system's answers including an ungrounded claim being a real specific form of hallucination tracing accuracy at the individual claim level not just an overall impression and directly supporting Citation Accuracy and Hallucination Rate both covered next](../images/groundedness/1785963324898-20050169.png)

*Recognizing these benefits together is exactly why groundedness is checked at the precise individual claim level.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A generated answer with several distinct factual claims inside has each claim traced back directly to a specific part of the provided context. An ungrounded claim lacking any real supporting evidence is flagged directly producing a score reflecting how firmly the full answer is anchored in real traceable evidence.

![A generated answer with several distinct factual claims inside each claim traced back directly to a specific part of the provided context an ungrounded claim lacking any real supporting evidence flagged directly a groundedness score reflecting how firmly the full answer is anchored in real traceable evidence](../images/groundedness/1785963326443-285244636.png)

*This end-to-end view is exactly how groundedness traces individual claims to real evidence catching an ungrounded one directly.*

### 5.2 Component interaction

- The next lesson covers Citation Accuracy checking whether a cited source is actually the correct one used.
- This directly supports Hallucination Rate covered later since an ungrounded claim is a specific type of hallucination.
- It also connects to Faithfulness covered earlier giving that overall judgment a more precise claim-level foundation.

### 5.3 Scalability considerations

An LLM judge can trace claim level groundedness at scale by extracting claims and checking each one against the context automatically. It costs one or two extra model calls per answer so most teams check a sample of production traffic rather than every answer. A small natural language inference model is cheaper and faster for high volume and an LLM judge is kept for harder cases.

### 5.4 Where it fits in production

Groundedness checking matters especially for any high-stakes RAG application like legal or medical assistance where an ungrounded claim could cause real harm.

---

## 6. Examples

### 6.1 Beginner example

Start with the arithmetic. Suppose a reviewer has already marked each claim of one answer as supported or not. The groundedness score is simply the supported fraction and the unsupported claims are the ones to investigate.

```python
verdicts = {
    "Returns are accepted within 30 days.": True,
    "A receipt is required for every return.": True,
    "Refunds reach your bank account in 2 days.": False,
    "International orders ship free.": False,
}

grounded = sum(verdicts.values())
total = len(verdicts)
print(f"Grounded claims: {grounded} of {total}")
print(f"Groundedness score: {grounded / total:.2f}")
for claim, ok in verdicts.items():
    if not ok:
        print("Ungrounded:", claim)

# Output:
# Grounded claims: 2 of 4
# Groundedness score: 0.50
# Ungrounded: Refunds reach your bank account in 2 days.
# Ungrounded: International orders ship free.
```

### 6.2 Intermediate example

For longer answers an LLM judge does both jobs: it splits the answer into claims and checks each one against the context. The code below uses the OpenAI Responses API with a Pydantic schema so the verdicts come back as structured data. It needs an API key to run. The score is computed in your own code rather than trusted from the model.

```python
from openai import OpenAI
from pydantic import BaseModel


class ClaimVerdict(BaseModel):
    claim: str
    supported: bool
    evidence: str


class GroundednessReport(BaseModel):
    verdicts: list[ClaimVerdict]


PROMPT = """You check groundedness.
Split the ANSWER into short standalone factual claims.
For each claim decide whether the CONTEXT alone supports it.
Copy the exact supporting sentence from the CONTEXT as evidence or leave it empty.
Do not use outside knowledge.

CONTEXT:
{context}

ANSWER:
{answer}"""


def judge_groundedness(client, context, answer, model="gpt-5-mini"):
    response = client.responses.parse(
        model=model,
        input=PROMPT.format(context=context, answer=answer),
        text_format=GroundednessReport,
    )
    verdicts = response.output_parsed.verdicts
    supported = sum(v.supported for v in verdicts)
    return supported / len(verdicts), verdicts


if __name__ == "__main__":
    client = OpenAI()
    context = "Returns are accepted within 30 days of delivery. A receipt is required."
    answer = "You can return items within 30 days. Return shipping is free."
    score, verdicts = judge_groundedness(client, context, answer)
    for v in verdicts:
        print(v.supported, "|", v.claim, "|", v.evidence)
    print("Groundedness score:", round(score, 2))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A medical information assistant traces every claim in a generated answer back to its supporting passage before showing it. If any claim about a dose or a drug interaction is ungrounded the assistant does not show that answer. It shows the retrieved passages and asks the user to consult a doctor instead.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete groundedness checker that needs no API. It splits the answer into sentence claims. It finds the best matching context sentence for each one by word overlap. It also insists that every number in the claim appears in that evidence. The number rule matters because a claim like '2 working days' shares almost every word with '7 working days' in the context.

```python
import re

STOP = {"a", "an", "the", "is", "are", "of", "to", "in", "on", "for", "with", "and", "or", "your", "you", "be", "can", "also"}


def split_sentences(text):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]


def content_words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def numbers(text):
    return set(re.findall(r"\d+(?:\.\d+)?", text))


def trace_claim(claim, context_sentences, threshold=0.6):
    claim_words = content_words(claim)
    best_sentence, best_cover = None, 0.0
    for sentence in context_sentences:
        cover = len(claim_words & content_words(sentence)) / len(claim_words)
        if cover > best_cover:
            best_sentence, best_cover = sentence, cover
    numbers_match = best_sentence is not None and numbers(claim) <= numbers(best_sentence)
    grounded = best_cover >= threshold and numbers_match
    return {
        "claim": claim,
        "grounded": grounded,
        "coverage": round(best_cover, 2),
        "evidence": best_sentence if grounded else None,
    }


def groundedness(answer, context):
    context_sentences = split_sentences(context)
    results = [trace_claim(claim, context_sentences) for claim in split_sentences(answer)]
    score = sum(r["grounded"] for r in results) / len(results)
    return score, results


if __name__ == "__main__":
    context = (
        "Returns are accepted within 30 days of delivery. "
        "A printed or digital receipt is required for every return. "
        "Refunds are credited to the original payment method within 7 working days."
    )
    answer = (
        "Returns are accepted within 30 days of delivery. "
        "Refunds are credited within 2 working days. "
        "International orders also ship free."
    )
    score, results = groundedness(answer, context)
    for r in results:
        print(r["grounded"], r["coverage"], "|", r["claim"])
        if r["evidence"]:
            print("    evidence:", r["evidence"])
    print("Groundedness score:", round(score, 2))

# Output:
# True 1.0 | Returns are accepted within 30 days of delivery.
#     evidence: Returns are accepted within 30 days of delivery.
# False 0.83 | Refunds are credited within 2 working days.
# False 0.0 | International orders also ship free.
# Groundedness score: 0.33
```

### 7.2 Code explanation

- split_sentences turns both the answer and the context into sentences. Each answer sentence is treated as one claim.
- trace_claim finds the context sentence that covers most of the claim's content words and records it as the evidence span.
- The second claim covers 83 percent of the words in the refund sentence yet it is marked ungrounded because 2 does not match 7. Word overlap alone would have passed it.
- The free shipping claim has no matching sentence at all so its coverage is 0.0.
- This lexical approach is a teaching baseline. Real systems swap trace_claim for an NLI model or an LLM judge so that paraphrases like 'you get your money back' are understood.

### 7.3 Best coding practices

- Extract and check individual claims separately not the answer as one vague unit.
- Store the evidence span for every grounded claim so a reviewer can verify the verdict quickly.
- Always check numbers and dates and names exactly because a near match on these is the most dangerous kind of ungrounded claim.
- Treat any ungrounded claim as a serious flag especially in a high stakes domain.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas reports claim level support as its faithfulness metric for RAG pipelines.
- TruLens reports groundedness as one leg of its RAG triad alongside context relevance and answer relevance.
- DeepEval offers a faithfulness metric that runs claim extraction and verification with an LLM judge.
- Natural language inference cross encoders from the sentence-transformers library can label a claim and evidence pair as entailment or neutral or contradiction without an LLM call.

### 8.2 Frameworks

LLM-as-judge frameworks covered earlier are the typical mechanism for tracing claims to supporting evidence at scale.

### 8.3 Tools

Evaluation Datasets covered earlier can include claim-and-context pairs specifically for groundedness testing.

### 8.4 When to use each

Use Groundedness whenever a specific traceable claim matters and the broader Faithfulness check covered earlier for a quicker overall accuracy impression.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An ungrounded claim is a real specific form of hallucination worth catching precisely.
- It traces accuracy at the individual claim level not just an overall impression.

### 9.2 Drawbacks

- Extracting clean distinct claims from free-form text can itself be technically tricky.
- A claim can be technically ungrounded in the retrieved context while still being generally true.

### 9.3 Trade-offs

Groundedness checking trades some extraction complexity for precise claim-level traceability a general faithfulness check cannot provide.

### 9.4 Common mistakes

- Checking overall faithfulness without ever tracing individual claims specifically.
- Assuming a generally true claim must also be grounded in the specific provided context.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice traces claim-level groundedness specifically for any high-stakes RAG application like legal or medical assistance.

### 10.2 Optimization techniques

Design prompts explicitly instructing a model to only make claims it can support from the provided context.

### 10.3 Performance recommendations

Flag and investigate every ungrounded claim especially in a high-stakes domain where hallucination carries real risk.

---

## 11. Real Company Usage

### 11.1 Google Vertex AI check grounding

Google Cloud offers a check grounding API in Vertex AI. You send an answer candidate along with a set of facts and it returns a support score with citations that link each claim to the facts that back it. It is a managed version of the claim tracing taught in this lesson.

### 11.2 Azure AI Content Safety

Microsoft's Azure AI Content Safety service includes groundedness detection. It flags the parts of a response that are not supported by the grounding sources you pass in so an application can block or correct them.

### 11.3 Amazon Bedrock Guardrails

Amazon Bedrock Guardrails has a contextual grounding check. It scores each model response for grounding in the reference source and relevance to the query and blocks responses that fall below the thresholds you configure.

### 11.4 Open source evaluation frameworks

Ragas and TruLens and DeepEval all ship a claim level groundedness or faithfulness metric. Teams commonly run them in CI on a fixed evaluation set before every prompt or model change.

### 11.5 Production architecture

A typical production architecture traces claim-level groundedness for any high-stakes RAG application refusing to surface an ungrounded claim to real users.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a groundedness checking process for a RAG-based feature.

### 12.2 Step-by-step implementation

1. Extract individual checkable claims from a sample generated answer.
2. Trace each claim against the provided context verifying real supporting evidence.
3. Flag any claim that cannot be traced to real supporting context.
4. Describe how you would handle a flagged ungrounded claim in a high-stakes domain.

### 12.3 Production-ready approach

A production-ready approach traces claim-level groundedness continuously flagging and investigating any ungrounded claim especially in a high-stakes domain.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model blending its own general training knowledge with provided context producing a claim that sounds plausible but is not actually grounded.

### 13.2 Debugging techniques

When an ungrounded claim is found review whether the prompt sufficiently instructs the model to rely only on provided context.

### 13.3 Monitoring

Monitor groundedness continuously especially for any high-stakes RAG application.

### 13.4 Logging

Log every claim alongside its groundedness verdict and traced evidence supporting later audit.

### 13.5 Security

Treat a systematic groundedness failure as a real safety concern in any high-stakes domain not just a quality metric.

### 13.6 Cost optimization

Catching an ungrounded claim early prevents the real-world cost of a user acting on unsupported potentially wrong information.

---

## 14. Summary

### 14.1 Key takeaways

- Groundedness traces each specific claim in a generated answer back to real supporting evidence.
- An ungrounded claim is a real specific form of hallucination.
- It directly supports Citation Accuracy and Hallucination Rate both covered next.

### 14.2 Important points to remember

- Check individual claims separately not the answer as one vague unit.
- Design prompts instructing reliance only on provided context.
- The next lesson covers Citation Accuracy checking whether a cited source is actually the correct one used.

### 14.3 Quick revision

Groundedness traces each specific claim in a generated answer back to real supporting evidence catching an ungrounded claim as a precise claim-level form of hallucination. The next lesson covers Citation Accuracy checking whether a cited source is actually the correct one used.

