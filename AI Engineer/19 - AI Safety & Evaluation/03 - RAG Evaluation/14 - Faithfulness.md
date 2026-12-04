# Faithfulness

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/faithfulness

The previous lesson covered automated evaluation where code or a judge model scores outputs at scale. This lesson covers faithfulness. It is one of the most important things such a judge checks in a RAG application: is every claim in the answer actually supported by the context the model was given?

![A generated answer checked against the retrieved context confirming every claim is actually supported](../images/faithfulness/1785845401829-482470920.png)

*This is exactly what faithfulness measures: whether a generated answer actually stays true to its retrieved context.*

---

## 1. Introduction

### 1.1 What is it?

Faithfulness measures whether every claim in a generated answer is supported by the context that was passed to the model. The context is usually the passages retrieved for a RAG prompt. A claim that is invented or that goes beyond the context lowers the score.

### 1.2 Why does it exist?

A RAG application promises that its answers come from your documents and not from the model's memory. Faithfulness exists to check whether that promise is being kept. It is the metric that tells you whether the grounding instruction in your prompt is actually working.

### 1.3 Why should you learn it?

Faithfulness directly measures the grounding rule you wrote in the RAG Prompting module (answer only from the context and say so when the context is not enough). Most RAG evaluation libraries report it as a core metric so you will see it in almost every evaluation dashboard.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Fact-checking a news article by verifying that every claim in it actually traces back to a cited source is exactly the kind of check faithfulness performs for a RAG system's generated answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system's answer sounds confident and well-written but some of its specific claims are not actually supported by the retrieved context. Faithfulness solves this by explicitly measuring how many claims trace back to real retrieved content.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without measuring faithfulness explicitly a RAG system could produce confident-sounding but ungrounded answers without anyone noticing until a user is misled.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Faithfulness | A measure of whether an answer's claims are supported by its retrieved context |
| Claim | A single factual statement made within a generated answer |
| Unfaithful claim | A claim not supported by the retrieved context often a sign of hallucination |

### 3.2 Fundamental principles

Each claim in a generated answer gets checked against the context. If the context supports it the claim counts as faithful. If not it counts as unfaithful. Note that faithfulness is not the same as correctness. If the retrieved context itself is outdated an answer can be perfectly faithful and still wrong. Faithfulness only asks whether the answer stayed inside the context.

![A generated answer having each claim checked against context being a faithful claim if supported and unfaithful claim if not supported](../images/faithfulness/1785796603912-838088323.png)

*This claim-by-claim checking is exactly how faithfulness gets measured breaking an answer down into verifiable pieces rather than judging it as a whole.*

### 3.3 Important components

- The generated answer broken down into short standalone factual claims.
- The context that was sent to the model (usually the retrieved passages) used as the only source of truth.
- A judge that checks each claim against this context. In practice this is a capable language model with a strict prompt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break the generated answer down into individual factual claims.
> - For each claim check whether it is supported by the retrieved context.
> - Count how many claims are supported versus unsupported.
> - Calculate a faithfulness score based on this ratio.

### 4.2 Internal processing

Answer claims can be directly supported by context a reasonable inference from context or not found in context at all.

![Answer claims being directly supported by context a reasonable inference from context or not found in context at all](../images/faithfulness/1785796605587-739454954.png)

*These three categories capture the nuance in faithfulness checking since reasonable inference is often treated differently from a claim with zero grounding.*

### 4.3 Data flow

Counting supported claims produces a faithfulness score calculated as supported claims divided by total claims. For example an answer with four claims where three are found in the context scores 3 / 4 = 0.75. The score runs from 0 (nothing grounded) to 1 (everything grounded).

![Counting supported claims producing a faithfulness score calculated as supported over total claims](../images/faithfulness/1785796607008-826822009.png)

*This simple ratio is exactly how faithfulness gets turned into a single comparable number for tracking over time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The grounding rule you put in a RAG prompt (answer only from the provided context) is exactly what faithfulness measures compliance with. The metric checks whether that rule was actually followed for each answer.

![The system prompt grounding rule covered in an earlier module having faithfulness measure whether it was followed](../images/faithfulness/1785796609105-320426254.png)

*This direct connection shows exactly why faithfulness is such an important metric verifying one of the most fundamental instructions given to a RAG system.*

### 5.2 Component interaction

- Faithfulness measures compliance with the grounding rule taught in the RAG Prompting module.
- It uses the exact context string that was sent to the model as its source of truth. Always log that context so the judge sees what the model saw.
- Relevance covered in the next lesson measures a different question: does the answer actually address what the user asked?

### 5.3 Scalability considerations

Faithfulness checking especially with a language model based verifier adds compute cost per evaluated answer a cost worth budgeting for regular evaluation runs.

### 5.4 Where it fits in production

Faithfulness fits into every production RAG system's evaluation pipeline as one of the most important metrics for catching ungrounded hallucinated answers.

