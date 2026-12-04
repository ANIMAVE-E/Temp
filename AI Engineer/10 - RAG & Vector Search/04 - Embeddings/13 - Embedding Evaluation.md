# Embedding Evaluation

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embedding-evaluation

The previous lesson covered embedding optimization: changing chunking model dimension and precision to improve quality speed or cost. Every one of those changes needs proof that it helped. This lesson covers embedding evaluation the process of objectively measuring how well an embedding setup finds the right documents.

![Known similar and dissimilar pairs used to measure how well embeddings capture that similarity](../images/embedding-evaluation/1785844776715-950725050.png)

*This is exactly what embedding evaluation does: it checks whether embeddings actually reflect real similarity between examples.*

---

## 1. Introduction

### 1.1 What is it?

Embedding evaluation measures how well an embedding model and its settings perform at retrieval. You take a fixed set of test queries where you already know which documents are correct. You run retrieval for each query and score how high the correct documents appear using metrics such as Recall@K MRR and nDCG. The result is a number you can compare across models chunk sizes or dimension settings.

### 1.2 Why does it exist?

Embedding evaluation exists because retrieval quality cannot be judged by eye. A model can look fine on five hand picked queries and still fail on Hinglish questions typos or domain words. Public benchmarks also do not match your data. A model that ranks high on the MTEB leaderboard may do worse on Indian banking FAQs than a smaller model. Only measurement on your own queries tells you which choice is better.

### 1.3 Why should you learn it?

Every RAG system and semantic search feature depends on retrieval. If the right chunk is not retrieved the LLM cannot give the right answer no matter how good the prompt is. Being able to build an evaluation set and compute retrieval metrics lets you choose models with evidence and catch regressions before users do.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student's understanding gets tested with real exam questions not just assumed based on how much they studied. Embedding evaluation tests a model this same way using real known-answer questions rather than assuming quality.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team switched from a 1536 dimension model to a cheaper 512 dimension setting to cut costs. Support agents said search felt worse but nobody could say how much. With a 200 query evaluation set the team measured Recall@5 before and after the change. That turned an argument into a number they could act on.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without embedding evaluation teams choose and tune embedding models on guesswork. With it every change from a new model to a new chunk size gets a before and after score on the same queries.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Evaluation set | A fixed list of test queries each paired with the ids of documents known to be relevant |
| Relevance judgement | The label saying which documents are correct for a query. Usually written by people who know the domain |
| Recall@K | Share of a query's relevant documents found in the top K results averaged over all queries |
| MRR | Mean Reciprocal Rank: the average of 1 divided by the position of the first relevant result |
| nDCG@K | A score that rewards relevant documents more when they appear higher in the top K. 1.0 is a perfect ordering |
| Benchmark | A standard public evaluation set such as MTEB or BEIR used to compare models fairly |

### 3.2 Fundamental principles

A set of known query to document relevance pairs is used to run retrieval with the embedding model. The retrieved results are compared against the known answers to produce a quality score. Three rules keep the comparison fair: the evaluation set stays fixed the corpus stays fixed and only one thing changes between runs.

![A set of known query-document relevance pairs running retrieval using the embedding model comparing results against known answers producing a quality score](../images/embedding-evaluation/1785788472273-191894459.png)

*This comparison against known correct answers is exactly what makes embedding evaluation objective rather than a matter of guesswork.*

### 3.3 Important components

- An evaluation set of queries with known relevant document ids. Fifty to a few hundred real user queries is a practical start.
- A corpus of documents or chunks to search through which must be the same for every model tested.
- The embedding model and settings being tested.
- Retrieval metrics such as Recall@K MRR and nDCG that turn the ranked results into comparable scores.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Assemble a set of queries paired with known correct or relevant documents.
> - Run retrieval using the embedding model being evaluated on each query.
> - Compare the retrieved results against the known correct answers.
> - Compute a quality score summarizing overall performance across the evaluation set.

### 4.2 Internal processing

For each query the system embeds the query compares it with every document vector and sorts documents by score. Metrics then look at where the relevant documents landed. Recall@K checks whether they appear in the top K. MRR looks at the rank of the first relevant document so a correct answer at position 1 scores 1 and at position 2 scores 0.5. nDCG gives more credit to relevant documents near the top using a logarithmic discount. You met these metrics in the Evaluation Metrics module of Statistics and Probability. The AI Safety and Evaluation part of the course goes deeper into retrieval evaluation for full RAG systems.

![Evaluation metrics including precision at K recall at K and MRR all covered in more depth in a later module](../images/embedding-evaluation/1785788474354-365386070.png)

*These specific metrics previewed here provide the concrete tools that make embedding evaluation precise and comparable across models.*

