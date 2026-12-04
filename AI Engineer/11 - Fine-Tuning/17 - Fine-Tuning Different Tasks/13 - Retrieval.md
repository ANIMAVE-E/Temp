# Retrieval

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/retrieval

The previous lesson covered part-of-speech tagging where every word gets a grammatical label. This lesson leaves token labels behind. It covers retrieval fine-tuning. Here a model is trained to find the most relevant passages for a query from a large collection.

![A query and large collection of documents fine-tuned to rank relevant documents highest retrieving the most relevant content first](../images/retrieval/1785873079458-172543066.png)

*This is exactly what retrieval fine-tuning does: it trains a model to rank documents by relevance to a query so the most useful content surfaces first.*

---

## 1. Introduction

### 1.1 What is it?

Retrieval fine-tuning trains a retriever on examples of queries and the passages that answer them. A retriever is usually an embedding model. After training the model puts a query and its correct passage close together in vector space. Unrelated passages end up farther away.

The output is not a label. It is a ranking. Given the query how do I get my money back the model should rank the refund policy above the delivery policy. That holds even though the two texts share no words.

### 1.2 Why does it exist?

General embedding models are trained on web data. They may not know that a customer saying parcel not reached means a delayed delivery. They may not know that in your company CRR means something specific. When the retriever misses the right passage a RAG system cannot answer well no matter how strong the LLM is. Fine-tuning the retriever on your own queries closes that gap.

### 1.3 Why should you learn it?

In many RAG projects retrieval is the weakest link. Fixing it often gives a bigger gain than switching the LLM. Retrieval fine-tuning is also cheaper than LLM fine-tuning. Small embedding models with around 100 million parameters can be trained on one GPU in minutes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new librarian knows where books are by their titles. An experienced one knows that a student asking for something on how plants make food wants the photosynthesis shelf. Those words are not in the question. She learned this from years of questions and the books that answered them. Retrieval fine-tuning teaches a model the same thing from query and passage pairs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support bot uses RAG over 5000 help articles. Customers write in short Hinglish like paise wapas kab milenge or parcel nahi aaya. The off the shelf embedding model often brings back the wrong article. The team mines 20000 real queries and the articles agents linked in their replies. They fine-tune the retriever on those pairs and measure Recall@5 before and after.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> RAG from earlier in this course depends on the retriever. Contrastive loss from an earlier module gives the training signal. This lesson joins them. It covers what data to collect and which loss to use and how to measure that retrieval really improved.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query | The search text a user types or the question a RAG system asks |
| Positive | A passage that truly answers the query |
| Negative | A passage that does not answer the query |
| Hard negative | A negative that looks similar to the query but is wrong. For example the gift card refund rule for a question about order refunds |
| In-batch negatives | Using the positives of other queries in the same batch as negatives for each query |
| Bi-encoder | A model that embeds query and passage separately so passage vectors can be stored in a vector index ahead of time |
| Recall@k | The share of queries whose correct passage appears in the top k results |
| MRR | Mean reciprocal rank. It averages 1 divided by the rank of the first correct result |
| nDCG@k | A ranking score that rewards correct results more when they appear higher in the list |

### 3.2 Fundamental principles

Classification maps text to one of a few fixed labels. Retrieval compares a query against thousands or millions of passages and ranks them. The model never sees the whole collection at once. It learns a scoring function and that function is applied to every passage.

![Classification assigning one fixed label to text compared with retrieval ranking many documents by relevance to a query](../images/retrieval/1785873081483-321664629.png)

*This comparison is exactly why retrieval needs a different training approach than the classification tasks covered earlier in this module.*

For first stage retrieval the scoring function is usually cosine similarity between two embeddings from a bi-encoder. Passage embeddings are computed once and stored in a vector index. Only the query is embedded at search time. That is what makes search over millions of passages fast. The re-ranker lesson after the next one covers cross-encoders. These read query and passage together. They are more accurate but too slow for the first stage.

### 3.3 Important components

