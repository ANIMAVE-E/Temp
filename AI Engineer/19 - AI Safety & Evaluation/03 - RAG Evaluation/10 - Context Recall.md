# Context Recall

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/context-recall

The previous lesson covered context precision which asks whether the chunks you retrieved are relevant and ranked near the top. This lesson covers context recall. It asks the opposite question: did retrieval bring back everything the answer actually needs?

![Everything needed to answer the question checked against how much was actually retrieved giving context recall](../images/context-recall/1785845406581-502723037.png)

*This is exactly what context recall measures: whether retrieval actually captured everything needed to answer well.*

---

## 1. Introduction

### 1.1 What is it?

Context recall measures what fraction of the information needed for a correct answer is present in the retrieved context. You start from a reference answer written by a person (often called the ground truth). You break that answer into small claims. Then you check each claim against the retrieved chunks. Context recall is the number of claims the chunks can support divided by the total number of claims.

A score of 1.0 means every fact in the reference answer can be found somewhere in the retrieved text. A score of 0.5 means half of the needed facts never reached the model. Notice that the score depends only on the retrieved chunks and the reference answer. The answer your model generated plays no part in it.

### 1.2 Why does it exist?

Retrieval can be precise and still incomplete. A retriever may return three chunks that are all relevant (high precision) while the fourth fact the user needs sits in a chunk ranked 12th that never made it into the top k. Precision cannot see this gap because it only judges what was returned. Recall exists to measure what was left behind.

### 1.3 Why should you learn it?

When a RAG answer is incomplete you need to know whether retrieval or generation is at fault. Context recall answers that question directly. If recall is low the fix is in chunking, embeddings, query rewriting or top k. If recall is high but the answer is still incomplete the fix is in the prompt or the model. Knowing this saves days of tuning the wrong component.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ask a librarian for everything on GST rules for exporters. She brings three books and all three are on topic. But the complete answer needed five sources and two important circulars were never pulled from the shelf. The search was precise but incomplete. Context recall measures exactly this kind of missing coverage.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance support bot answers a question about claim deadlines. Retrieval returns the chunk with the 30 day deadline but misses the chunk that says the deadline is 15 days for vehicle claims. The bot gives a confident but incomplete answer and a customer misses the window. Every retrieved chunk was relevant so precision looks perfect. Only context recall shows that a needed fact was never retrieved.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A language model cannot use information it was never given. Without a recall check a team may keep rewriting prompts or switching models when the real problem is that the needed chunk never reached the prompt. Context recall separates retrieval failures from generation failures.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context recall | Fraction of claims in the reference answer that the retrieved context can support |
| Reference answer (ground truth) | A correct answer written or approved by a person for a test question |
| Claim | One small self contained fact taken from the reference answer |
| Attribution | Deciding whether a claim can be supported using only the retrieved text |
| Reference contexts | The chunk IDs a person marked as needed for a question (used by the non LLM variant) |
| Missing fact | A claim that no retrieved chunk supports |

### 3.2 Fundamental principles

Given a reference answer that needs Facts A B and C the evaluator checks each fact against the retrieved chunks. It finds A and B but not C. Context recall is 2 out of 3 which is about 0.67.

![A ground truth answer requiring Facts A B and C checking which facts were retrieved finding A and B retrieved and C missing](../images/context-recall/1785796866747-258755546.png)

*This comparison against a known ground truth is exactly how context recall gets measured revealing gaps that context precision alone would not catch.*

### 3.3 Important components

- A test question with a reference answer that a person has checked.
- A way to split the reference answer into claims (sentence splitting or an LLM that lists atomic facts).
- The retrieved chunks returned by your pipeline for that question.
- A judge that decides whether each claim is supported by the chunks (an LLM prompt or a simpler matching rule).
- The recall score which is supported claims divided by total claims.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a test question and write or approve its reference answer.
> - Split the reference answer into short claims.
> - Run your retriever for the question and collect the top k chunks.
> - For each claim ask the judge whether the chunks support it.
> - Divide supported claims by total claims to get context recall for that question.
> - Average the score across all test questions to get the system level number.

### 4.2 Internal processing

The formula is simple: context recall equals claims supported by the retrieved context divided by total claims in the reference answer. For example a reference answer about a refund policy has four claims. The retrieved chunks support three of them. Context recall is 3 divided by 4 which is 0.75.