### 4.3 Data flow

An evaluation set flows through the embedding model being tested. The ranked results flow into the metric calculation which produces one score per query and an average across all queries. Keep the per query scores too because they show exactly which questions the model gets wrong.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A new or fine-tuned embedding model that passes evaluation is safe to deploy while one that fails evaluation needs further work before it should be used in production.

![A new or fine-tuned embedding model passing evaluation being safe to deploy and failing evaluation needing further work](../images/embedding-evaluation/1785788475930-35698819.png)

*This pass or fail gate is exactly the practical checkpoint embedding evaluation provides before any model change reaches production.*

### 5.2 Component interaction

- Embedding evaluation is how you prove that the optimizations from the previous lesson actually helped.
- It uses the similarity search covered earlier in this module to rank documents for each test query.
- Recall@K MRR and nDCG were introduced in the Evaluation Metrics module of Statistics and Probability and are applied here to retrieval.
- The RAG and Vector Search part of the course later adds embedding fine-tuning and evaluation of full RAG pipelines.

### 5.3 Scalability considerations

A larger and more varied evaluation set gives more reliable results. With only 20 queries a single query changes Recall by 5 percentage points so small differences between models are noise. Cover different query types such as short keywords full questions typos and Hinglish.

### 5.4 Where it fits in production

Production teams run embedding evaluation before deploying any new or updated embedding model treating it as a required quality gate.

---

## 6. Examples

### 6.1 Beginner example

Compute the metrics by hand on three queries so you can see exactly what each number means. This code runs as is.

```python
import math


def recall_at_k(ranked, relevant, k):
    return len(set(ranked[:k]) & relevant) / len(relevant)


def reciprocal_rank(ranked, relevant):
    for position, doc_id in enumerate(ranked, start=1):
        if doc_id in relevant:
            return 1 / position
    return 0.0


def ndcg_at_k(ranked, relevant, k):
    dcg = sum(1 / math.log2(i + 2) for i, d in enumerate(ranked[:k]) if d in relevant)
    ideal = sum(1 / math.log2(i + 2) for i in range(min(len(relevant), k)))
    return dcg / ideal


relevant = {"q1": {"d3"}, "q2": {"d1", "d7"}, "q3": {"d5"}}
ranked = {
    "q1": ["d3", "d8", "d2"],
    "q2": ["d4", "d7", "d1"],
    "q3": ["d2", "d6", "d9"],
}

for q in relevant:
    print(q, f"recall@3={recall_at_k(ranked[q], relevant[q], 3):.2f}",
          f"rr={reciprocal_rank(ranked[q], relevant[q]):.2f}",
          f"ndcg@3={ndcg_at_k(ranked[q], relevant[q], 3):.2f}")

mrr = sum(reciprocal_rank(ranked[q], relevant[q]) for q in relevant) / len(relevant)
print(f"MRR={mrr:.3f}")

```

Output:

```text
q1 recall@3=1.00 rr=1.00 ndcg@3=1.00
q2 recall@3=1.00 rr=0.50 ndcg@3=0.69
q3 recall@3=0.00 rr=0.00 ndcg@3=0.00
MRR=0.500

```

q2 found both relevant documents in the top 3 so recall is 1.0. But the first relevant one was at position 2 so its reciprocal rank is 0.5 and nDCG drops to 0.69. q3 missed completely and scores 0 on everything.

### 6.2 Intermediate example

Compare two retrieval models on the same evaluation set. This runnable example uses two TF-IDF vectorizers from scikit-learn as stand ins for embedding models so it needs no downloads. The word model matches whole words while the character model matches pieces of words which helps with typos like refnd and recieved.