- Training pairs of query and positive passage. Hard negatives are optional but very useful.
- A base embedding model such as bge-small or e5 or a multilingual model for Indian languages.
- A contrastive loss. MultipleNegativesRankingLoss in Sentence Transformers uses in-batch negatives plus any hard negatives you provide.
- A held out evaluation set of queries and a corpus and the relevant passage ids.
- Ranking metrics such as Recall@k and MRR and nDCG@k.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect query and positive passage pairs from search logs or support tickets or by asking an LLM to write questions for each passage.
> - Mine hard negatives. Search with the current model and take high ranked passages that are not the positive.
> - Split by query into train and test so no test query is seen in training.
> - Measure the base model on the test set with Recall@k and MRR.
> - Fine-tune with a contrastive loss.
> - Measure again. Then re-embed the whole corpus with the new model and rebuild the vector index.

### 4.2 Internal processing

Take a batch of n queries and their n positive passages. Embed all of them. Compute an n by n matrix of similarity scores. Row i should have its highest score at column i which is the true passage. Every other column is a negative for free. The loss is cross entropy over each row with the diagonal as the correct class. Gradients pull each query toward its passage and push it away from the rest.

![Query and relevant irrelevant document pairs used to fine-tune with contrastive loss model learning to score relevant documents higher](../images/retrieval/1785873083076-130035802.png)

*This flow is exactly how retrieval fine-tuning teaches a model to reliably surface the most useful documents for a given query.*

### 4.3 Data flow

Logs and documents become pairs. Pairs and mined negatives go to training. The trained model embeds the corpus into a vector index. At query time the model embeds the question. The index returns the top k passages. Those passages go to a re-ranker or straight into the LLM prompt.

![Retrieval fine-tuning mattering most for powering the retrieval step in RAG systems and improving search result relevance](../images/retrieval/1785873084792-321945802.png)

*This is exactly the practical impact retrieval fine-tuning has directly connecting back to RAG systems covered extensively earlier in this course.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base embedding model is trained with query and passage data and a contrastive loss. The trained model has two jobs. Offline it embeds every passage into the vector database. Online it embeds each incoming query. Both jobs must use the same model version.

![A base model plus query-document relevance data fine-tuned using contrastive loss ranking documents by relevance deployed to power search or RAG](../images/retrieval/1785873086295-160954398.png)

*This end-to-end view is exactly how retrieval fine-tuning fits into building a practical search or RAG retrieval system.*

### 5.2 Component interaction

- RAG systems from earlier in this course call the retriever first. Better retrieval means better context for the LLM.
- Contrastive loss from an earlier module is the training objective.
- The vector index must be rebuilt whenever the model changes. Old vectors and new query vectors are not comparable.
- The next lesson covers embedding fine-tuning. The lesson after it covers re-ranker fine-tuning for the second stage.

### 5.3 Scalability considerations

Training cost is small. Re-embedding the corpus is the expensive part. Ten million passages must all pass through the model again after every update. Plan for batch embedding jobs and a blue green index swap. Larger batch sizes give more in-batch negatives. CachedMultipleNegativesRankingLoss in Sentence Transformers lets you use large batches on limited GPU memory.

### 5.4 Where it fits in production

Retrieval fine-tuning is done offline. A new model version is evaluated on the test queries. A new index is built and traffic is switched over. Many teams retrain every few months using new queries from logs.

---

## 6. Examples

### 6.1 Beginner example

Run the toy example in section 7.1. It shows the in-batch negatives loss turning Recall@1 from 0 to 1 on six support queries.

### 6.2 Intermediate example

Take 500 of your own documentation passages. Ask an LLM to write two questions for each. Hold out 100 passages for testing. Fine-tune bge-small-en-v1.5 with the Sentence Transformers script in section 7.1 and compare nDCG@10 before and after.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's internal policy assistant retrieves from 30000 circular and policy chunks. Employees ask questions using short forms like KYC refresh and re-KYC and periodic KYC. These all mean the same thing. The team fine-tunes a multilingual embedding model on 15000 logged questions with the chunk an expert marked as correct. Recall@5 on held out questions rises. The LLM then gets the right circular far more often.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block shows the in-batch negatives loss in plain PyTorch with a tiny bag of words encoder. The queries and passages share no words on purpose. A word matching method such as BM25 cannot pair them. The trained encoder learns the pairing. It runs offline in a second. It is evaluated on the same six pairs it trained on. So it shows how the loss works and not how well the model generalises.