![Context recall calculated from needed facts retrieved total needed facts and recall as retrieved over needed](../images/context-recall/1785796868278-59460171.png)

*This is the basic recall formula familiar from information retrieval applied specifically to whether a RAG system's retrieval step found everything genuinely needed.*

There is also a variant that needs no LLM. Instead of claims a person labels which chunk IDs are needed for each question. Recall is then the number of needed chunk IDs that appear in the retrieved list divided by the number of needed chunk IDs. This is the same idea as Recall@K from earlier in this module. The claim based version is more flexible because the same fact can live in many chunks.

### 4.3 Data flow

Context precision from the previous lesson asks whether the retrieved results are relevant and well ranked. Context recall asks whether retrieval found everything needed. Read them together: high precision with low recall means retrieval is too narrow. Low precision with high recall means it finds the facts but buries them in noise.

![Context precision covered in previous lesson asking are retrieved results relevant and context recall asking did retrieval find everything needed](../images/context-recall/1785796869773-990503274.png)

*This distinction is exactly why both metrics need to be tracked together since a retrieval system can score well on one while scoring poorly on the other.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Low context recall means the answer will be incomplete regardless of generation quality since a language model cannot use information it was never given.

![Low context recall meaning the answer will be incomplete regardless of generation quality](../images/context-recall/1785796871219-12950891.png)

*This is exactly why context recall matters so much: no amount of good prompting or generation quality can compensate for retrieval simply missing needed information.*

### 5.2 Component interaction

- Context recall complements context precision from the previous lesson. Together they describe retrieval quality fully.
- Low recall points to techniques like multi query retrieval, ensemble retrieval, better chunking or a larger top k.
- Hallucination detection in the next lesson often traces back to low recall because a model that lacks a fact may invent one to fill the gap.

### 5.3 Scalability considerations

Measuring context recall needs reference answers for a representative test set. Writing them takes effort, so most teams start with 50 to 200 questions taken from real user logs. With an LLM judge each claim costs one judge call, so a test set of 200 questions with 4 claims each costs about 800 calls per run. Batch the calls and cache verdicts for unchanged chunks to keep runs cheap.

### 5.4 Where it fits in production

Context recall belongs in the offline evaluation pipeline that runs before every retrieval change: a new embedding model, a new chunk size or a new reranker. It needs reference answers, so it is not computed on live traffic. In production you rely on proxies like user feedback, and you add failing live questions to the test set over time.

---

## 6. Examples

### 6.1 Beginner example

Take one question: what is the refund window and how is money returned? The reference answer has two claims. Read the top 3 retrieved chunks by hand. The first chunk mentions the 30 day window. No chunk mentions how money is returned. One out of two claims is supported so context recall is 0.5. Doing this by hand for 10 questions builds intuition before you automate anything.

### 6.2 Intermediate example

Next automate it. The code in section 7 splits the reference answer into sentences, checks each sentence against the joined chunks and prints which claims were found or missed. Run it on the same 10 questions and compare its verdicts with your manual ones. If they disagree often, improve the judge before trusting the numbers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a policy assistant keeps 150 real user questions with reviewed reference answers. Every pull request that changes chunking or embeddings runs the evaluation. One change raised average precision but dropped context recall from 0.86 to 0.71 because smaller chunks split tables across boundaries. The change was rejected before it reached users. The numbers here are illustrative but the workflow is common.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It uses a simple keyword overlap judge so it runs offline without an API key. The judge is a plain function so you can swap in an LLM judge later.

```python
import re

STOPWORDS = {"the", "a", "an", "is", "are", "of", "to", "in", "and", "for", "on", "with", "within", "by", "it", "be", "can", "go"}


def split_claims(reference_answer):
    parts = re.split(r"(?<=[.!?])\s+", reference_answer.strip())
    return [p.strip() for p in parts if p.strip()]


def content_words(text):
    words = re.findall(r"[a-z0-9]+", text.lower())
    return {w for w in words if w not in STOPWORDS}


def keyword_judge(claim, context, threshold=0.6):
    needed = content_words(claim)
    if not needed:
        return False
    overlap = len(needed & content_words(context)) / len(needed)
    return overlap >= threshold


def context_recall(reference_answer, retrieved_chunks, judge=keyword_judge):
    claims = split_claims(reference_answer)
    context = " ".join(retrieved_chunks)
    verdicts = [(claim, judge(claim, context)) for claim in claims]
    score = sum(ok for _, ok in verdicts) / len(claims) if claims else 0.0
    return score, verdicts


reference = (
    "Refunds are allowed within 30 days of delivery. "
    "Refunds go back to the original payment method. "
    "Opened electronics carry a 10 percent restocking fee."
)
retrieved = [
    "Customers may request refunds within 30 days of delivery.",
    "Approved refunds are credited to the original payment method in 5 to 7 days.",
]

score, verdicts = context_recall(reference, retrieved)
for claim, ok in verdicts:
    print("FOUND " if ok else "MISSED", claim)
print(f"Context recall: {score:.2f}")
```