```python
import math
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer

docs = {
    "refund": "Refunds for UPI payments are credited to the source account within 5 working days.",
    "hours": "Customer support is available from 9 am to 6 pm Monday to Saturday.",
    "kyc": "Complete video KYC with your PAN card and Aadhaar to activate the account.",
    "limit": "The daily UPI transfer limit is 1 lakh rupees for most banks.",
    "card": "To block a lost debit card open the app and tap Block Card under Cards.",
    "gst": "GST invoices can be downloaded from the Orders page for business accounts.",
}
eval_set = [
    ("when will my upi refund come back", {"refund"}),
    ("refnd not recieved yet", {"refund"}),
    ("what time is support open", {"hours"}),
    ("how to do kyc with aadhar", {"kyc"}),
    ("max amount i can send by upi in a day", {"limit"}),
    ("lost my debit card what to do", {"card"}),
    ("download gst bill", {"gst"}),
    ("card blocked how to unblock", {"card"}),
]
ids = list(docs)


def evaluate(name, vectorizer, k=1):
    doc_matrix = vectorizer.fit_transform(docs.values())
    query_matrix = vectorizer.transform([q for q, _ in eval_set])
    scores = (query_matrix @ doc_matrix.T).toarray()
    hits, rr, ndcg = [], [], []
    for row, (_, relevant) in zip(scores, eval_set):
        ranked = [ids[i] for i in np.argsort(-row)]
        hits.append(len(set(ranked[:k]) & relevant) / len(relevant))
        first = next(i for i, d in enumerate(ranked, 1) if d in relevant)
        rr.append(1 / first)
        dcg = sum(1 / math.log2(i + 2) for i, d in enumerate(ranked[:k]) if d in relevant)
        ndcg.append(dcg / sum(1 / math.log2(i + 2) for i in range(min(len(relevant), k))))
    print(f"{name:<12} recall@{k}={np.mean(hits):.3f}  MRR={np.mean(rr):.3f}  nDCG@{k}={np.mean(ndcg):.3f}")


evaluate("word tf-idf", TfidfVectorizer())
evaluate("char tf-idf", TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 4)))

```

Output:

```text
word tf-idf  recall@1=0.750  MRR=0.875  nDCG@1=0.750
char tf-idf  recall@1=0.875  MRR=0.917  nDCG@1=0.875

```

The character model puts the right document first for 7 of 8 queries against 6 of 8 for the word model. Exactly the same loop works for real embedding models. Only the code that turns text into vectors changes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The MTEB benchmark run by Hugging Face scores embedding models on retrieval classification clustering and other tasks and BEIR is a widely used retrieval benchmark covering many domains. Model providers such as OpenAI and Cohere quote MTEB scores when releasing models. Teams use these public scores only to shortlist models and then run their own evaluation set to make the final choice.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same idea with real embedding models using the InformationRetrievalEvaluator from sentence-transformers. It computes accuracy MRR nDCG precision recall and MAP for every model in one call. Running it downloads the two models from Hugging Face so it is shown for reading. In sentence-transformers 6 the evaluator also lives at sentence_transformers.sentence_transformer.evaluation and the older import shown here still works.

```python
from sentence_transformers import SentenceTransformer
from sentence_transformers.evaluation import InformationRetrievalEvaluator

corpus = {
    "refund": "Refunds for UPI payments are credited to the source account within 5 working days.",
    "hours": "Customer support is available from 9 am to 6 pm Monday to Saturday.",
    "kyc": "Complete video KYC with your PAN card and Aadhaar to activate the account.",
}
queries = {
    "q1": "when will my upi refund come back",
    "q2": "what time is support open",
    "q3": "how to do kyc with aadhar",
}
relevant_docs = {"q1": {"refund"}, "q2": {"hours"}, "q3": {"kyc"}}

evaluator = InformationRetrievalEvaluator(
    queries=queries,
    corpus=corpus,
    relevant_docs=relevant_docs,
    name="support-faq",
    accuracy_at_k=[1, 3],
    mrr_at_k=[10],
    ndcg_at_k=[10],
    write_csv=False,
)

for model_name in ["all-MiniLM-L6-v2", "BAAI/bge-small-en-v1.5"]:
    model = SentenceTransformer(model_name)
    results = evaluator(model)
    print(model_name, {k: round(v, 3) for k, v in results.items() if "cosine" in k})

```

### 7.2 Code explanation

- corpus maps document ids to text and queries maps query ids to text.
- relevant_docs maps each query id to the set of document ids that count as correct.
- InformationRetrievalEvaluator embeds the corpus and queries ranks documents by cosine similarity and computes the metrics at the K values you ask for.
- The loop runs the same evaluator on two models so both are judged on exactly the same data.
- The printed dictionary has keys such as support-faq_cosine_mrr@10 and support-faq_cosine_ndcg@10 which you can log and compare.

### 7.3 Best coding practices

- Build the evaluation set from real user queries taken from logs and not only from questions you wrote yourself.
- Use the exact same evaluation set and corpus when comparing different embedding models.
- Keep per query results so you can read the failures and not just the average.
- Version the evaluation set and store the version with every result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sentence-transformers with InformationRetrievalEvaluator for retrieval metrics on your own data.
- MTEB the Massive Text Embedding Benchmark for comparing embedding models across standard tasks.
- BEIR a retrieval benchmark with datasets from many domains.
- RAGAS and similar libraries that evaluate full RAG pipelines including context recall and precision.

### 8.2 Frameworks

LlamaIndex has retrieval evaluation helpers that compute hit rate and MRR for a retriever and LangChain integrates with evaluation tools such as LangSmith. These help when the embedding model sits inside a larger RAG pipeline.

### 8.3 Tools

