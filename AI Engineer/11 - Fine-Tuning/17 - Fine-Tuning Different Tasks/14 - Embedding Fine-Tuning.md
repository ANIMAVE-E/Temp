# Embedding Fine-Tuning

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/embedding-fine-tuning

The previous lesson covered similarity metrics and how cosine similarity and dot product and Euclidean distance score two vectors. This lesson covers embedding fine tuning. It means training a general embedding model a little more on your own domain so that the vectors it produces separate your domain terms properly.

![A general purpose embedding model fine-tuned on domain specific data producing better embeddings for that domain](../images/embedding-fine-tuning/1785844775160-42336742.png)

*This is exactly what embedding fine-tuning does: it adapts a general model to perform better on a specific domain.*

---

## 1. Introduction

### 1.1 What is it?

Embedding fine tuning takes a pretrained embedding model such as all-MiniLM-L6-v2 or a BGE model and continues training it on examples from your domain. Each example says which texts should land close together and which should stay apart. The model's weights shift so that its vector space reflects your domain's meaning.

It is different from fine tuning a chat model. You are not teaching the model to write answers. You are only changing where it places texts in vector space so that retrieval finds the right chunks.

### 1.2 Why does it exist?

General embedding models are trained on broad web text. They may place MI (myocardial infarction) close to Michigan or treat two different legal sections as near duplicates. In a RAG system that means the retriever returns the wrong chunks and the LLM answers from the wrong context.

### 1.3 Why should you learn it?

Fine tuning is one of the few levers that directly improves the retriever itself. Teams often see clear gains in recall on their own questions with a few thousand training pairs. Knowing how it works also tells you when not to do it: often better chunking or hybrid search or a re ranker fixes the problem more cheaply.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone fluent in everyday conversation might still struggle to fully understand a doctor's highly technical medical notes without additional specialized training. An embedding model faces this same gap and fine-tuning gives it that specialized training.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a medical RAG system finds their general embedding model confuses different medical terms that should be clearly distinguished. Embedding fine-tuning solves this by training the model specifically on medical domain examples.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without embedding fine-tuning a general model might not adequately distinguish specialized terms that matter greatly within a specific professional domain.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding fine tuning | Further training of a pretrained embedding model on domain examples |
| Anchor | The query or text you start from such as a user question |
| Positive | A text that should be close to the anchor such as the correct answer chunk |
| Negative | A text that should be far from the anchor |
| Hard negative | A negative that looks similar to the anchor but is wrong. These teach the model the most |
| In batch negatives | Using the other positives in the same training batch as negatives for free |
| Domain gap | The mismatch between a general model's knowledge and your domain's language |

### 3.2 Fundamental principles

A general embedding model works well on everyday language but can struggle on specialized jargon like medical terms revealing a domain gap that fine-tuning helps close.

![A general embedding model working well on everyday language but struggling on specialized jargon like medical terms](../images/embedding-fine-tuning/1785788379333-734060765.png)

*This domain gap is exactly the problem embedding fine-tuning is designed to address.*

### 3.3 Important components

- A pretrained embedding model from the earlier embedding models lesson as the starting point.
- Training data as (anchor, positive) pairs and optionally a hard negative for each pair.
- A loss function. MultipleNegativesRankingLoss is the usual choice for retrieval because it only needs positive pairs and uses the rest of the batch as negatives.
- A held out evaluation set of real queries with known relevant documents to prove the new model is better.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect pairs of domain-specific text known to be similar or dissimilar in meaning.
> - Start from a general pretrained embedding model.
> - Fine-tune the model on these domain-specific pairs adjusting how it represents this specialized language.
> - Evaluate the fine-tuned model's performance specifically on domain-relevant retrieval tasks.

### 4.2 Internal processing

During training each anchor and its positive are embedded. With MultipleNegativesRankingLoss the model computes the similarity of each anchor to every positive in the batch. It is then pushed to give the highest score to its own positive and lower scores to all the others. This is why larger batches help: every extra example is another negative.

After a few hundred steps the vectors for domain synonyms such as heart attack and myocardial infarction move closer together. Look alike but different terms move apart.

![Domain-specific pairs of known similar and different text fine-tuning the embedding model helping it better understand domain-specific meaning](../images/embedding-fine-tuning/1785788380885-780511597.png)

*This targeted training process is exactly how embedding fine-tuning closes the domain gap described earlier.*

