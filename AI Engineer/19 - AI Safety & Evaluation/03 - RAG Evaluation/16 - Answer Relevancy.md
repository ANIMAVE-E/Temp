# Answer Relevancy

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/answer-relevancy

The previous lesson covered faithfulness whether an answer is actually supported by context. This lesson covers answer relevancy a related but distinct measure of whether an answer actually addresses the question that was asked.

![A user's question with the generated answer checked for relevance confirming it actually addresses what was asked](../images/answer-relevancy/1785845403380-147552857.png)

*This is exactly what answer relevancy measures: whether the generated answer actually addresses the question that was asked.*

---

## 1. Introduction

### 1.1 What is it?

Answer relevancy measures how directly a generated answer addresses the question that was asked. It does not check whether the answer is true or grounded. A wrong answer can still be highly relevant and a correct answer can wander off topic. It also penalises answers that are incomplete or padded with extra material and answers that dodge the question.

### 1.2 Why does it exist?

Answer relevancy exists because an answer can be perfectly faithful to its context yet still fail to actually answer the question wandering off-topic or including irrelevant tangents.

### 1.3 Why should you learn it?

Answer relevancy captures a dimension of answer quality that faithfulness covered in the previous lesson does not making both metrics necessary together.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking someone what time the store closes and getting an accurate but long history of the store instead of a direct time is technically true information but does not actually answer the question. Answer relevancy measures exactly this kind of mismatch.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system's answer is completely accurate and well-grounded but it wanders into tangential details instead of directly addressing the user's actual question. Answer relevancy solves this by explicitly measuring how directly the answer addresses the question.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without measuring answer relevancy separately from faithfulness a system could produce perfectly grounded but unhelpfully off-topic answers without this problem being caught.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Answer relevancy | A measure of how directly an answer addresses the question asked |
| On-topic answer | An answer that directly addresses what was actually asked |
| Tangential content | Answer content that is accurate but not actually relevant to the question |

### 3.2 Fundamental principles

Answer quality spans faithful and relevant being grounded and on-topic faithful but irrelevant being grounded but off-topic and relevant but unfaithful being on-topic but ungrounded.

![Answer quality spanning faithful and relevant grounded and on-topic faithful but irrelevant grounded but off-topic and relevant but unfaithful on-topic but ungrounded](../images/answer-relevancy/1785796693838-225567117.png)

*This full picture shows exactly why faithfulness and answer relevancy need to be measured as two separate complementary dimensions of quality.*

### 3.3 Important components

- The original question defining what the answer should address.
- The generated answer evaluated for how directly it addresses this question.
- A comparison mechanism judging alignment between question and answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the generated answer for a given question.
> - Ask an LLM to write a few questions this answer would be a good fit for. RAGAS uses three by default.
> - Ask the same LLM whether the answer is noncommittal such as I don't know or it depends.
> - Embed the original question and each generated question and compute cosine similarity.
> - Average the similarities. If the answer is noncommittal the score becomes zero.

### 4.2 Internal processing

A generated answer produces reverse engineered questions that this answer would fit. These are compared with the original question to give a relevancy score. If the answer is focused the generated questions look like the original. If it drifts the generated questions drift too.

![A generated answer having questions generated that this answer would fit compared to original question producing relevancy score](../images/answer-relevancy/1785796695307-764322793.png)

*This reverse-question technique is a clever common way to measure relevancy: a truly relevant answer should reverse-engineer back to something close to the original question.*

As a formula the score is the average of N cosine similarities. Each one compares the embedding of the original question with the embedding of one generated question. Scores usually fall between 0 and 1. Because they come from embeddings they are best used to compare versions of your own system rather than as an absolute grade.

### 4.3 Data flow

Faithfulness covered in the previous lesson and answer relevancy are both needed together for true complete answer quality.

![Faithfulness covered in the previous lesson and answer relevancy both being needed for true answer quality](../images/answer-relevancy/1785796697093-21589041.png)

*This complementary relationship is exactly why production RAG systems track both metrics together rather than relying on just one.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When an answer includes unnecessary tangential information it results in a lower relevancy score even if every piece of that information happens to be accurate.

![An answer including unnecessary tangential information resulting in lower relevancy score](../images/answer-relevancy/1785796698703-664313248.png)

*This penalty for tangential content is exactly what encourages a RAG system to produce focused directly useful answers rather than padded wandering ones.*

### 5.2 Component interaction

- Answer relevancy complements faithfulness covered in the previous lesson together forming a fuller picture of answer quality.
- It relates to the citation prompting and structured output techniques covered in an earlier module that help keep answers focused.
- Context precision covered in the next lesson measures a related but distinct property of the retrieved results themselves.

### 5.3 Scalability considerations

Each evaluated answer needs one LLM call to generate questions plus embedding calls for the question and the generated questions. For a test set of 500 questions that is 500 LLM calls per run. Use a small cheap model as the generator and cache results for answers that did not change between runs.

### 5.4 Where it fits in production

Answer relevancy fits into every production RAG system's evaluation pipeline alongside faithfulness together capturing overall answer quality.

---

## 6. Examples

### 6.1 Beginner example

Question: What time does the store close on weekdays? Judge these three answers by hand before using any metric.

| Answer | Relevant? | Why |
|---|---|---|
| The store closes at 9 PM on weekdays. | Yes | Directly answers the question |
| The store opened in 1998 and moved to MG Road in 2010. | No | True perhaps but about history not closing time |
| It depends on many factors. | No | Noncommittal and gives no time |

### 6.2 Intermediate example

Section 7 builds the scorer. The first block computes the score with TF-IDF so it runs anywhere. The second block shows how to get the reverse questions and embeddings from a real model. Together they reproduce the RAGAS approach in a few lines.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> RAGAS reports this metric as response relevancy (older versions called it answer_relevancy) using the reverse question method. DeepEval takes a different route. Its AnswerRelevancyMetric splits the answer into statements and counts the share of statements relevant to the input. TruLens uses an LLM judge for answer relevance as one leg of its RAG triad with context relevance and groundedness.

---

## 7. Code Implementation

### 7.1 Complete implementation

This first block runs as is. The reverse questions are written out so you can see the scoring step on its own. TF-IDF stands in for an embedding model. With real embeddings the numbers are higher overall but the ordering is the same.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

question = "What time does the store close on weekdays?"

cases = {
    "direct answer": {
        "generated": [
            "What time does the store close on weekdays?",
            "When does the store close?",
            "What are the weekday closing hours of the store?",
        ],
        "noncommittal": False,
    },
    "history tangent": {
        "generated": [
            "When was the store founded?",
            "Who started the store?",
            "How did the store grow over the years?",
        ],
        "noncommittal": False,
    },
    "evasive answer": {"generated": [], "noncommittal": True},
}

corpus = [question] + [q for c in cases.values() for q in c["generated"]]
vectorizer = TfidfVectorizer().fit(corpus)


def answer_relevancy(question, generated_questions, noncommittal):
    if noncommittal or not generated_questions:
        return 0.0
    q = vectorizer.transform([question])
    g = vectorizer.transform(generated_questions)
    return float(cosine_similarity(q, g).mean())


for name, case in cases.items():
    score = answer_relevancy(question, case["generated"], case["noncommittal"])
    print(f"{name:<16} {score:.2f}")
```

Running it prints:

```text
direct answer    0.56
history tangent  0.11
evasive answer   0.00
```

The second block fills in the parts that need a model. It uses the OpenAI SDK and needs an OPENAI_API_KEY. reverse_questions returns the questions and the noncommittal flag in one structured response and embed returns one vector per text.

```python
from openai import OpenAI
from pydantic import BaseModel


class ReverseQuestions(BaseModel):
    questions: list[str]
    noncommittal: bool


client = OpenAI()


def reverse_questions(answer, n=3):
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=(
            f"Write {n} different questions that this answer would be a good response to. "
            "Set noncommittal to true if the answer is evasive or vague "
            "such as I don't know or it depends."
        ),
        input=answer,
        text_format=ReverseQuestions,
    )
    return response.output_parsed


