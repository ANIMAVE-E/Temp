# Re-Ranker Fine-Tuning

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/re-ranker-fine-tuning

The previous lesson covered embedding fine-tuning which improves the vectors a retriever uses to find candidates. This last lesson of the module covers re-ranker fine-tuning. A re-ranker takes the top candidates from the retriever and scores each one again more carefully. The best answer then comes first.

![An initial list of candidate documents fine-tuned to carefully re-score each one resulting in a final ranking that more accurately reflects true relevance](../images/re-ranker-fine-tuning/1785873179549-475154928.png)

*This is exactly what re-ranker fine-tuning does: it trains a model to carefully re-score an initial set of candidate documents producing a final ranking that more accurately reflects true relevance.*

---

## 1. Introduction

### 1.1 What is it?

A re-ranker is usually a cross-encoder. It reads the query and one passage together in a single input and outputs one relevance score. Re-ranker fine-tuning trains that model on your own labeled query and passage pairs. Its scores then match what relevant means in your domain.

A typical pipeline retrieves the top 50 or 100 passages with a fast bi-encoder or BM25. The re-ranker scores each of those. Only the top 3 to 5 after re-ranking go into the LLM prompt.

### 1.2 Why does it exist?

A bi-encoder embeds the query and the passage separately. It must squeeze each passage into one vector before it has seen the question. Fine details get lost. Examples are negation and numbers and which product a rule applies to. A cross-encoder lets every query word attend to every passage word. It catches those details. It is too slow to run on millions of passages so it is used only on the short list.

### 1.3 Why should you learn it?

Adding a re-ranker is often the single cheapest quality gain in a RAG system. It needs no re-indexing of the corpus. Fine-tuning it on your data adds a further gain when general re-rankers trained on web search do not understand your domain.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A campus placement cell gets 2000 applications. A keyword filter quickly shortlists 50 that mention Python and SQL. That is the retriever. Then a senior engineer reads each of the 50 resumes in full with the job description open beside it and ranks them. That is the re-ranker. It is slow and careful but it only has to read 50 resumes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance RAG bot retrieves five passages for the question is dental treatment covered under my family floater plan? Two passages are about dental cover in a different plan and one is about exclusions. The retriever ranked them by topic similarity and the wrong plan came first. A cross-encoder fine-tuned on labeled question and passage pairs from the claims team learns that the plan name must match. It moves the right passage to the top.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The retrieval and embedding fine-tuning lessons improved recall. That means getting the right passage somewhere in the top 50. A re-ranker improves precision at the very top. The LLM only reads the first few passages so the order there matters most.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Re-ranker | A model that re-scores a short list of retrieved candidates |
| Cross-encoder | A transformer that reads query and passage joined in one input and outputs a relevance score |
| Bi-encoder | A model that embeds query and passage separately. Used for first stage retrieval |
| Two-stage retrieval | Fast retrieval of many candidates followed by slower re-ranking of a few |
| Pointwise training | Each query and passage pair gets its own label such as 1 for relevant and 0 for not relevant |
| Listwise training | The model sees a query with several passages and learns their order together |
| MRR@10 | Mean reciprocal rank of the first relevant passage within the top 10 |

### 3.2 Fundamental principles

The retriever optimises recall over the whole corpus. The re-ranker optimises the order of a short list. A bi-encoder score is a dot product of two vectors computed apart. A cross-encoder score comes from full attention across the pair. That is why it is more accurate and also why every pair needs its own forward pass.

![Retrieval quickly finding a broad set of candidates compared with re-ranker carefully re-scoring that smaller candidate set](../images/re-ranker-fine-tuning/1785873181958-169778783.png)

*This comparison is exactly why retrieval and re-ranking are typically used together as a two-stage pipeline.*

Cost grows with the number of candidates. Re-ranking 100 passages means 100 forward passes for each query. Teams usually re-rank between 20 and 100 candidates and tune the number by measuring latency and quality together.

### 3.3 Important components