```python
import torch
import torch.nn.functional as F
from torch import nn

torch.manual_seed(0)

pairs = [
    ("how do i get my money back", "refund policy for cancelled orders"),
    ("parcel not reached yet", "track delayed delivery status"),
    ("change my login secret", "reset account password steps"),
    ("pay in parts every month", "emi options on credit cards"),
    ("wrong size kurta received", "exchange policy for apparel"),
    ("where is the invoice", "download gst invoice for an order"),
]
queries = [q for q, _ in pairs]
docs = [d for _, d in pairs]
vocab = {w: i for i, w in enumerate(sorted({w for t in queries + docs for w in t.split()}))}

def ids(texts):
    return [torch.tensor([vocab[w] for w in t.split()]) for t in texts]

class Encoder(nn.Module):
    def __init__(self, vocab_size, dim=32):
        super().__init__()
        self.emb = nn.EmbeddingBag(vocab_size, dim, mode="mean")

    def forward(self, batch):
        offsets = torch.tensor([0] + [len(x) for x in batch[:-1]]).cumsum(0)
        return F.normalize(self.emb(torch.cat(batch), offsets), dim=-1)

def recall_at_1(model):
    with torch.no_grad():
        scores = model(ids(queries)) @ model(ids(docs)).T
    return (scores.argmax(dim=1) == torch.arange(len(queries))).float().mean().item()

model = Encoder(len(vocab))
print(f"recall@1 before training: {recall_at_1(model):.2f}")

opt = torch.optim.Adam(model.parameters(), lr=0.1)
for step in range(50):
    q = model(ids(queries))
    d = model(ids(docs))
    scores = q @ d.T / 0.05
    loss = F.cross_entropy(scores, torch.arange(len(queries)))
    opt.zero_grad()
    loss.backward()
    opt.step()

print(f"final loss: {loss.item():.3f}")
print(f"recall@1 after training: {recall_at_1(model):.2f}")
```

Output:

```text
recall@1 before training: 0.00
final loss: 0.000
recall@1 after training: 1.00
```

The second block is the real recipe with Sentence Transformers. It downloads BAAI/bge-small-en-v1.5 the first time. Each training row has an anchor which is the query and a positive and a hard negative. The evaluator reports accuracy and recall and MRR and nDCG at several cut offs before and after training. Three rows only show the format. Real training needs thousands of pairs.

```python
from datasets import Dataset
from sentence_transformers import SentenceTransformer, SentenceTransformerTrainer
from sentence_transformers.sentence_transformer.evaluation import InformationRetrievalEvaluator
from sentence_transformers.sentence_transformer.losses import MultipleNegativesRankingLoss

model = SentenceTransformer("BAAI/bge-small-en-v1.5")

train = Dataset.from_dict({
    "anchor": [
        "how do i get my money back",
        "parcel not reached yet",
        "change my login secret",
    ],
    "positive": [
        "Refunds for cancelled orders reach the original payment method in 5 to 7 days.",
        "Track a delayed delivery from the Orders page using the AWB number.",
        "Reset your account password from Settings then Security.",
    ],
    "negative": [
        "Refunds are not available for gift cards.",
        "Delivery charges are free above Rs 499.",
        "Change your registered mobile number from Settings then Profile.",
    ],
})

loss = MultipleNegativesRankingLoss(model)

evaluator = InformationRetrievalEvaluator(
    queries={"q1": "when will i get my refund"},
    corpus={
        "d1": "Refunds for cancelled orders reach the original payment method in 5 to 7 days.",
        "d2": "Refunds are not available for gift cards.",
        "d3": "Delivery charges are free above Rs 499.",
    },
    relevant_docs={"q1": {"d1"}},
    name="support",
)
print(evaluator(model))

trainer = SentenceTransformerTrainer(model=model, train_dataset=train, loss=loss)
trainer.train()

print(evaluator(model))
model.save_pretrained("support-retriever")
```