---

## 6. Examples

### 6.1 Beginner example

Take the context "Refunds are processed within 5 business days. Shipping is free on orders above 499 rupees." and the answer "Refunds take 5 business days. Shipping is free on every order." Split the answer into two claims. The first is supported. The second says every order while the context says only orders above 499 rupees. So the second claim is unfaithful and the score is 1 / 2 = 0.5.

### 6.2 Intermediate example

Build an automated scorer where a judge model splits the answer into claims and labels each one. Section 7 shows a small offline version you can run right now and then the same idea with a real judge model through the OpenAI SDK.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support bot that answers from a policy knowledge base logs every question with its retrieved context and answer. A nightly job samples a few hundred of these and scores faithfulness with a judge model. When the average drops after a policy document is re-chunked the team looks at the unsupported claims and finds the chunker split a table across two chunks. The fix goes into the ingestion step and not into the prompt.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example you can run without any API key. It splits an answer into sentences and uses a simple keyword judge. The keyword judge is only a stand-in so you can see the scoring logic. A real system swaps it for a judge model as shown next.

```python
import re

STOP = {"the", "a", "an", "is", "are", "was", "of", "to", "in", "on", "and", "for", "it", "within", "your", "you", "can", "be"}


def split_claims(answer):
    parts = re.split(r"(?<=[.!?])\s+", answer.strip())
    return [p for p in parts if p]


def keyword_judge(claim, context):
    claim_words = {w for w in re.findall(r"[a-z0-9]+", claim.lower()) if w not in STOP}
    context_words = set(re.findall(r"[a-z0-9]+", context.lower()))
    return "supported" if claim_words and claim_words <= context_words else "unsupported"


def faithfulness(answer, context, judge=keyword_judge):
    claims = split_claims(answer)
    if not claims:
        return None, []
    verdicts = [{"claim": c, "verdict": judge(c, context)} for c in claims]
    supported = sum(v["verdict"] == "supported" for v in verdicts)
    return supported / len(claims), verdicts


context = (
    "Refunds are processed within 5 business days. "
    "Items can be returned within 30 days of delivery. "
    "Shipping is free on orders above 499 rupees."
)

grounded = "Refunds are processed within 5 business days. Items can be returned within 30 days."
mixed = "Refunds are processed within 5 business days. Shipping is free on all orders. Refunds go to UPI only."

for name, answer in [("grounded", grounded), ("mixed", mixed)]:
    score, verdicts = faithfulness(answer, context)
    print(f"{name}: {score:.2f}")
    for v in verdicts:
        print(f"  {v['verdict']:<12} {v['claim']}")
```

Running this prints:

```text
grounded: 1.00
  supported    Refunds are processed within 5 business days.
  supported    Items can be returned within 30 days.
mixed: 0.33
  supported    Refunds are processed within 5 business days.
  unsupported  Shipping is free on all orders.
  unsupported  Refunds go to UPI only.
```

Now the same scorer with a real judge model. This needs an OpenAI API key. Any capable model works. Temperature 0 and JSON mode keep the verdicts stable and easy to parse.

```python
import json

from openai import OpenAI

client = OpenAI()


def build_judge_prompt(answer, context):
    return f"""You check whether an answer is supported by a context.
Split the answer into short standalone factual claims.
Mark a claim "supported" only if the context states it or clearly implies it.
Otherwise mark it "unsupported". Do not use outside knowledge.
Reply with JSON only in this shape:
{{"claims": [{{"claim": "...", "verdict": "supported", "reason": "..."}}]}}

Context:
{context}

Answer:
{answer}"""


def llm_faithfulness(answer, context, model="gpt-4.1-mini"):
    response = client.chat.completions.create(
        model=model,
        temperature=0,
        response_format={"type": "json_object"},
        messages=[{"role": "user", "content": build_judge_prompt(answer, context)}],
    )
    claims = json.loads(response.choices[0].message.content).get("claims", [])
    if not claims:
        return None, []
    supported = sum(c.get("verdict") == "supported" for c in claims)
    return supported / len(claims), claims


if __name__ == "__main__":
    context = "Refunds are processed within 5 business days. Shipping is free on orders above 499 rupees."
    answer = "Refunds take 5 business days. Shipping is free on every order."
    score, claims = llm_faithfulness(answer, context)
    print(score)
    for c in claims:
        print(c["verdict"], "|", c["claim"])
```

### 7.2 Code explanation

- split_claims breaks the answer into sentences. Judge models do this better because one sentence can hold two claims.
- keyword_judge marks a claim supported only if all its content words appear in the context. It cannot understand meaning or negation so it is only for learning.
- faithfulness returns the score and the claim level verdicts. It returns None when there are no claims (for example "I do not know") because 0 would wrongly punish an honest refusal.
- llm_faithfulness asks the judge for claim level verdicts with a reason. The reasons are what you read when debugging a low score.