### 4.3 Data flow

Domain-specific training pairs flow into the fine-tuning process and an adapted embedding model flows out ready to produce more accurate embeddings for that specific domain.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Before fine-tuning domain terms are poorly separated in vector space. After fine-tuning these same domain terms become clearly separated reflecting the model's improved understanding of the domain.

![Domain terms being poorly separated in vector space before fine-tuning and clearly separated after fine-tuning](../images/embedding-fine-tuning/1785788382403-496283175.png)

*This clearer separation is exactly the measurable improvement embedding fine-tuning aims to achieve.*

### 5.2 Component interaction

- Embedding fine tuning uses the same gradient descent training ideas covered in the deep learning course.
- It starts from the general embedding models covered earlier in this module.
- The fine tuned model must use the same similarity metric it was trained with which links back to the previous lesson.
- Every document must be re embedded with the new model because old and new vectors are not compatible. The next lesson on embedding drift explains why mixing them breaks search.

### 5.3 Scalability considerations

Training a small model such as MiniLM on a few thousand pairs takes minutes on one GPU. The real cost is data: collecting good pairs and hard negatives. Many teams generate synthetic questions for each chunk with an LLM and then check a sample by hand. Re embedding the whole corpus after training is the other big cost.

### 5.4 Where it fits in production

Fine tuning usually comes after cheaper fixes. Teams first try a stronger general model and better chunking and hybrid search and a re ranker. If retrieval on domain questions is still weak they fine tune and roll out the new model with a full re index.

---

## 6. Examples

### 6.1 Beginner example

Build a training dataset from a small FAQ. Each question is the anchor and its answer is the positive. For the negative we simply take another question's answer.

```python
from datasets import Dataset

faq = [
    ("How long does a refund take?", "Refunds reach your bank account in 5 to 7 working days."),
    ("Can I change my delivery address?", "You can change the delivery address until the order is packed."),
    ("What is a COD order?", "COD means cash on delivery. You pay the delivery partner when the parcel arrives."),
]

rows = {"anchor": [], "positive": [], "negative": []}
for i, (question, answer) in enumerate(faq):
    wrong_answer = faq[(i + 1) % len(faq)][1]
    rows["anchor"].append(question)
    rows["positive"].append(answer)
    rows["negative"].append(wrong_answer)

train_dataset = Dataset.from_dict(rows)
print(train_dataset)
print(train_dataset[0])
```

Output:

```text
Dataset({
    features: ['anchor', 'positive', 'negative'],
    num_rows: 3
})
{'anchor': 'How long does a refund take?', 'positive': 'Refunds reach your bank account in 5 to 7 working days.', 'negative': 'You can change the delivery address until the order is packed.'}
```

A random wrong answer is an easy negative. Better hard negatives come from running the base model and taking a high scoring chunk that is not the right answer.

### 6.2 Intermediate example

Measure retrieval before and after fine tuning with InformationRetrievalEvaluator. It embeds the queries and the corpus and reports metrics such as accuracy at k and recall at k and MRR and NDCG. Run it after the training code in section 7.1 so that the folder minilm-medical/final exists.

```python
from sentence_transformers import SentenceTransformer
from sentence_transformers.sentence_transformer.evaluation import InformationRetrievalEvaluator

queries = {
    "q1": "patient had an MI last year",
    "q2": "symptoms of a CVA",
}
corpus = {
    "d1": "history of myocardial infarction (heart attack)",
    "d2": "signs of a cerebrovascular accident (stroke)",
    "d3": "how to fill an insurance claim form",
    "d4": "fracture of the left radius after a fall",
}
relevant_docs = {"q1": {"d1"}, "q2": {"d2"}}

evaluator = InformationRetrievalEvaluator(
    queries=queries,
    corpus=corpus,
    relevant_docs=relevant_docs,
    name="medical-dev",
    accuracy_at_k=[1, 3],
    mrr_at_k=[3],
    ndcg_at_k=[3],
    precision_recall_at_k=[1, 3],
    map_at_k=[3],
)

for name in ["all-MiniLM-L6-v2", "minilm-medical/final"]:
    model = SentenceTransformer(name)
    results = evaluator(model)
    print(name, round(results[evaluator.primary_metric], 3))
```

