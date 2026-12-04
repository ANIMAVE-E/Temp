# Hallucination Evaluation

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/hallucination-evaluation

The previous lesson covered benchmark evaluation testing against standardized suites. This lesson covers hallucination evaluation specifically measuring how often a model confidently states information that is actually false.

![A model generating a response checked against known facts or sources rate of false claims measured](../images/hallucination-evaluation/1785870633769-917771381.png)

*This is exactly what hallucination evaluation measures: how often a model's generated claims turn out to be false when checked against known facts or sources.*

---

## 1. Introduction

### 1.1 What is it?

Hallucination evaluation measures how often a model generates confident but false or unsupported statements. You break the model's output into small claims and check each claim against known facts or against the source documents the model was given. The result is usually a rate such as the fraction of claims that are wrong or the fraction of answers that contain at least one wrong claim.

Two kinds of checks matter. A factuality check compares claims with world knowledge such as an encyclopedia or a trusted database. A faithfulness check (also called groundedness) compares claims only with the context the model was given such as retrieved documents in a RAG system or the article it was asked to summarise.

### 1.2 Why does it exist?

Hallucination evaluation exists because language models produce fluent and convincing text that can simply be wrong. A model predicts likely next tokens. It does not look facts up unless you give it a retrieval step. So it can invent a date or a court case or a research paper with the same confident tone it uses for true statements. Fluency metrics such as BLEU or ROUGE from earlier lessons cannot catch this because a false sentence can overlap heavily with a true reference. This failure mode needs its own way to measure and track.

### 1.3 Why should you learn it?

Hallucination is one of the biggest risks when you put a language model in front of users. If you build a support bot for an Indian bank or an assistant that answers questions about GST rules you must be able to say how often it gets facts wrong and whether a new fine-tuned version is better or worse. Knowing how to design this evaluation is a common interview topic for AI engineer roles.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A confident speaker who states incorrect facts with total certainty can mislead an audience more than someone who admits uncertainty. Hallucination evaluation checks whether a model behaves like that overconfident unreliable speaker.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deploying a model for factual tasks like customer support or research assistance needs to know how often it confidently states wrong information. One invented refund rule or one made up legal citation can cause real financial and legal damage. Hallucination evaluation gives the team a number they can track before every release.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Exact match covered in an earlier lesson checks a single defined correct answer. Hallucination evaluation instead checks whether the claims a model makes across any response are actually true.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hallucination | A confidently stated claim by a model that is false or not supported by any source |
| Factuality | Whether a claim is true about the real world |
| Faithfulness or groundedness | Whether a claim is supported by the context the model was given |
| Intrinsic hallucination | Output that contradicts the given source |
| Extrinsic hallucination | Output that adds information the source cannot confirm or deny |
| Claim extraction | Breaking a generated response down into individual atomic factual statements |
| Fact verification | Checking whether an extracted claim is supported or contradicted by trusted information |
| Natural language inference (NLI) | A classification task that labels a premise and hypothesis pair as entailment or contradiction or neutral |

### 3.2 Fundamental principles

Exact match checks a single defined correct answer. Hallucination evaluation instead checks whether the claims made throughout a response are actually true regardless of format. Three principles guide a good setup.

- Score at the claim level. A long answer can be mostly right with one wrong detail. Counting atomic claims shows that detail instead of hiding it.
- Separate false from unverifiable. A claim your reference does not cover is not proven false. Report it separately as coverage so the rate stays honest.
- Decide what the ground truth is. For a RAG bot the ground truth is the retrieved context so you measure faithfulness. For an open domain assistant it is world knowledge so you measure factuality.

![Exact match checking a single defined correct answer compared with hallucination evaluation checking whether claims made are actually true](../images/hallucination-evaluation/1785870635685-898044625.png)

*This comparison is exactly why hallucination evaluation applies to any generated text not just tasks with one specific correct answer.*

### 3.3 Important components

- Claim extraction breaks a response into short checkable statements. This is often done with an LLM prompt or simple sentence splitting.
- Fact verification checks each claim against a reference using a lookup or an NLI model or an LLM acting as a judge.
- The hallucination rate is the fraction of checked claims found to be false. Coverage is the fraction of claims that could be checked at all.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model generates a factual response.
> - Extract individual claims from the response.
> - Verify each claim against known facts or sources.
> - Compute the fraction of claims that are false.