def embed(texts):
    result = client.embeddings.create(model="text-embedding-3-small", input=texts)
    return [item.embedding for item in result.data]
```

### 7.2 Code explanation

- Each case lists the questions an LLM would generate from that answer. The direct answer produces questions close to the original. The history tangent produces questions about founding.
- answer_relevancy returns 0 for noncommittal answers before doing any similarity work. That matches the RAGAS rule.
- cosine_similarity(q, g).mean() averages the similarity of the original question with every generated question.
- In the LLM block the pydantic model makes the generator return both the questions and the noncommittal flag in a single call.

### 7.3 Best coding practices

- Generate multiple reverse questions rather than just one producing a more robust relevancy estimate.
- Track answer relevancy alongside faithfulness since both together capture true answer quality.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAGAS provides response relevancy using reverse generated questions and embeddings.
- DeepEval provides AnswerRelevancyMetric based on statement level LLM judgments.
- TruLens provides answer relevance as part of its RAG triad.
- Azure AI Evaluation SDK provides a RelevanceEvaluator that uses an LLM judge.

### 8.2 Frameworks

Most RAG evaluation frameworks pair answer relevancy directly with faithfulness as complementary standard metrics.

### 8.3 Tools

Automated evaluation pipelines can measure answer relevancy continuously alongside faithfulness across a growing test set.

### 8.4 When to use each

Measure answer relevancy alongside faithfulness for every production RAG system since neither metric alone captures complete answer quality.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches off-topic or tangential answers that faithfulness alone would miss.
- Encourages focused directly useful responses rather than padded wandering ones.

### 9.2 Drawbacks

- The reverse-question technique itself relies on a language model adding some noise to the measurement.
- Adds compute cost on top of faithfulness checking covered in the previous lesson.

### 9.3 Trade-offs

Answer relevancy adds evaluation cost but captures a genuinely important dimension of quality that faithfulness alone cannot measure.

### 9.4 Common mistakes

- Measuring only faithfulness while ignoring answer relevancy missing off-topic but well-grounded answers.
- Generating too few reverse questions producing a noisy unreliable relevancy estimate.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice measures answer relevancy and faithfulness together as complementary standard evaluation metrics.

### 10.2 Optimization techniques

Generate multiple reverse questions per evaluated answer producing a more stable reliable relevancy estimate.

### 10.3 Performance recommendations

Track answer relevancy over time alongside faithfulness watching for regressions in either metric after pipeline changes.

---

## 11. Real Company Usage

### 11.1 RAGAS

The open source RAGAS library introduced the reverse question method for answer relevancy in its 2023 paper and it is now one of the most used RAG metrics.

### 11.2 Microsoft

Microsoft's azure-ai-evaluation package ships RelevanceEvaluator and GroundednessEvaluator so teams can score relevance and grounding of RAG answers in Azure AI Foundry.

### 11.3 Confident AI (DeepEval)

The open source DeepEval framework from Confident AI ships AnswerRelevancyMetric and lets teams run it like a unit test with pytest in CI.

### 11.4 Production architecture

A typical setup keeps a fixed test set of questions. Every pipeline change runs the set and computes answer relevancy and faithfulness and the context metrics. Releases are blocked if any metric drops past a set threshold.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an answer relevancy scorer and test it on both directly relevant and intentionally off-topic answers.

### 12.2 Step-by-step implementation

1. Generate a set of answers for test questions some deliberately including off-topic tangents.
2. Implement an answer relevancy scorer using the reverse-question technique.
3. Run the scorer across all test answers.
4. Verify the scorer correctly assigns lower scores to the off-topic answers.

### 12.3 Production-ready approach

A production-ready approach tracks answer relevancy continuously alongside faithfulness alerting when either metric drops below an acceptable threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is generating too few reverse questions producing a noisy relevancy estimate that does not reliably reflect true answer quality.

### 13.2 Debugging techniques

If relevancy scores seem inconsistent increase the number of generated reverse questions and check whether the estimate stabilizes.

### 13.3 Monitoring

Monitor answer relevancy scores continuously in production treating drops as a signal that answers may be drifting off-topic.

### 13.4 Logging

Log the generated reverse questions alongside their similarity scores making it easier to debug relevancy judgments.

### 13.5 Security

Ensure relevancy checking does not expose sensitive question or answer content beyond what evaluation genuinely requires.

### 13.6 Cost optimization

Sample relevancy checks across a representative subset of production traffic rather than checking every single response.

---

## 14. Summary

### 14.1 Key takeaways

- Answer relevancy measures how directly an answer addresses the question asked.
- It complements faithfulness covered in the previous lesson capturing a distinct dimension of quality.
- The reverse-question technique is a common effective way to measure it.

### 14.2 Important points to remember

- Measure answer relevancy alongside faithfulness not as a replacement for it.
- Generate multiple reverse questions for a more stable estimate.
- The next lesson covers context precision whether retrieved results are actually useful.

### 14.3 Quick revision

Answer relevancy measures how directly a generated answer addresses the question asked complementing faithfulness to form a fuller picture of answer quality. The next lesson covers context precision exploring a related question of whether the retrieved results themselves are actually useful.