- A first stage retriever that returns the candidate list.
- A cross-encoder base model such as a MiniLM cross-encoder trained on MS MARCO or a BGE reranker. Use a multilingual one for Indian languages.
- Labeled data. That is queries with passages marked relevant or not. Hard negatives taken from your own retriever's top results are the most useful.
- A loss. Binary cross entropy for pointwise labels. A listwise or multiple negatives loss when you have one positive and many negatives for each query.
- Ranking metrics measured on the candidate lists your retriever actually returns.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run your current retriever on a set of real queries and keep the top 20 to 50 candidates for each.
> - Label which candidates are relevant. Use experts or an LLM judge checked by humans.
> - Build training rows of query and passage and label. Most negatives should be the retriever's own wrong top results.
> - Measure the base re-ranker on held out queries with MRR@10 and nDCG@10.
> - Fine-tune the cross-encoder and measure again.
> - Deploy behind the retriever and tune how many candidates to re-rank.

### 4.2 Internal processing

The query and passage are joined as [CLS] query [SEP] passage [SEP]. The transformer runs over that single sequence. A small head on the [CLS] vector outputs one number which is the relevance score. During training binary cross entropy pushes scores of relevant pairs toward 1 and others toward 0. At inference the candidates are sorted by this score.

![The retriever returning a broad set of candidates re-ranker scoring each pair carefully fine-tuned using labeled relevance judgments reordering the final list](../images/re-ranker-fine-tuning/1785873183605-144737061.png)

*This flow is exactly how re-ranking fine-tuning improves upon a retriever's initial approximate ordering.*

### 4.3 Data flow

Query goes to the retriever which returns the top k candidates. The query is paired with each candidate. The re-ranker scores every pair in a batch. The candidates are sorted. The top n go to the LLM. Because query and passage are read together the re-ranker can see that the question asks about a family floater plan while a passage talks about an individual plan.

![Re-ranking improving on retrieval by considering query and document together being more accurate but slower applied to fewer candidates](../images/re-ranker-fine-tuning/1785873185301-986893648.png)

*This is exactly why re-ranking is used as a second refining stage rather than replacing fast initial retrieval entirely.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The retriever and vector index sit in front. The re-ranker runs as a separate GPU or CPU service. Then come prompt building and the LLM. The re-ranker needs no index. Swapping in a new re-ranker version is a simple model deploy with no corpus re-embedding.

![A RAG or search pipeline with retriever finding broad candidates re-ranker refining order top results more accurately reflecting relevance](../images/re-ranker-fine-tuning/1785873186956-278654530.png)

*This end-to-end view is exactly how re-ranking fits as the second stage of a complete high-quality retrieval pipeline.*

### 5.2 Component interaction

- Retrieval and embedding fine-tuning from the previous two lessons decide which candidates the re-ranker can see. A re-ranker cannot rescue a passage the retriever never returned.
- RAG systems from earlier in this course pass the re-ranked top passages into the prompt.
- Hybrid search with BM25 plus embeddings is a common first stage in front of a re-ranker.
- The next module covers Multimodal Fine-Tuning including vision language models and speech and video models.

### 5.3 Scalability considerations

Latency is the main limit. A small cross-encoder such as MiniLM can score 50 short passages in tens of milliseconds on a GPU. A large one may take hundreds of milliseconds. Batch all pairs for one query in a single call. Cut passages to the model's max length. Consider ONNX or quantised versions for CPU serving.

### 5.4 Where it fits in production

The re-ranker sits between the retriever and the prompt builder. Many RAG frameworks have a node postprocessor or document compressor slot for it. Hosted options such as Cohere Rerank fill the same slot when you do not want to run your own model.

---

## 6. Examples

### 6.1 Beginner example

Run the MRR example in section 7.1 to see how re-ranking a short list changes the metric. Then run the CrossEncoder rank example on a few support queries.

### 6.2 Intermediate example

Collect 500 real queries. Keep your retriever's top 20 for each and label them. Fine-tune ms-marco-MiniLM-L6-v2 with the training script in section 7.1. Compare MRR@10 of retriever only and base re-ranker and fine-tuned re-ranker.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research tool for Indian advocates retrieves 50 judgment paragraphs per query with hybrid search. A cross-encoder fine-tuned on paragraphs that lawyers bookmarked for past queries re-ranks them. Only the top 5 are shown and sent to the LLM for a summary. The team re-ranks 50 rather than 100 because their tests showed almost no quality gain beyond 50 and twice the latency.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block measures what re-ranking does to MRR. The retriever lists are what a first stage might return. The re-ranker scores stand in for cross-encoder outputs so the block runs offline.