### 4.2 Internal processing

A model generates a response. Claims get extracted from it. Each claim then goes through a verifier and receives one of three labels: supported or contradicted or unverifiable. The rate is computed from these labels.

The verifier can work in three common ways. A lookup compares a structured claim with a database value. An NLI model reads the source text as the premise and the claim as the hypothesis and predicts entailment or contradiction or neutral. An LLM judge is prompted with the source and the claim and asked for a verdict with a reason. A fourth method called SelfCheckGPT needs no reference at all. It samples several answers to the same question and flags claims that the samples disagree on.

![A model generating a factual response claims extracted verified against known facts or sources fraction of false claims computed](../images/hallucination-evaluation/1785870637353-283335600.png)

*This flow is exactly how hallucination evaluation converts a generated response into a measurable rate of factual reliability.*

### 4.3 Data flow

Data flows from a test set of prompts to model responses then to extracted claims then to verifier labels and finally to aggregated scores per model version. Keep every intermediate result so you can inspect why a claim was flagged. The kinds of hallucination you will see most often are listed below.

| Type | Example |
|---|---|
| Fabricated fact or number | Stating that a loan has a 2 percent processing fee when the policy says 1 percent |
| Fabricated citation | Citing a research paper or court judgement that does not exist |
| Contradiction of the source | A summary that says profit rose when the report says it fell |
| Unsupported addition | A RAG answer that adds a detail found nowhere in the retrieved documents |

![Common types of hallucination including fabricated facts or statistics and fabricated citations or sources](../images/hallucination-evaluation/1785870639019-177657306.png)

*This is exactly the kind of failure hallucination evaluation is designed to catch and quantify.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuned model generating factual content has its claims checked against trusted reference sources computing a hallucination rate across test responses used to assess model trustworthiness.

![A fine-tuned model generating factual content claims checked against trusted sources hallucination rate computed used to assess trustworthiness](../images/hallucination-evaluation/1785870640502-88765913.png)

*This end-to-end view is exactly how hallucination evaluation fits into assessing whether a model is safe and reliable to deploy for factual tasks.*

### 5.2 Component interaction

- The next lesson covers safety evaluation testing whether a model avoids harmful outputs.
- This connects directly to RAG covered elsewhere in this course since retrieval can help reduce hallucination by grounding responses in real sources.
- It also connects to benchmark evaluation covered in the previous lesson since some benchmarks specifically test for hallucination.

### 5.3 Scalability considerations

Hallucination evaluation can be labour intensive at scale since verifying claims often needs human review or a reliable automated fact checking system. Most teams run automated verification on every response in the test set and send a random sample plus every disputed case to human reviewers. That sample also tells you how often the automatic verifier itself is wrong.

### 5.4 Where it fits in production

Production teams building factual applications like assistants or research tools track hallucination rate as a core quality and trust metric. It runs offline on a fixed test set before each release. Many teams also run a lightweight groundedness check online on live RAG answers and block or flag answers that are not supported by the retrieved context.

---

## 6. Examples

### 6.1 Beginner example

Take ten claims from a model answer and label each one by hand against a trusted source. If three are contradicted and one cannot be checked the hallucination rate is 3 out of 9 checked claims which is about 33 percent and coverage is 90 percent. The code in section 7 automates exactly this calculation.

### 6.2 Intermediate example

For a RAG bot you can check faithfulness automatically with an NLI model. The retrieved context is the premise and each claim from the answer is the hypothesis. The snippet below uses a public cross encoder NLI model from Hugging Face. It downloads the model on first run.

```python
from transformers import pipeline

nli = pipeline("text-classification", model="cross-encoder/nli-deberta-v3-base")

context = (
    "The Reserve Bank of India was established on 1 April 1935. "
    "Its central office moved from Kolkata to Mumbai in 1937."
)
answer_claims = [
    "The Reserve Bank of India was set up in 1935.",
    "The RBI central office has always been in Delhi.",
    "The RBI governor is appointed for a five year term.",
]

pairs = [{"text": context, "text_pair": claim} for claim in answer_claims]
results = nli(pairs)

for claim, result in zip(answer_claims, results):
    print(f"{result['label']:<13} {result['score']:.2f}  {claim}")

unsupported = [r for r in results if r["label"] != "entailment"]
print(f"Unsupported claim rate: {len(unsupported) / len(results):.0%}")

```