### 7.2 Code explanation

- In the toy block scores = q @ d.T builds the n by n similarity matrix. Because vectors are normalised each score is a cosine similarity.
- Dividing by 0.05 is the temperature. It sharpens the softmax so the correct passage must clearly beat the others.
- cross_entropy with targets 0 to n minus 1 says the right passage for query i is passage i. All other passages in the batch act as negatives.
- MultipleNegativesRankingLoss does the same thing inside Sentence Transformers. It also uses the optional negative column as an extra hard negative.
- InformationRetrievalEvaluator embeds the corpus and ranks it for each query. It returns metrics such as support_cosine_ndcg@10 and support_cosine_mrr@10.
- The imports use the sentence_transformers.sentence_transformer subpackage. Current releases warn that the older sentence_transformers.losses and sentence_transformers.evaluation paths are deprecated.

### 7.3 Best coding practices

- Split train and test by query or by document so the same text never appears in both.
- Always measure the base model first so you know the gain.
- Remove duplicate passages from a batch. If two queries share a positive the in-batch loss treats a correct passage as a negative.
- Check that a mined hard negative is truly wrong. False negatives teach the model the wrong thing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers for training and evaluating bi-encoders with SentenceTransformerTrainer.
- Hugging Face Transformers and Datasets underneath it.
- FAISS or a vector database to index and search the trained embeddings.
- rank-bm25 or a search engine for a BM25 baseline and for mining hard negatives.

### 8.2 Frameworks

LlamaIndex and LangChain do not train retrievers themselves. They plug in any embedding model so a fine-tuned Sentence Transformers model can replace the default. LlamaIndex also has helpers to generate synthetic question and passage pairs from your documents.

### 8.3 Tools

The BEIR and MTEB benchmarks give public retrieval test sets. Use them to check that fine-tuning on your domain did not badly hurt general ability. For your own data a small hand checked test set of 100 to 300 queries is worth more than any benchmark.

### 8.4 When to use each

| Situation | What to do |
|---|---|
| Base model already finds the right passage in the top 5 most of the time | Add a re-ranker instead of fine-tuning the retriever |
| Domain words and short forms confuse the base model | Fine-tune the retriever on your query and passage pairs |
| Exact codes and IDs matter | Combine embeddings with BM25 in hybrid search |
| No real queries yet | Generate synthetic questions with an LLM and check a sample by hand |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Large gains in recall on domain specific queries.
- Cheap to train compared with LLM fine-tuning.
- Better context for the LLM which means fewer wrong or made up answers.

### 9.2 Drawbacks

- Every model update needs a full re-embedding of the corpus.
- Over-training on one domain can hurt performance on other kinds of queries.
- Good pairs and hard negatives take effort to collect and check.

### 9.3 Trade-offs

A fine-tuned bi-encoder is fast and fits your domain but needs data and re-indexing. A re-ranker on top of a general retriever needs no re-indexing but adds latency to every query. Many production systems do both. They use a fine-tuned retriever for recall and a re-ranker for precision.

### 9.4 Common mistakes

- Judging retrieval only by the final LLM answer instead of measuring Recall@k directly.
- Forgetting to re-embed the corpus after deploying the new model.
- Leaking test queries into training data.
- Training without hard negatives so the model only learns easy differences.

---

## 10. Best Practices

### 10.1 Industry standards

Report Recall@k and MRR@10 and nDCG@10 on a held out query set. Compare against the base model and a BM25 baseline. Version the model and the index together.

### 10.2 Optimization techniques

Mine hard negatives with the current model or BM25 and filter out false negatives. Use large batches for more in-batch negatives. Mix in some general data if you see the model forgetting general skills.

### 10.3 Performance recommendations

Look at results for each query type such as refunds and delivery and payments. An overall gain can hide a drop on one important type.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced Natural Questions and dual encoder retrievers such as GTR. Google Cloud offers tuning for its text embedding models on customer query and passage pairs.

### 11.2 OpenAI