Output:

```text
FOUND  Refunds are allowed within 30 days of delivery.
FOUND  Refunds go back to the original payment method.
MISSED Opened electronics carry a 10 percent restocking fee.
Context recall: 0.67
```

Keyword overlap is fast but brittle. It misses paraphrases such as money is credited back versus refunds go back. For real evaluation replace it with an LLM judge. The snippet below continues the script above and needs an OPENAI_API_KEY. Any chat model works as the judge.

```python
from openai import OpenAI

client = OpenAI()

JUDGE_PROMPT = """You check retrieval coverage for a RAG system.
Context:
{context}

Claim:
{claim}

Can the claim be fully supported using only the context above?
Reply with exactly one word: YES or NO."""


def llm_judge(claim, context, model="gpt-4.1-mini"):
    response = client.responses.create(
        model=model,
        input=JUDGE_PROMPT.format(context=context, claim=claim),
        temperature=0,
    )
    return response.output_text.strip().upper().startswith("YES")


score, verdicts = context_recall(reference, retrieved, judge=llm_judge)
print(f"LLM judged context recall: {score:.2f}")
```

### 7.2 Code explanation

- split_claims turns the reference answer into one claim per sentence. LLM based tools such as Ragas ask a model to list atomic facts instead which handles long sentences better.
- keyword_judge marks a claim as found when at least 60 percent of its content words appear in the retrieved text.
- context_recall joins the chunks, judges every claim and returns both the score and the per claim verdicts so you can see exactly which fact was missed.
- llm_judge sends the claim and context to a model at temperature 0 and expects a single YES or NO word which keeps parsing simple.

### 7.3 Best coding practices

- Keep the per claim verdicts and log them; the score alone does not tell you what to fix.
- Judge each claim against the joined top k chunks, the same text the generator will actually see.
- Fix the judge model and prompt version so scores stay comparable across runs.
- Return 0 or skip questions with an empty reference answer instead of dividing by zero.
- Track context recall alongside context precision for a complete retrieval quality picture.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas provides an LLM based context recall metric that splits the reference into claims, plus a non LLM variant that compares retrieved contexts with reference contexts.
- DeepEval provides a contextual recall metric that works on the same idea using an expected output.
- TruLens focuses on the RAG triad of context relevance, groundedness and answer relevance. It does not compute recall against a reference out of the box but you can add a custom feedback function.

### 8.2 Frameworks

Most RAG evaluation frameworks pair context recall with context precision. Ragas exposes both and computes them together on the same dataset of question, retrieved contexts and reference answer.

### 8.3 Tools

Spreadsheets or a simple labelling tool are enough to build the first reference set. Some teams use an LLM to draft reference answers from source documents and then have a domain expert review each one. Never skip the review because a wrong reference answer gives a wrong recall score.

### 8.4 When to use each

Use the non LLM chunk ID variant when your documents are stable and you can label needed chunks once. Use the claim based LLM variant when chunking changes often, because claims stay valid even when chunk IDs change.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches cases where retrieval misses genuinely needed information even if what it did retrieve was relevant.
- Provides clear diagnostic direction toward retrieval techniques that improve coverage.

### 9.2 Drawbacks

- Requires curated reference answers which adds upfront effort.
- LLM judges can be wrong on partial facts, numbers and negations, so spot check verdicts.
- A long reference answer with extra detail lowers recall even when the retrieved context is good enough for the user's actual need.

### 9.3 Trade-offs

Context recall needs more setup than context precision because it requires reference answers. In return it is the only one of the two that can detect a missing fact. Raising top k usually increases recall but lowers precision and adds tokens, so tune both together.

### 9.4 Common mistakes