Each line prints the model name and its primary score. Here that is NDCG at 3 (medical-dev_cosine_ndcg@3) because the largest NDCG cut off we asked for is 3. A real evaluation set needs at least a few hundred queries taken from real users. The Evaluation module covers these metrics in depth.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The open BGE and E5 embedding model families were trained in stages: contrastive pre training on large sets of text pairs followed by fine tuning on labelled retrieval data. Sentence Transformers documents the same recipe for your own data and many teams use it to adapt open models to legal or medical or support content.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that fine tunes all-MiniLM-L6-v2 on medical query and passage pairs with the current Sentence Transformers trainer API.

```python
from datasets import Dataset
from sentence_transformers import SentenceTransformer, SentenceTransformerTrainer, SentenceTransformerTrainingArguments
from sentence_transformers.sentence_transformer.losses import MultipleNegativesRankingLoss

model = SentenceTransformer("all-MiniLM-L6-v2")

train_dataset = Dataset.from_dict({
    "anchor": [
        "patient had an MI last year",
        "what is the dose of metformin for type 2 diabetes",
        "symptoms of a CVA",
        "BP is 150 by 95",
    ],
    "positive": [
        "history of myocardial infarction (heart attack)",
        "metformin dosing guidelines for type 2 diabetes mellitus",
        "signs of a cerebrovascular accident (stroke)",
        "the patient has stage 2 hypertension",
    ],
})

loss = MultipleNegativesRankingLoss(model)

args = SentenceTransformerTrainingArguments(
    output_dir="minilm-medical",
    num_train_epochs=1,
    per_device_train_batch_size=4,
    learning_rate=2e-5,
    report_to="none",
)

trainer = SentenceTransformerTrainer(model=model, args=args, train_dataset=train_dataset, loss=loss)
trainer.train()

model.save_pretrained("minilm-medical/final")
```

### 7.2 Code explanation

- The training data is a Hugging Face Dataset with an anchor column and a positive column. Column names are matched to the loss by position so anchor must come first.
- MultipleNegativesRankingLoss treats each other positive in the batch as a negative. With batch size 4 every anchor sees 1 correct and 3 wrong passages.
- SentenceTransformerTrainingArguments holds the usual Trainer settings. A small learning rate such as 2e-5 keeps the model from forgetting general language.
- trainer.train() runs the training and model.save_pretrained() writes a folder you can load later with SentenceTransformer("minilm-medical/final").
- Four pairs only show the API. Real runs use thousands of pairs. Older code used InputExample with model.fit and imported losses from sentence_transformers.losses. Sentence Transformers 6 moved losses and evaluators under sentence_transformers.sentence_transformer.

### 7.3 Best coding practices

- Build the evaluation set first and measure the base model before training anything.
- Use real user queries as anchors where you can. Synthetic questions are fine to start with but check a sample by hand.
- Add hard negatives once the basic version works.
- Keep the same similarity metric and normalisation that the base model used.
- Version the model and re embed the full corpus with it before switching search to the new vectors.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers: SentenceTransformerTrainer and many retrieval losses and evaluators.
- Hugging Face datasets for loading and storing training pairs.
- Hugging Face Transformers which the trainer is built on.
- LlamaIndex has helpers that generate synthetic question and chunk pairs from your documents for fine tuning.

### 8.2 Frameworks

The Sentence Transformers trainer is built on the Hugging Face Trainer. So mixed precision and multi GPU training and checkpointing and logging to tools like Weights and Biases all work the same way as in the deep learning course.

### 8.3 Tools

Annotation tools such as Label Studio or Argilla help people mark which chunk truly answers a question. An LLM can draft questions for each chunk to speed this up.

### 8.4 When to use each

Fine tune when your evaluation set shows a clear gap on domain queries that a stronger general model and a re ranker do not close. Skip it if you have no evaluation data yet or if your corpus changes so often that re embedding is impractical.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can significantly improve retrieval accuracy for specialized domain terminology.
- Builds on an already capable general model rather than training an embedding model from scratch.

### 9.2 Drawbacks

- Requires good training pairs which take real effort to collect or check.
- A fine tuned model may get worse on general text outside your domain.
- Every document must be re embedded after each new model version.
- Hosted embedding APIs usually cannot be fine tuned so you need an open model you can run yourself.

### 9.3 Trade-offs

Fine-tuning requires domain-specific training pairs and effort and this investment is worth it specifically when general models clearly underperform on the target domain.