```python
def reciprocal_rank(ranked_ids, relevant_id):
    for rank, doc_id in enumerate(ranked_ids, start=1):
        if doc_id == relevant_id:
            return 1 / rank
    return 0.0

def mrr(runs, gold):
    return sum(reciprocal_rank(runs[q], gold[q]) for q in gold) / len(gold)

def rerank(candidates, scores):
    return sorted(candidates, key=lambda doc_id: scores[doc_id], reverse=True)

retriever_top4 = {
    "refund time": ["gift-card-refund", "refund-5-7-days", "cod-limit", "free-delivery"],
    "emi options": ["cod-limit", "upi-autopay", "emi-credit-card", "refund-5-7-days"],
    "track parcel": ["track-awb", "free-delivery", "cod-limit", "gift-card-refund"],
}
gold = {"refund time": "refund-5-7-days", "emi options": "emi-credit-card", "track parcel": "track-awb"}

reranker_scores = {
    "refund time": {"gift-card-refund": 0.31, "refund-5-7-days": 0.94, "cod-limit": 0.02, "free-delivery": 0.01},
    "emi options": {"cod-limit": 0.12, "upi-autopay": 0.20, "emi-credit-card": 0.91, "refund-5-7-days": 0.03},
    "track parcel": {"track-awb": 0.88, "free-delivery": 0.10, "cod-limit": 0.04, "gift-card-refund": 0.01},
}

reranked = {q: rerank(docs, reranker_scores[q]) for q, docs in retriever_top4.items()}

print(f"MRR after retrieval only: {mrr(retriever_top4, gold):.3f}")
print(f"MRR after re-ranking:     {mrr(reranked, gold):.3f}")
for q in gold:
    print(q, "->", reranked[q][0])
```

Output:

```text
MRR after retrieval only: 0.611
MRR after re-ranking:     1.000
refund time -> refund-5-7-days
emi options -> emi-credit-card
track parcel -> track-awb
```

Before re-ranking the correct passages sit at ranks 2 and 3 and 1. MRR is (1/2 + 1/3 + 1) / 3 = 0.611. After re-ranking all three are at rank 1 so MRR is 1.0. Notice the re-ranker could only reorder. It works because the right passage was already somewhere in the top 4.

The second block uses a real pretrained cross-encoder from Sentence Transformers. It downloads the model the first time.

```python
from sentence_transformers.cross_encoder import CrossEncoder

reranker = CrossEncoder("cross-encoder/ms-marco-MiniLM-L6-v2")

query = "how long does a refund take"
candidates = [
    "Refunds are not available for gift cards.",
    "Refunds for cancelled orders reach the original payment method in 5 to 7 days.",
    "Delivery charges are free above Rs 499.",
]

for hit in reranker.rank(query, candidates, return_documents=True):
    print(round(float(hit["score"]), 3), hit["text"])
```

The third block fine-tunes that cross-encoder on labeled pairs and evaluates it before and after training. Four rows only show the format. Real training needs thousands of labeled pairs.

```python
from datasets import Dataset
from sentence_transformers.cross_encoder import CrossEncoder, CrossEncoderTrainer
from sentence_transformers.cross_encoder.evaluation import CrossEncoderRerankingEvaluator
from sentence_transformers.cross_encoder.losses import BinaryCrossEntropyLoss

model = CrossEncoder("cross-encoder/ms-marco-MiniLM-L6-v2", num_labels=1)

train = Dataset.from_dict({
    "query": [
        "how long does a refund take",
        "how long does a refund take",
        "can i pay in emi",
        "can i pay in emi",
    ],
    "passage": [
        "Refunds for cancelled orders reach the original payment method in 5 to 7 days.",
        "Refunds are not available for gift cards.",
        "No cost EMI is available on select credit cards for orders above Rs 3000.",
        "Cash on delivery is available up to Rs 50000.",
    ],
    "label": [1.0, 0.0, 1.0, 0.0],
})

evaluator = CrossEncoderRerankingEvaluator(
    samples=[{
        "query": "when will my refund come",
        "positive": ["Refunds for cancelled orders reach the original payment method in 5 to 7 days."],
        "documents": [
            "Refunds are not available for gift cards.",
            "Refunds for cancelled orders reach the original payment method in 5 to 7 days.",
            "Delivery charges are free above Rs 499.",
        ],
    }],
    name="support",
)
print(evaluator(model))

loss = BinaryCrossEntropyLoss(model)
trainer = CrossEncoderTrainer(model=model, train_dataset=train, loss=loss)
trainer.train()

print(evaluator(model))
model.save_pretrained("support-reranker")
```