A good model marks the first claim as entailment and the second as contradiction. The third claim is about something the context never mentions so it should come out neutral. That makes it an unsupported claim even though it may be true in the real world. This is the difference between faithfulness and factuality.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a RAG assistant over insurance policy documents keeps a test set of a few hundred real customer questions. Every new model or prompt version is scored for faithfulness against the retrieved policy text. Any increase in the unsupported claim rate blocks the release until someone reviews the flagged answers.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of checking generated claims against a small reference. Each claim is a key and value pair so the check is a simple lookup. The important idea is the three way label: a claim the reference does not cover is counted as unverifiable rather than false.

```python
SUPPORTED = "supported"
CONTRADICTED = "contradicted"
UNVERIFIABLE = "unverifiable"

reference = {
    "eiffel tower city": "Paris",
    "water boiling point at sea level in celsius": "100",
    "eiffel tower completed year": "1889",
}

def verify(claim):
    key, value = claim
    if key not in reference:
        return UNVERIFIABLE
    return SUPPORTED if reference[key] == value else CONTRADICTED

def hallucination_report(claims):
    labels = [verify(c) for c in claims]
    checked = [l for l in labels if l != UNVERIFIABLE]
    false_count = labels.count(CONTRADICTED)
    return {
        "labels": labels,
        "hallucination_rate": false_count / len(checked) if checked else 0.0,
        "coverage": len(checked) / len(claims),
    }

if __name__ == "__main__":
    generated_claims = [
        ("eiffel tower city", "Paris"),
        ("water boiling point at sea level in celsius", "90"),
        ("eiffel tower completed year", "1600"),
        ("eiffel tower architect", "Gustave Eiffel"),
    ]
    report = hallucination_report(generated_claims)
    for claim, label in zip(generated_claims, report["labels"]):
        print(f"{label:<13} {claim[0]} = {claim[1]}")
    print(f"Hallucination rate: {report['hallucination_rate']:.2%}")
    print(f"Coverage: {report['coverage']:.0%}")

```

Running the file prints:

```text
supported     eiffel tower city = Paris
contradicted  water boiling point at sea level in celsius = 90
contradicted  eiffel tower completed year = 1600
unverifiable  eiffel tower architect = Gustave Eiffel
Hallucination rate: 66.67%
Coverage: 75%
```

### 7.2 Code explanation

- verify looks up the claim key in the reference and returns supported or contradicted or unverifiable.
- hallucination_report labels every claim and computes the hallucination rate over checked claims only.
- coverage shows how many claims the reference could check. Here the architect claim is true but the reference does not cover it so it is not counted as a hallucination.
- Two of the three checked claims are wrong so the rate is 66.67 percent. In a real system the lookup is replaced by an NLI model or an LLM judge.

### 7.3 Best coding practices

- Use reliable and current reference sources when verifying claims.
- Report hallucination rate and coverage together so a weak reference does not hide problems.
- Store the claim and the verifier label and the evidence for every check so results can be audited.
- Validate any automatic verifier against a set of human labelled claims before trusting it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FActScore from a 2023 research paper splits long answers into atomic facts and checks each against a knowledge source such as Wikipedia.
- SelfCheckGPT detects hallucination by sampling several answers and measuring how consistent they are. It needs no external reference.
- RAGAS provides a faithfulness metric that checks how many claims in a RAG answer can be inferred from the retrieved context.
- DeepEval includes hallucination and faithfulness metrics that use an LLM as the judge.

### 8.2 Frameworks

Public benchmarks give you ready test sets. TruthfulQA tests whether a model repeats common misconceptions. HaluEval contains generated answers labelled as hallucinated or not. SimpleQA from OpenAI asks short fact seeking questions and grades each answer as correct or incorrect or not attempted. FACTS Grounding from Google DeepMind checks whether long answers stay grounded in a provided document.

### 8.3 Tools

Vectara publishes an open hallucination evaluation model called HHEM and a public leaderboard of summarisation hallucination rates. NLI cross encoders on Hugging Face are a cheap way to run faithfulness checks locally.

### 8.4 When to use each

Use a lookup when your facts are structured such as prices or dates. Use an NLI model for cheap high volume faithfulness checks. Use an LLM judge when claims need reasoning. Use SelfCheckGPT style consistency when you have no reference at all. Use human review to calibrate all of them.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Hallucination evaluation directly measures a critical widely discussed risk in deployed language models.
- It helps teams build genuine trust in their model's factual reliability.