- Using a small or unrepresentative test set that gives a misleading score.
- Measuring only context precision and missing coverage gaps entirely.
- Writing reference answers with facts that are not in the knowledge base at all, which caps recall below 1.0 for reasons retrieval cannot fix.
- Comparing scores produced by different judge models or prompts.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to keep a versioned test set of real questions with reviewed reference answers and run context recall with context precision on every retrieval change.

### 10.2 Optimization techniques

When recall is low try these in order: increase top k, add multi query retrieval or ensemble retrieval from the earlier retrieval module, add hybrid keyword search for exact terms like product codes, and revisit chunk size so related facts stay in the same chunk.

### 10.3 Performance recommendations

Refresh the test set every few weeks with real questions that users asked and the system got wrong. Cache judge verdicts keyed by claim and chunk text so unchanged pairs are not re-judged.

---

## 11. Real Company Usage

### 11.1 Ragas

Context recall as a named RAG metric was popularised by the open source Ragas project and its 2023 paper on reference free RAG evaluation. Ragas defines it as the share of reference answer claims that can be attributed to the retrieved context.

### 11.2 DeepEval

DeepEval by Confident AI ships a contextual recall metric that uses an LLM judge to check each sentence of the expected output against the retrieval context.

### 11.3 Amazon Bedrock

Amazon Bedrock offers managed RAG evaluation for knowledge bases. Its retrieval only evaluation reports context relevance and context coverage, where coverage plays the role of context recall.

### 11.4 TruLens and Arize Phoenix

Observability tools such as TruLens and Arize Phoenix focus on retrieval relevance and groundedness. Teams that use them often add a custom recall check against their own reference set.

### 11.5 Search engines

Recall has been a core information retrieval metric for decades in TREC style evaluations where judges mark relevant documents. Context recall applies the same idea to the chunks that feed an LLM.

### 11.6 In house evaluation sets

Teams building internal assistants usually keep their own curated question sets because public benchmarks do not cover company documents. The method is the same whichever cloud or model they use.

### 11.7 Production architecture

A typical production setup stores the test set in version control, runs retrieval for each question, computes context recall and context precision, and fails the build if either drops below an agreed threshold.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a context recall evaluator using a curated ground truth set and measure it across different retrieval configurations.

### 12.2 Step-by-step implementation

1. Curate a small ground truth set of questions with known required facts.
2. Run retrieval for these questions using a simple single-method approach.
3. Measure context recall on these results.
4. Try ensemble or multi-query retrieval both covered in an earlier module and measure whether recall improves.

### 12.3 Production-ready approach

A production ready approach stores the test set with its version, logs per claim verdicts, and compares every new retrieval configuration against the current baseline before shipping.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating against chunk IDs after re-chunking the corpus. The old IDs no longer exist so recall drops to near zero even though retrieval is fine. Use claim based recall or relabel after every re-chunk.

### 13.2 Debugging techniques

If answers seem incomplete, check context recall first. If the missing claim is in the knowledge base but not retrieved, inspect its rank with a larger top k. If it sits at rank 15, raise k or add reranking. If it never appears, look at chunking and the embedding model.

### 13.3 Monitoring

Track average context recall per run and per question category. A drop in one category such as pricing questions usually points to a specific document or chunking change.

### 13.4 Logging

Log which specific ground truth facts were missed for each evaluated question making it easier to debug coverage gaps.

### 13.5 Security

Reference answers often come from real user questions. Remove personal details such as names, phone numbers and account IDs before adding them to the test set, and send them only to judge models your data policy allows.

### 13.6 Cost optimization

Use a small cheap model as the judge, cache verdicts, and run the full test set only on retrieval changes. Run a smaller sample on routine builds.

---

## 14. Summary

### 14.1 Key takeaways

- Context recall is the share of reference answer claims that the retrieved context supports.
- It complements context precision from the previous lesson for a complete retrieval picture.
- Low recall limits answer completeness whatever the model or prompt.
- Claim based recall needs an LLM judge; the chunk ID variant needs labelled reference chunks.

### 14.2 Important points to remember

- Curate and review a representative reference set.
- Log which claims were missed, not just the score.
- Track context recall alongside context precision, not as a replacement.
- The next lesson covers hallucination detection which catches fabricated information in answers.

### 14.3 Quick revision

Context recall measures what fraction of the needed facts reached the model through retrieval. It needs a reference answer, a claim splitter and a judge. Pair it with context precision to tell whether retrieval is too narrow or too noisy. The next lesson covers hallucination detection and how to catch fabricated information in a RAG system's answers.