### 7.2 Code explanation

- reciprocal_rank returns 1 divided by the position of the first relevant passage. mrr averages it over queries.
- rerank sorts the retriever's candidates by the re-ranker score. It never adds new candidates.
- CrossEncoder.rank scores the query with every candidate and returns them sorted. Each hit has corpus_id and score and text when return_documents=True.
- num_labels=1 makes the head output one relevance score per pair. BinaryCrossEntropyLoss trains it with 1 and 0 labels.
- CrossEncoderRerankingEvaluator re-ranks the given documents for each query and reports MAP and MRR@10 and nDCG@10. It also reports base scores for the original document order so you can see the gain over retrieval alone.
- CrossEncoderTrainer is the current training API. The older CrossEncoder.fit method still exists for backward compatibility.

### 7.3 Best coding practices

- Build negatives from your own retriever's top results. Random negatives are too easy.
- Evaluate on candidate lists from your real retriever rather than on hand picked lists.
- Cap passage length so long passages do not silently get cut in the middle of the answer.
- Re-rank all candidates of one query in one batch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers with CrossEncoder and CrossEncoderTrainer and ready losses and evaluators.
- FlagEmbedding from BAAI with the BGE rerankers including multilingual versions.
- Hosted re-rank APIs such as Cohere Rerank and Jina Reranker and Voyage rerank.
- rerankers which is a small Python library with one interface over many re-ranker models and APIs.

### 8.2 Frameworks

LlamaIndex supports re-rankers as node postprocessors. LangChain supports them through document compressors such as CrossEncoderReranker. Both let you swap a hosted re-ranker for your own fine-tuned model without changing the rest of the pipeline.

### 8.3 Tools

MS MARCO and BEIR give public test sets for re-rankers. For your domain use a labeled set of real queries with your retriever's candidates. LLM judges can speed up labeling but check a sample by hand.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Need better top results quickly with no training | Pretrained cross-encoder or a hosted re-rank API |
| Domain rules decide relevance such as plan names or legal sections | Fine-tune a cross-encoder on your labeled pairs |
| Right passage often missing from the top 50 | Fix the retriever first. A re-ranker cannot help |
| Strict latency budget under 50 ms | Small cross-encoder on fewer candidates or skip re-ranking |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Higher precision in the top few results which is what the LLM reads.
- No corpus re-embedding when the re-ranker changes.
- Small fine-tuned cross-encoders are cheap to train on one GPU.

### 9.2 Drawbacks

- Adds latency to every query.
- Cannot recover passages the retriever missed.
- Needs labeled relevance data to fine-tune and labels with hard negatives take effort.

### 9.3 Trade-offs

More candidates means a better chance the right passage is in the list but higher latency. A larger cross-encoder is more accurate but slower. Measure MRR@10 and p95 latency together at 20 and 50 and 100 candidates. Pick the smallest setting that keeps quality.

### 9.4 Common mistakes

- Re-ranking far more candidates than needed.
- Training on random negatives so the model never learns the hard cases.
- Measuring only the LLM's final answer and never MRR or nDCG of the re-ranked list.
- Using an English only re-ranker on Hindi or Hinglish queries.

---

## 10. Best Practices

### 10.1 Industry standards

Two-stage retrieve then re-rank is the standard search and RAG setup. Report MRR@10 and nDCG@10 for retriever only and with the re-ranker on the same queries.

### 10.2 Optimization techniques

Distil a large re-ranker into a smaller one for speed. Quantise or export to ONNX for CPU serving. Cache scores for frequent query and passage pairs.

### 10.3 Performance recommendations