### 9.2 Drawbacks

- Claim extraction and verification can be labor-intensive especially at scale.
- Automated fact-checking tools are themselves imperfect and can miss subtle errors.

### 9.3 Trade-offs

Hallucination evaluation trades evaluation effort and cost for a direct measure of factual trustworthiness. Automatic verifiers are cheap and fast but make their own mistakes. Human review is accurate but slow. Most teams combine both.

### 9.4 Common mistakes

- Relying entirely on automated fact checking without any human spot checking.
- Counting unverifiable claims as false or silently dropping them without reporting coverage.
- Using only short answer benchmarks when the product generates long answers where hallucinations are more common.
- Ignoring hallucination evaluation for applications where factual accuracy genuinely matters.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice combines automated and human review for hallucination evaluation especially for high-stakes applications.

### 10.2 Optimization techniques

Combine hallucination evaluation with RAG covered elsewhere in this course since grounding responses in real sources can meaningfully reduce hallucination.

### 10.3 Performance recommendations

Track hallucination rate over time and across model versions to catch regressions early.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI released the SimpleQA benchmark in 2024 to measure short form factuality. Its model system cards report hallucination rates on SimpleQA and on PersonQA which asks questions about public figures.

### 11.2 Google DeepMind

Google DeepMind released the FACTS Grounding benchmark in 2024 with a public leaderboard on Kaggle. It scores whether long responses are fully supported by a provided document.

### 11.3 Meta

The Llama 2 paper reported TruthfulQA results as part of its evaluation of how often the models produce false answers.

### 11.4 Vectara

Vectara maintains a public hallucination leaderboard that measures how often popular models add unsupported content when summarising documents. It uses its own open HHEM classifier as the judge.

### 11.5 Amazon

Amazon Bedrock Guardrails offers contextual grounding checks that score whether a model answer is grounded in the reference source and relevant to the query.

### 11.6 Microsoft

Azure AI Content Safety offers groundedness detection which flags parts of an answer that are not supported by the provided source documents.

### 11.7 Production architecture

A typical production pipeline for a factual application has an offline test set scored for hallucination before every release and an online groundedness check on live answers. Flagged answers go to a review queue and confirmed failures are added back to the test set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that checks a set of generated claims against a known fact base and computes a hallucination rate.

### 12.2 Step-by-step implementation

1. Implement the claim checking and hallucination rate functions.
2. Test with several sets of true and false generated claims.
3. Compare hallucination rates across different simulated responses.
4. Consider how this would scale to evaluating a real deployed model.

### 12.3 Production-ready approach

A production-ready approach combines automated fact-checking with periodic human review tracking hallucination rate as a core ongoing quality metric.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an unreliable or outdated reference source causing correct claims to be flagged as false or the other way round. Another is a claim extractor that merges two facts into one claim so a half wrong sentence gets a single label.

### 13.2 Debugging techniques

When hallucination rate seems inaccurate review the reference sources used for fact verification for accuracy and currency.

### 13.3 Monitoring

Monitor hallucination rate continuously in production and treat a sudden increase as a serious quality signal. Track it per topic or per document source because a spike often comes from one bad document in the retrieval index.

### 13.4 Logging

Log flagged hallucinations along with their source claims for ongoing review and model improvement.

### 13.5 Security

Treat hallucinated claims that could mislead users as a genuine safety concern not just a quality issue.

### 13.6 Cost optimization

Combining RAG with hallucination evaluation can reduce both the hallucination rate itself and the cost of extensive human fact-checking.

---

## 14. Summary

### 14.1 Key takeaways

- Hallucination evaluation measures how often a model confidently states false information.
- It involves extracting claims from a response and verifying them against known facts.
- It is essential for deploying models in factual high-stakes applications.

### 14.2 Important points to remember

- Combine automated and human review for reliable hallucination assessment.
- Pair hallucination evaluation with RAG to reduce false claims at the source.
- The next lesson covers safety evaluation testing whether a model avoids harmful outputs.

### 14.3 Quick revision

Hallucination evaluation measures how often a model confidently states false information by extracting and verifying claims against known facts essential for trustworthy factual applications. The next lesson covers safety evaluation testing whether a model avoids harmful outputs.