![Fine-tuning requiring domain-specific training pairs being worth the effort when general models clearly underperform on the domain](../images/embedding-fine-tuning/1785788384108-772517739.png)

*This cost-benefit consideration is exactly what should guide the decision of whether to pursue embedding fine-tuning for a specific project.*

### 9.4 Common mistakes

- Fine tuning without first measuring the base model on a fixed evaluation set.
- Testing on the same pairs used for training which hides overfitting.
- Using too few or too narrow pairs so the model learns the phrasing instead of the meaning.
- Querying new vectors against an index built with the old model.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to build a held out evaluation set and measure the base model first. Fine tune only if the gap is clear. Ship the new model only if it beats the base model on that set.

### 10.2 Optimization techniques

Use MultipleNegativesRankingLoss with the largest batch size that fits in memory. Add mined hard negatives. CachedMultipleNegativesRankingLoss allows very large effective batches on small GPUs.

### 10.3 Performance recommendations

Compare base and fine tuned models on recall at 10 and NDCG at 10 with the same evaluation set. Also check a sample of general queries to make sure nothing important got worse.

---

## 11. Real Company Usage

### 11.1 BAAI

The BGE embedding models from the Beijing Academy of Artificial Intelligence are trained with contrastive pre training and then fine tuned on labelled retrieval pairs. Their FlagEmbedding repository includes scripts to fine tune BGE on your own data.

### 11.2 Microsoft

Microsoft researchers released the E5 text embedding models which were trained on large sets of weakly supervised text pairs and then fine tuned on labelled data.

### 11.3 Hugging Face

Hugging Face maintains Sentence Transformers. Its documentation and blog walk through fine tuning embedding models on custom domain data with the trainer used in this lesson.

### 11.4 Nomic

Nomic published the training code and data for its nomic-embed-text models which use the same contrastive pre training and fine tuning stages.

### 11.5 Production architecture

A typical production setup keeps an evaluation set and a training pipeline. It trains a new embedding model version and re embeds the corpus into a new index. It switches traffic only when the new index wins on evaluation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine tune a small embedding model on questions and answers from one domain such as your college's notes or a product FAQ. Measure the gain in retrieval.

### 12.2 Step-by-step implementation

- Collect 200 or more (question, correct chunk) pairs. Keep 50 aside as an evaluation set.
- Measure the base model with InformationRetrievalEvaluator on the held out set.
- Fine tune with MultipleNegativesRankingLoss on the rest.
- Measure again and compare recall at 10 and NDCG at 10.
- Re embed the corpus with the better model and try a few real queries.

### 12.3 Production-ready approach

A production ready approach versions the model and the index together. It keeps the old index running until the new one is fully built and has passed evaluation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is training on too few or too similar pairs. The model then overfits to that phrasing. Another is forgetting to re embed documents so queries from the new model search old vectors.

### 13.2 Debugging techniques

If the fine tuned model is worse check that the evaluation queries are not in the training data. Check that both models use the same pooling and normalisation. Then look at queries that got worse and see which chunks now rank above the right one.

### 13.3 Monitoring

Monitor retrieval quality on both domain and general queries after deploying a fine tuned model. Watch the score distribution too as covered in the next lesson on embedding drift.

### 13.4 Logging

Log the training pairs and fine-tuning configuration used for each model version for reproducibility.

### 13.5 Security

Training pairs often come from real support tickets or patient notes. Remove personal data before training because embeddings can leak information about the text they were trained on.

### 13.6 Cost optimization

Fine tuning a small model and keeping it can beat paying for a larger general model. Weigh that against the cost of collecting data and re embedding the corpus for each new version.

---

## 14. Summary

### 14.1 Key takeaways

- Embedding fine tuning adapts a general embedding model to your domain's language.
- It needs (anchor, positive) pairs and ideally hard negatives.
- MultipleNegativesRankingLoss with SentenceTransformerTrainer is the standard recipe.

### 14.2 Important points to remember

- Measure the base model on a held out set before and after training.
- A fine tuned model needs a full re embed of the corpus.
- The next lesson covers embedding drift: what happens when your embeddings or data change over time.

### 14.3 Quick revision

Embedding fine tuning trains a pretrained embedding model further on your own (anchor, positive) pairs so that domain terms land in the right place. Measure the base model first and fine tune only for a clear gap and re embed everything after. The next lesson covers embedding drift.