OpenAI's embedding models such as text-embedding-3-small are used as retrievers in many RAG systems. OpenAI does not offer fine-tuning for these embedding models. Teams that need a domain tuned retriever usually fine-tune an open model instead.

### 11.3 Meta DPR

Dense Passage Retrieval or DPR from Facebook AI Research in 2020 showed that a bi-encoder trained on question and passage pairs with in-batch negatives could beat BM25 on open domain question answering. Most modern retriever training follows that recipe.

### 11.4 BAAI and Microsoft E5

Open embedding families such as BGE from BAAI and E5 from Microsoft are trained with large scale contrastive learning on query and passage pairs. They are common starting points for domain fine-tuning.

### 11.5 Amazon

Amazon SageMaker can run Sentence Transformers fine-tuning jobs. Amazon Bedrock Knowledge Bases manage the RAG retrieval pipeline with a choice of embedding models.

### 11.6 Microsoft MS MARCO

Microsoft released MS MARCO. It is a large dataset of real Bing queries with relevant passages. It is one of the most used training and evaluation sets for retrievers and re-rankers.

### 11.7 Production architecture

A typical setup has a data job that mines pairs from logs. A training job produces a new model. An evaluation gate compares Recall@k against the current model. A batch job re-embeds the corpus into a new index. A switch moves traffic once the new index passes checks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a retriever for your college or company FAQ. Collect 300 FAQ answers and write or generate two questions for each in English and Hinglish. Fine-tune a small embedding model and compare it with the base model.

### 12.2 Step-by-step implementation

1. Run the toy block in section 7.1 and change the temperature to see how the loss behaves.
2. Build the FAQ corpus and question pairs. Keep 60 answers for testing.
3. Measure the base model with InformationRetrievalEvaluator.
4. Mine one hard negative per question with the base model.
5. Fine-tune with MultipleNegativesRankingLoss and measure again.
6. Index the corpus with the new model in FAISS and try ten new questions by hand.

### 12.3 Production-ready approach

Keep a fixed test set and a BM25 baseline. Version model and index together. Rebuild the index in the background. Monitor recall on a weekly labeled sample of real queries.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is mixing model versions. Queries are embedded with the new model while the index still holds vectors from the old one. Scores become meaningless. Another bug is missing query prefixes. Models such as E5 expect query: and passage: prefixes. Some BGE versions recommend an instruction for queries. Leaving these out at training or at search time lowers quality.

### 13.2 Debugging techniques

For failed queries print the top 5 passages with scores and the rank of the true passage. If the true passage is at rank 20 or lower the retriever needs work. If it is at rank 2 or 3 a re-ranker may be the cheaper fix.

### 13.3 Monitoring

Track the top score per query and the share of queries with low top scores. Sample queries every week and have someone mark whether the right passage was in the top 5. Watch for new topics that the model was never trained on.

### 13.4 Logging

Log the query and retrieved passage ids with scores and the model and index version. These logs are the source of the next round of training pairs.

### 13.5 Security

Training pairs come from user queries and private documents. Strip personal data from queries. Respect document permissions so a passage a user may not see is never retrieved for them.

### 13.6 Cost optimization

A better retriever lets you send fewer passages to the LLM. Going from top 10 to top 4 cuts prompt tokens and cost on every call.

---

## 14. Summary

### 14.1 Key takeaways

- Retrieval fine-tuning trains a bi-encoder to rank the right passage first for each query.
- In-batch negatives plus hard negatives give a strong contrastive training signal.
- Measure Recall@k and MRR and nDCG on held out queries before and after training.
- Re-embed the whole corpus after every model change.

### 14.2 Important points to remember

- Split train and test by query.
- Check hard negatives for false negatives.
- The next lesson covers embedding fine-tuning which looks more closely at improving the vectors themselves.

### 14.3 Quick revision

Retrieval fine-tuning teaches a model to place each query near its answering passage in vector space. Data is query and positive pairs plus hard negatives. The loss is contrastive with in-batch negatives. Success is Recall@k and MRR and nDCG on held out queries. The next lesson covers embedding fine-tuning.