Track p95 latency of the re-rank call as well as quality. Re-test the best candidate count whenever the retriever changes.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers published monoT5 which uses a T5 model as a re-ranker. They also wrote the paper Passage Re-ranking with BERT together with NYU. That paper showed that a BERT cross-encoder on MS MARCO beat earlier methods by a wide margin.

### 11.2 OpenAI

OpenAI does not offer a dedicated re-rank model. Some teams use an LLM as a listwise re-ranker by asking it to order a few passages. This is usually slower and costlier than a cross-encoder.

### 11.3 Cohere

Cohere offers Rerank as a hosted API. It takes a query and a list of documents and returns relevance scores. It is a common drop in second stage for RAG systems.

### 11.4 BAAI

BAAI releases open BGE rerankers including multilingual ones such as bge-reranker-v2-m3. They are frequent starting points for fine-tuning a re-ranker for non English text.

### 11.5 Amazon

Amazon Bedrock offers rerank models through its Rerank API. Bedrock Knowledge Bases can apply re-ranking to retrieved results.

### 11.6 Microsoft

Azure AI Search has a semantic ranker that re-scores the top results of a keyword or hybrid query. Microsoft also released the MS MARCO dataset that most open re-rankers are trained on.

### 11.7 Production architecture

A typical production setup is hybrid retrieval of the top 50. Then a cross-encoder re-ranker service. Then the top 5 into the prompt. Logs capture queries and candidates and clicks or feedback. Those become labeled pairs for the next fine-tuning round.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add a re-ranker to a FAQ RAG bot. Retrieve the top 20 with your embedding model. Re-rank with a pretrained cross-encoder. Then fine-tune it on 300 labeled queries and compare the three setups.

### 12.2 Step-by-step implementation

1. Run the MRR block in section 7.1 and change a re-ranker score to see MRR move.
2. Collect the retriever's top 20 for 300 queries and label relevant passages.
3. Measure MRR@10 for retriever only and with the pretrained cross-encoder.
4. Fine-tune with CrossEncoderTrainer and measure again on held out queries.
5. Time the re-rank step at 10 and 20 and 50 candidates and pick the count.

### 12.3 Production-ready approach

Serve the re-ranker as its own service with batching. Set a time budget and fall back to retriever order if it is exceeded. Track MRR on a weekly labeled sample and p95 latency on every request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is passing passages in one order and reading scores as if they were sorted. Another is reading raw logits from one model and sigmoid scores from another and comparing them against the same threshold. A third is truncating query plus passage at the model's max length so the answer sentence near the end is cut off.

### 13.2 Debugging techniques

For a bad answer print the retriever rank and the re-ranker rank of the correct passage. If the passage is missing from the candidates fix retrieval. If it is present but ranked low after re-ranking add training pairs like that one.

### 13.3 Monitoring

Monitor re-rank latency and timeouts and the score of the top passage. A falling top score can mean new kinds of queries the re-ranker has not learned.

### 13.4 Logging

Log candidate ids with retriever and re-ranker scores and the model version. This lets you replay queries against a new re-ranker offline before deploying it.

### 13.5 Security

Apply document access filters before re-ranking so no restricted passage is scored or shown. Strip personal data from logged queries used as training data.

### 13.6 Cost optimization

A good re-ranker lets you send fewer passages to the LLM. Going from 10 to 4 passages cuts prompt tokens on every call. The LLM tokens saved usually cost more than the re-ranker compute so the trade is often worth it.

---

## 14. Summary

### 14.1 Key takeaways

- A re-ranker is a cross-encoder that re-scores the retriever's short list.
- It improves precision at the top but cannot add missing passages.
- Fine-tune it with hard negatives from your own retriever.
- Measure MRR@10 and nDCG@10 and latency together.

### 14.2 Important points to remember

- Re-rank a modest number of candidates such as 20 to 100.
- Compare against retriever only on the same queries.
- The next module covers Multimodal Fine-Tuning starting with vision language models.

### 14.3 Quick revision

Re-ranker fine-tuning trains a cross-encoder to score query and passage pairs read together. It re-orders the retriever's top candidates so the best passage reaches the LLM first. Train with labeled pairs and hard negatives. Measure MRR and nDCG and latency. The next module moves to Multimodal Fine-Tuning.

