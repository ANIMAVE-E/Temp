# Embedding Models

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embedding-models

The previous lesson covered hybrid embeddings combining dense and sparse retrieval. This lesson covers embedding models specifically the actual tools responsible for generating the embeddings covered throughout this module and how to choose one.

![Raw text converted by a pretrained model into a vector ready for similarity search](../images/embedding-models/1785844765267-71835129.png)

*This is exactly what embedding models do: they convert raw text into the vectors used throughout a RAG system.*

---

## 1. Introduction

### 1.1 What is it?

An embedding model is the specific trained tool that actually converts text into an embedding vector and choosing the right one significantly affects retrieval quality.

### 1.2 Why does it exist?

Turning text into useful vectors needs a model trained on huge numbers of text pairs so that related texts land close together. Training such a model is expensive so most teams use one that someone else has already trained. Models differ in quality, languages, maximum input length, vector size, speed and price which is why choosing one is a real decision.

### 1.3 Why should you learn it?

Choosing the right embedding model is one of the most consequential decisions in building a RAG system directly shaping retrieval quality for the entire application.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Choosing between hiring a generalist versus a specialist for a particular job depends heavily on the specific work that needs doing. Choosing an embedding model involves this same kind of decision matching the tool to the specific task and domain.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team is unsure whether to use a hosted embedding API or run an open-source model themselves. Understanding embedding models in depth helps them weigh factors like cost control and quality to make this decision deliberately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding embedding models specifically teams risk picking one arbitrarily rather than choosing based on the actual needs of their application.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding model | A trained model that converts text into embedding vectors |
| Open-source model | An embedding model that can be downloaded and run independently |
| Hosted embedding API | A service that generates embeddings remotely without local hosting |

### 3.2 Fundamental principles

Choosing an embedding model means picking from an open-source model you run yourself a hosted API model like OpenAI or Cohere or a domain-specific model tuned for a particular field.

Here are some widely used models and their key properties. Max input is the longest text the model reads. Anything longer is cut off.

| Model | Type | Dimensions | Max input | Notes |
|---|---|---|---|---|
| all-MiniLM-L6-v2 | Open source | 384 | 256 tokens | Tiny and fast. English only. Good for learning |
| all-mpnet-base-v2 | Open source | 768 | 384 tokens | Better English quality than MiniLM but slower |
| multilingual-e5-large | Open source | 1024 | 512 tokens | About 100 languages including Hindi. Needs query: and passage: prefixes |
| BGE-M3 | Open source | 1024 | 8192 tokens | Multilingual. Outputs dense, sparse and multi vector results |
| text-embedding-3-small | Hosted (OpenAI) | 1536 | 8191 tokens | Cheap general purpose model. Dimensions can be reduced |
| text-embedding-3-large | Hosted (OpenAI) | 3072 | 8191 tokens | Higher quality. Costs several times more than small |

Many models are asymmetric. They expect a short label in front of the text so they know whether it is a search query or a document. E5 models want "query: " and "passage: ". Some BGE models suggest an instruction before queries. Forgetting these prefixes quietly lowers retrieval quality. Always read the model card before using a model.

![Choosing an embedding model from open-source models run yourself hosted API models like OpenAI or Cohere or domain-specific models tuned for a field](../images/embedding-models/1785787804800-742909435.png)

*This range of options is exactly what makes choosing the right embedding model such an important deliberate decision.*

### 3.3 Important components

- The model's architecture and training data determining its overall quality and coverage.
- Its deployment format whether open-source or hosted through an API.
- Its specific strengths like language support or domain specialization.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the specific needs of the application like language domain and scale.
> - Compare candidate embedding models against these needs.
> - Test a few promising models directly on representative content and queries.
> - Select the model that best balances quality cost and practical constraints.

### 4.2 Internal processing

A good embedding model gets judged along a few key dimensions: accuracy on relevant benchmarks speed and compute cost and language and domain coverage.

![A good embedding model being judged on accuracy on relevant benchmarks speed and compute cost and language and domain coverage](../images/embedding-models/1785787806501-928027418.png)

*These dimensions are exactly what should guide a deliberate embedding model choice rather than picking one arbitrarily.*

### 4.3 Data flow

Text flows into whichever embedding model gets chosen and the resulting vectors flow into the rest of the retrieval pipeline exactly as covered throughout this module.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Existing embeddings from model A become incompatible once switching to model B since embeddings from different models are not directly comparable. This requires re-embedding the entire knowledge base after any model change.

![Existing embeddings from model A becoming incompatible when switching to model B requiring re-embedding the entire knowledge base](../images/embedding-models/1785787807912-144661839.png)

*This consequence of switching models is exactly why choosing carefully upfront matters so much since changing later has a real meaningful cost.*

### 5.2 Component interaction