### 7.3 Best coding practices

- Use a capable judge model and tell it not to use outside knowledge. Otherwise it marks true but ungrounded claims as supported.
- Keep the claim level verdicts and reasons and not just the final number.
- Check the judge against a few dozen answers labelled by a person before trusting its scores.
- Track faithfulness over time and after every change to retrieval chunking or the prompt.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAGAS provides a Faithfulness metric that does exactly this claim split and verification with a judge model.
- DeepEval has a FaithfulnessMetric that plugs into pytest style test runs.
- TruLens calls the same idea groundedness and uses it in its RAG triad together with context relevance and answer relevance.

### 8.2 Frameworks

Most RAG evaluation frameworks include faithfulness as one of their core standard metrics.

### 8.3 Tools

Automated evaluation pipelines can run faithfulness checks continuously across a growing set of test questions.

### 8.4 When to use each

Measure faithfulness for every production RAG system since it directly captures the risk of hallucinated ungrounded answers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly measures whether a RAG system is actually grounding its answers in retrieved content.
- Provides a concrete trackable score for monitoring answer quality over time.

### 9.2 Drawbacks

- The verification step itself relies on a language model that can occasionally misjudge claim support.
- Adds compute cost for every evaluated answer.

### 9.3 Trade-offs

Faithfulness checking adds evaluation cost but provides essential visibility into whether a RAG system is producing grounded trustworthy answers.

### 9.4 Common mistakes

- Not distinguishing between reasonable inference and completely unsupported claims when scoring.
- Never tracking faithfulness over time missing gradual regressions in grounding quality.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice measures faithfulness regularly as part of a broader evaluation suite not as a one-time check.

### 10.2 Optimization techniques

Start with an established library such as RAGAS or DeepEval instead of writing your own judge prompt from scratch. Their prompts have been tested on many cases. Customise only when your domain needs it.

### 10.3 Performance recommendations

Track faithfulness scores over time treating any regression as a signal to investigate retrieval or prompting changes.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud offers a check grounding API in Vertex AI that scores how well a piece of text is supported by a set of facts you pass in. Its Gen AI evaluation service also includes a groundedness metric.

### 11.2 OpenAI

OpenAI publishes the open source evals framework and an Evals API where you can write model graded checks. A faithfulness check is a common example of such a grader.

### 11.3 Amazon

Amazon Bedrock Guardrails include a contextual grounding check. It scores whether a response is grounded in the source you supply and blocks responses that fall below a threshold you set.

### 11.4 Microsoft

The azure-ai-evaluation SDK in Azure AI Foundry ships a GroundednessEvaluator. Azure AI Content Safety also offers groundedness detection for answers checked against source documents.

### 11.5 Production architecture

A typical production RAG system measures faithfulness continuously as part of its evaluation pipeline treating it as a key quality and trust metric.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a faithfulness evaluation pipeline and test it on both well-grounded and intentionally ungrounded answers.

### 12.2 Step-by-step implementation

1. Generate a set of answers using retrieved context some deliberately including unsupported claims.
2. Implement a faithfulness scoring function using a language model.
3. Run the scorer across all test answers.
4. Verify the scorer correctly identifies the unfaithful answers with lower scores.

### 12.3 Production-ready approach

A production-ready approach tracks faithfulness continuously across production traffic alerting when scores drop below an acceptable threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not distinguishing reasonable inference from completely unsupported claims producing an overly harsh or overly lenient faithfulness score.

### 13.2 Debugging techniques

If faithfulness scores seem consistently low review a sample of flagged claims manually to confirm the scorer is judging fairly.

### 13.3 Monitoring

Monitor faithfulness scores continuously in production treating drops as an early warning for grounding or retrieval issues.

### 13.4 Logging

Log individual claim-level faithfulness judgments making it easier to debug specific unfaithful answers.

### 13.5 Security

Faithfulness checking itself should not expose sensitive context content beyond what the evaluation process genuinely needs.

### 13.6 Cost optimization

Sample faithfulness checks across a representative subset of production traffic rather than checking every single response balancing cost and coverage.

---

## 14. Summary

### 14.1 Key takeaways

- Faithfulness measures whether an answer's claims are supported by the context given to the model.
- It directly measures compliance with the grounding rule from the RAG Prompting module.
- It is calculated as supported claims divided by total claims.

### 14.2 Important points to remember

- Use an established evaluation library rather than building faithfulness checking from scratch.
- A faithful answer can still be wrong if the context is wrong. Faithfulness only checks grounding.
- The next lesson covers relevance: whether an answer actually addresses the question that was asked.

### 14.3 Quick revision

Faithfulness measures whether every claim in a generated answer is supported by the context the model was given. It shows whether a RAG application honours its grounding rule. The next lesson covers relevance which asks a related but different question: does the answer actually address what was asked?