Experiment tracking tools help organize and compare evaluation results across multiple embedding model candidates.

### 8.4 When to use each

Use a public benchmark to shortlist models. Use your own evaluation set to choose between them and to test every chunking dimension or model change. Use full RAG evaluation tools once retrieval is part of a question answering pipeline. Rerun your evaluation set on a schedule because new content and new query patterns can lower retrieval quality over time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides objective measurable evidence of embedding model quality.
- Enables fair apples-to-apples comparison between different models or versions.

### 9.2 Drawbacks

- Requires assembling a representative evaluation set that takes real effort.
- An evaluation set that is too small or narrow may not reflect real-world performance accurately.

### 9.3 Trade-offs

Model A and model B tested against the same evaluation set and metrics produce a fair objective comparison exactly the kind of evidence needed to choose between candidate embedding models.

![Model A and model B being tested against the same evaluation set and metrics producing a fair objective comparison](../images/embedding-evaluation/1785788477603-613572572.png)

*This consistent testing approach is exactly what makes embedding evaluation trustworthy for comparing models.*

### 9.4 Common mistakes

- Using different evaluation sets or conditions when comparing two candidate models producing an unfair comparison.
- Relying on a tiny unrepresentative evaluation set that does not reflect real usage patterns.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice maintains a dedicated representative evaluation set and treats evaluation as a required step before deploying any embedding model change.

### 10.2 Optimization techniques

Regularly expand and update the evaluation set as new query patterns and content types emerge.

### 10.3 Performance recommendations

Use multiple evaluation metrics together covered in more depth in a later module rather than relying on just one single score.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini embedding models are listed on the public MTEB leaderboard which lets developers compare them with other providers on the same tasks.

### 11.2 OpenAI

OpenAI reported MTEB and MIRACL benchmark scores when it released text-embedding-3-small and text-embedding-3-large including scores at shortened dimensions.

### 11.3 Hugging Face

Hugging Face hosts the MTEB leaderboard where anyone can compare open and closed embedding models on standard tasks.

### 11.4 Cohere

Cohere publishes benchmark results for its Embed models including retrieval scores across many languages.

### 11.5 BEIR benchmark

BEIR was published by researchers to test how well retrieval models generalise to domains they were not trained on and is widely used in retrieval papers.

### 11.6 Sentence Transformers

The sentence-transformers library ships evaluators for retrieval similarity and classification that model authors use to report results.

### 11.7 Production architecture

A typical production system runs a dedicated evaluation pipeline before deploying any new or updated embedding model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an evaluation set and use it to compare two candidate embedding models objectively.

### 12.2 Step-by-step implementation

1. Collect 30 real questions and write down the document id that answers each one.
2. Run retrieval with two different models or settings against the same corpus.
3. Compute Recall@5 MRR and nDCG@10 for each.
4. Read the queries where each model failed and note any pattern such as typos or domain words.
5. Pick the better model and save the scores with the evaluation set version.

### 12.3 Production-ready approach

A production-ready approach maintains a growing representative evaluation set and treats evaluation as a required gate before any embedding model deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is evaluating on too small or too easy a set which gives false confidence. Another is data leakage: using the same documents to fine tune a model and to evaluate it which makes scores look better than real performance.

### 13.2 Debugging techniques

If a model performs unexpectedly poorly in production despite good evaluation scores review whether the evaluation set truly represents real usage.

### 13.3 Monitoring

Monitor real production retrieval quality alongside offline evaluation scores watching for any meaningful gap between the two.

### 13.4 Logging

Log evaluation results and the evaluation set version used for every embedding model tested for reproducibility.

### 13.5 Security

Ensure evaluation sets do not inadvertently expose sensitive content when shared or reviewed across a team.

### 13.6 Cost optimization

Catching a poorly performing embedding model through evaluation before deployment is far cheaper than discovering it through production issues.

---

## 14. Summary

### 14.1 Key takeaways

- Embedding evaluation objectively measures how well an embedding setup retrieves the right documents.
- It needs an evaluation set of real queries with known relevant document ids.
- Recall@K MRR and nDCG turn ranked results into comparable numbers.
- Public benchmarks shortlist models and your own evaluation set makes the final choice.

### 14.2 Important points to remember

- Change one thing at a time and compare on the same evaluation set and corpus.
- Read per query failures not just averages.
- The next lesson starts the Function Calling and Tool Calling module with tool definition.

### 14.3 Quick revision

Embedding evaluation measures retrieval quality with a fixed set of queries and known correct documents. Recall@K MRR and nDCG give comparable scores so you can choose models and confirm that optimizations helped. The next lesson starts a new module on function calling with tool definition where an LLM learns which tools it can call.