- Embedding models are the concrete implementation behind every embedding type covered earlier in this module.
- Embedding dimensions covered in the next lesson is one specific property that varies significantly across different models.
- Embedding fine-tuning covered later in this module offers a way to adapt an existing model rather than switching entirely.

### 5.3 Scalability considerations

Hosted embedding APIs scale without managing infrastructure but have rate limits and charge per token. Use their batch endpoints for large backfills. Self hosted models need a GPU or a fast CPU and your own serving layer but have no per token cost which matters when you embed tens of millions of chunks or re-embed often.

### 5.4 Where it fits in production

Production teams choose an embedding model early in development since switching later requires the costly step of re-embedding an entire existing knowledge base.

---

## 6. Examples

### 6.1 Beginner example

Comparing embeddings produced by two different open-source models for the same simple sentence.

This toy example shows why vectors from two different models cannot be mixed. Model B here is just model A with its axes rotated. Inside each model the similarities are sensible. Across models they are meaningless.

```python
import numpy as np

rng = np.random.default_rng(0)

model_a = {
    "refund timeline":     np.array([0.9, 0.1, 0.0]),
    "money back schedule": np.array([0.8, 0.2, 0.1]),
    "shipping cost":       np.array([0.1, 0.9, 0.2]),
}

rotation, _ = np.linalg.qr(rng.normal(size=(3, 3)))
model_b = {text: rotation @ vec for text, vec in model_a.items()}

def cosine(a, b):
    return float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b)))

query = "refund timeline"
print("same model (B vs B):")
for text in model_b:
    print(f"  {text:<20} {cosine(model_b[query], model_b[text]):.3f}")
print("mixed models (query from A, documents from B):")
for text in model_b:
    print(f"  {text:<20} {cosine(model_a[query], model_b[text]):.3f}")
```

Output:

```text
same model (B vs B):
  refund timeline      1.000
  money back schedule  0.984
  shipping cost        0.214
mixed models (query from A, documents from B):
  refund timeline      -0.151
  money back schedule  -0.313
  shipping cost        -0.627
```

With the mixed setup even the identical text scores below zero. Real models differ far more than a rotation so mixing them breaks search in the same way.

### 6.2 Intermediate example

Testing a hosted embedding API against a self-hosted open-source model on representative domain content.

The script below compares two open models on the same small evaluation set. It uses the E5 prefixes correctly. It downloads both models the first time it runs. Replace the docs and questions with your own data to make the comparison meaningful.

```python
from sentence_transformers import SentenceTransformer

docs = [
    "Refunds for prepaid orders reach your UPI or card in 5 business days.",
    "Cash on delivery refunds need your bank account number and IFSC code.",
    "Delivery is free for orders above 499 rupees.",
]
eval_set = [
    ("When will I get my money back?", 0),
    ("What bank details do you need for a COD refund?", 1),
    ("Is shipping free?", 2),
]

candidates = {
    "all-MiniLM-L6-v2": ("", ""),
    "intfloat/multilingual-e5-small": ("query: ", "passage: "),
}

for name, (query_prefix, doc_prefix) in candidates.items():
    model = SentenceTransformer(name)
    doc_vecs = model.encode([doc_prefix + d for d in docs], normalize_embeddings=True)
    hits = 0
    for question, correct in eval_set:
        q_vec = model.encode(query_prefix + question, normalize_embeddings=True)
        if int((doc_vecs @ q_vec).argmax()) == correct:
            hits += 1
    print(f"{name:<32} dim={doc_vecs.shape[1]:<5} hit_rate@1={hits / len(eval_set):.2f}")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Companies handling sensitive data such as banks and hospitals often prefer self hosted open source embedding models over hosted APIs so confidential text never leaves their own servers. Teams serving Indian users in several languages often pick a multilingual model such as BGE-M3 or multilingual-e5 so that a question in Hindi can find a document written in English.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example comparing two different embedding models on the same text.

```python
from sentence_transformers import SentenceTransformer

model_a = SentenceTransformer("all-MiniLM-L6-v2")
model_b = SentenceTransformer("all-mpnet-base-v2")

text = "Refunds take 5 days."
embedding_a = model_a.encode(text)
embedding_b = model_b.encode(text)

print("Model A dimension:", len(embedding_a))
print("Model B dimension:", len(embedding_b))
```

Output:

```text
Model A dimension: 384
Model B dimension: 768
```

### 7.2 Code explanation

- all-MiniLM-L6-v2 produces 384 numbers per text and all-mpnet-base-v2 produces 768.
- Even if two models had the same dimension their vectors would not be comparable because each model learned its own space during training.
- all-mpnet-base-v2 is about five times larger than MiniLM so it is slower but usually more accurate on English text.

### 7.3 Best coding practices

- Choose an embedding model deliberately based on tested performance on representative content.
- Avoid mixing embeddings from different models within the same vector database.
- Apply any query and document prefixes or instructions that the model card asks for.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers and the Hugging Face Hub hosting thousands of open embedding models such as BGE, E5, GTE and Nomic Embed.
- Hosted embedding APIs from OpenAI, Cohere, Voyage AI, Google Gemini and Amazon Bedrock.
- Serving tools such as Hugging Face Text Embeddings Inference and Ollama for running open models yourself.

### 8.2 Frameworks

Most RAG frameworks support plugging in any embedding model whether open-source or hosted through a consistent interface.

### 8.3 Tools

The MTEB benchmark and its leaderboard on Hugging Face compare embedding models across many tasks and languages. Look at the retrieval score for your languages rather than the overall average and remember that leaderboard scores do not replace testing on your own data.

### 8.4 When to use each

Use a hosted API for convenience and strong general quality and a self-hosted open-source model for full control privacy or specialized domains.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A wide range of embedding models exist suited to many different needs and budgets.
- Standardized benchmarks make it possible to compare models objectively.

### 9.2 Drawbacks

- Switching models later requires re-embedding an entire existing knowledge base.
- Hosted APIs introduce a dependency on an external service's availability and pricing.

### 9.3 Trade-offs

Leaderboards rank models on standard tasks but a model that is top on average may not be best for your domain or language. Bigger models usually score higher but are slower and cost more. The practical choice is often the smallest model that passes your own evaluation.

![Standardized benchmark tasks comparing many embedding models producing a ranked leaderboard of performance](../images/embedding-models/1785787809352-929676789.png)

*This kind of leaderboard comparison is exactly how teams can make an informed evidence-based embedding model choice.*

### 9.4 Common mistakes

- Choosing an embedding model based only on popularity without testing it on the actual target domain.
- Not planning for the cost of re-embedding if a model switch becomes necessary later.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tests candidate embedding models directly on representative content before committing to one for production.

### 10.2 Optimization techniques

Consider a domain-specific or fine-tuned embedding model covered later in this module when a general-purpose model underperforms on specialized content.

### 10.3 Performance recommendations

Balance embedding quality against compute cost and latency requirements specific to the application.

---

## 11. Real Company Usage

### 11.1 Google

Google offers Gemini embedding models through the Gemini API and Vertex AI and released EmbeddingGemma a small open embedding model that can run on device.

### 11.2 OpenAI

OpenAI provides text-embedding-3-small and text-embedding-3-large which support a dimensions parameter to shorten vectors.

### 11.3 Meta

Meta AI researchers released DPR and Contriever two influential open dense retrieval models that shaped how modern embedding models are trained.

### 11.4 Cohere

Cohere offers Embed models through its API including multilingual versions that cover more than 100 languages.

### 11.5 Amazon

Amazon offers Titan Text Embeddings on Bedrock with a choice of output dimensions.

### 11.6 Microsoft

Microsoft researchers released the E5 and multilingual-e5 open embedding models which are widely used for self hosted multilingual search.

### 11.7 Production architecture

A typical production system commits to one carefully chosen embedding model early since changing later requires the significant cost of re-embedding the entire knowledge base.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare two or three embedding models directly on a small representative set of domain content.

### 12.2 Step-by-step implementation

1. Choose two or three candidate embedding models to compare.
2. Compute embeddings for a small representative set of domain documents using each model.
3. Test retrieval quality against a set of realistic queries for each model.
4. Compare results to determine which model best fits the specific application.

### 12.3 Production-ready approach

A production-ready approach documents the embedding model choice and testing process clearly supporting informed decisions if a future change is ever needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is switching embedding models without re-embedding the existing knowledge base which breaks retrieval entirely. Another is forgetting the query and passage prefixes an E5 style model expects which does not crash anything but quietly lowers quality.

### 13.2 Debugging techniques

If retrieval suddenly stops working well verify that all stored embeddings and incoming queries are using the exact same model.

### 13.3 Monitoring

Monitor embedding model version consistency across the ingestion and query pipelines.

### 13.4 Logging

Log the specific embedding model and version used for every stored vector ensuring long-term consistency.

### 13.5 Security

Consider data privacy implications carefully before sending sensitive text to a hosted embedding API.

### 13.6 Cost optimization

Weigh the ongoing cost of a hosted API against the infrastructure cost of self-hosting an open-source embedding model.

---

## 14. Summary

### 14.1 Key takeaways

- An embedding model is the specific tool that actually converts text into embeddings.
- Options range from open-source models to hosted APIs to domain-specific models.
- Switching models later requires re-embedding the entire knowledge base.

### 14.2 Important points to remember

- Choose an embedding model based on tested performance on representative content not just popularity.
- Standardized benchmarks like MTEB help compare models objectively.
- The next lesson covers embedding dimensions understanding the size of these vectors.

### 14.3 Quick revision

An embedding model is the specific trained tool responsible for converting text into embedding vectors and choosing the right one deliberately whether open-source hosted or domain-specific significantly shapes retrieval quality. The next lesson covers embedding dimensions exploring what the size of these vectors actually means and why it matters.

