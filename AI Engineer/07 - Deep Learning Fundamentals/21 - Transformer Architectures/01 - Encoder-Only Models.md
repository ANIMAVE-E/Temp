# Encoder-Only Models

*AI Engineer › Deep Learning Fundamentals › Transformer Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/encoder-only-models

The previous module covered the encoder and decoder as building blocks of a transformer. This module covers real named architectures built from these blocks starting with encoder-only models specialized entirely for understanding.

![Input text processed using only an encoder stack producing strong contextual understanding](../images/encoder-only-models/1785843896354-507863802.png)

*This is exactly what encoder only models do: they use just the encoder for tasks that need deep understanding rather than generation.*

---

## 1. Introduction

### 1.1 What is it?

An encoder-only model uses just the encoder half of the transformer from the previous module. There is no decoder and no causal mask. Every token looks at every other token in both directions. The output is not new text. The output is one context-aware vector per input token. A small task head on top turns those vectors into a label or a score.

Well-known members of this family are BERT (2018) and its descendants RoBERTa and DistilBERT (2019) ELECTRA and DeBERTa (2020) and ModernBERT (2024). Most small sentence embedding models used for semantic search such as all-MiniLM-L6-v2 are also encoder-only.

### 1.2 Why does it exist?

Encoder-only models exist because many real tasks only need to understand an input. Spam filtering sentiment analysis intent detection search ranking and named entity recognition all take text in and give a label or a score out. For such tasks a decoder that writes new tokens one at a time is wasted work. Reading the whole input at once in both directions also gives better understanding than reading it only left to right.

### 1.3 Why should you learn it?

Encoder-only models are cheap fast and accurate for understanding tasks. A base sized model has around 100 million parameters and classifies a sentence in one forward pass on a CPU. Large language models are often overkill for such jobs. The embedding model inside almost every RAG system you will build later in this course is also an encoder-only model. Knowing this family helps you pick the right tool instead of sending every problem to a large chat model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A reading comprehension exam only asks questions about a passage never asking the student to write a new passage. An encoder-only model is built for exactly this kind of understanding-only task without any generation involved.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a spam detection system only needs to classify emails not generate new text. Using a full encoder-decoder model covered in the next lesson would be unnecessary overhead. An encoder-only model directly fits this understanding-only need.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without encoder-only models understanding-focused tasks would need to carry the extra complexity of a decoder they would never actually use.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Encoder-only model | A transformer variant using only the encoder stack specialised for understanding input |
| Bidirectional context | Each position uses information from tokens both before and after it |
| Contextual embedding | The output vector for a token which depends on the whole sentence around it |
| [CLS] token | A special token added at the start of the input whose final vector is often used to represent the whole sequence |
| Pooling | Turning many token vectors into one sequence vector for example by taking the [CLS] vector or the mean of all token vectors |
| Classification head | A small layer added on top of encoder output that maps vectors to task labels |

### 3.2 Fundamental principles

A full transformer covered in an earlier module is an encoder plus a decoder. An encoder-only model keeps just the encoder with no generation only deep understanding of input.

![A full transformer being an encoder plus a decoder an encoder-only model keeping just the encoder and this meaning no generation only deep understanding of input](../images/encoder-only-models/1785772774069-550999017.png)

*This deliberate simplification keeping only the understanding half is exactly what defines encoder-only models as a distinct architecture family.*

### 3.3 Important components

- The encoder covered in an earlier module providing the entire architecture.
- A task-specific head added on top of the encoder's output for the specific understanding task.
- Bidirectional self-attention covered in an earlier module letting every position see the full context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Convert the input into embeddings with positional encoding both covered in an earlier module.
> - Pass this representation through stacked encoder layers covered in an earlier module.
> - Take the resulting rich context-aware representation of the input.
> - Pass this representation through a small task-specific head to produce the final prediction.

### 4.2 Internal processing

Internally an encoder-only model processes the entire input in parallel. Self-attention has no causal mask so token 5 can attend to token 9 just as easily as to token 2. The only mask used is the padding mask from the previous lesson on attention masks. It stops real tokens from attending to padding. Each encoder layer refines every token vector and the final layer returns a tensor of shape (batch size, sequence length, hidden size). For BERT-base the hidden size is 768 and there are 12 layers.

### 4.3 Data flow

The input flows through the encoder stack and comes out as one vector per token. What happens next depends on the task. Token-level tasks such as named entity recognition put a head on every token vector and predict a tag per token. Sequence-level tasks such as sentiment or spam detection first pool the token vectors into one vector using the [CLS] vector or the mean. A single head then maps that pooled vector to a label.

| Task type | What the head reads | Example |
|---|---|---|
| Sequence classification | One pooled vector | Is this review positive or negative |
| Token classification | Every token vector | Which words are names of people or cities |
| Sentence embedding | Mean pooled vector compared with cosine similarity | Which FAQ answer matches this customer question |
| Extractive question answering | Every token vector to predict answer start and end | Find the answer span inside a passage |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Classification like determining if a review is positive or negative search like measuring how relevant a document is to a query and named entity recognition like finding words that are people or places are all understanding tasks not generation tasks.

![Classification determining if a review is positive or negative search measuring document relevance to a query named entity recognition finding words that are people or places and all being understanding tasks not generation tasks](../images/encoder-only-models/1785772775501-294939941.png)

*This wide range of understanding-focused applications is exactly what encoder-only models excel at.*

### 5.2 Component interaction

- Encoder-only models use just the encoder covered in an earlier module without a decoder.
- BERT covered in a later lesson is the most well-known encoder-only model.
- Decoder-only models covered in the next lesson take the opposite approach specializing in generation.

### 5.3 Scalability considerations

An encoder-only model needs a single forward pass per input. A generative model needs one forward pass per output token. This is the main reason encoder-only models are cheap for classification and search. Their limit is input length. Self-attention cost grows with the square of the sequence length so the original BERT accepts at most 512 tokens. Newer encoders such as ModernBERT accept 8,192 tokens. Longer documents are usually split into chunks and each chunk is encoded separately.

### 5.4 Where it fits in production

In production encoder-only models sit behind spam and abuse filters support ticket routing intent detection in chatbots search ranking and the embedding step of retrieval systems. They are popular there because they are small enough to run on a CPU and fast enough to score thousands of inputs per second on a GPU.

---

## 6. Examples

### 6.1 Beginner example

Use a pretrained encoder-only model that has already been fine-tuned for sentiment. The pipeline function hides tokenisation and the head. Here it loads DistilBERT fine-tuned on the SST-2 movie review dataset and labels two short reviews.

```python
from transformers import pipeline

classifier = pipeline("text-classification", model="distilbert/distilbert-base-uncased-finetuned-sst-2-english")

for result in classifier(["The delivery was quick and the food was hot", "Worst customer service ever"]):
    print(result["label"], round(result["score"], 3))
```

```text
POSITIVE 0.999
NEGATIVE 1.0
```

### 6.2 Intermediate example

Encoder-only models also power semantic search. A sentence embedding model turns each text into one vector and similar meanings end up close together. Here all-MiniLM-L6-v2 which is a 6 layer encoder-only model matches a user query against a small FAQ list. Notice that the query and the right answer share only a few words yet the score is high.

```python
from sentence_transformers import SentenceTransformer, util

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

docs = [
    "How to reset my UPI PIN",
    "Best biryani places in Hyderabad",
    "Steps to update KYC for a bank account",
]
query = "I forgot my UPI PIN"

doc_vecs = model.encode(docs)
query_vec = model.encode(query)
print("Vector size:", doc_vecs.shape[1])

scores = util.cos_sim(query_vec, doc_vecs)[0]
best = int(scores.argmax())
print("Best match:", docs[best])
for d, s in zip(docs, scores):
    print(f"{s.item():.3f}  {d}")
```

```text
Vector size: 384
Best match: How to reset my UPI PIN
0.791  How to reset my UPI PIN
0.018  Best biryani places in Hyderabad
0.167  Steps to update KYC for a bank account
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Search engines use encoder-only models to understand both queries and documents. Google announced in October 2019 that BERT was being used to better understand search queries. Many retrieval pipelines today first fetch candidates with a fast embedding model and then rerank the top results with a cross-encoder. A cross-encoder is an encoder-only model that reads the query and the document together and outputs one relevance score.

---

## 7. Code Implementation

### 7.1 Complete implementation

The beginner example hid every step inside pipeline. The code below does the same classification step by step and then looks inside the encoder output to show bidirectional context. The word bank gets a different vector in each sentence because the encoder reads the words around it.

```python
from transformers import AutoTokenizer, AutoModelForSequenceClassification
import torch

model_name = "distilbert/distilbert-base-uncased-finetuned-sst-2-english"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForSequenceClassification.from_pretrained(model_name)
model.eval()

reviews = ["This movie was fantastic!", "The plot was slow and boring."]
inputs = tokenizer(reviews, padding=True, return_tensors="pt")
with torch.no_grad():
    outputs = model(**inputs)

probs = torch.softmax(outputs.logits, dim=-1)
for text, p in zip(reviews, probs):
    label = model.config.id2label[int(p.argmax())]
    print(f"{text} -> {label} ({p.max().item():.3f})")
```

```text
This movie was fantastic! -> POSITIVE (1.000)
The plot was slow and boring. -> NEGATIVE (1.000)
```

```python
from transformers import AutoTokenizer, AutoModel
import torch

name = "sentence-transformers/all-MiniLM-L6-v2"
tokenizer = AutoTokenizer.from_pretrained(name)
model = AutoModel.from_pretrained(name)
model.eval()

sentences = ["I deposited cash at the bank", "We sat on the river bank", "The bank approved my loan"]
inputs = tokenizer(sentences, padding=True, return_tensors="pt")
with torch.no_grad():
    hidden = model(**inputs).last_hidden_state

print("Output shape:", tuple(hidden.shape))
bank_id = tokenizer.convert_tokens_to_ids("bank")
vecs = []
for i, ids in enumerate(inputs["input_ids"]):
    pos = ids.tolist().index(bank_id)
    vecs.append(hidden[i, pos])

print("cash bank vs river bank:", round(torch.cosine_similarity(vecs[0], vecs[1], dim=0).item(), 3))
print("cash bank vs loan bank:", round(torch.cosine_similarity(vecs[0], vecs[2], dim=0).item(), 3))
```

```text
Output shape: (3, 8, 384)
cash bank vs river bank: 0.76
cash bank vs loan bank: 0.798
```

### 7.2 Code explanation

- AutoModelForSequenceClassification loads the encoder plus a classification head. The SST-2 checkpoint already has a trained head so its labels are meaningful.
- If you load a plain checkpoint such as bert-base-uncased with num_labels=2 the head is created with random weights. Its predictions are random until you fine-tune it. Transformers prints a warning about newly initialised weights in that case.
- padding=True pads the shorter review and returns an attention mask so padding tokens are ignored.
- Softmax turns the two logits into probabilities and id2label maps the winning index to a readable label.
- In the second program AutoModel returns raw hidden states of shape (batch size, sequence length, hidden size). The two financial uses of bank are closer to each other than to the river bank. This shows that the same word gets a context-dependent vector.

### 7.3 Best coding practices

- Start from a pretrained encoder-only model and fine-tune it for your task rather than training from scratch.
- Call model.eval() and wrap inference in torch.no_grad() to switch off dropout and save memory.
- Batch many inputs together with padding=True instead of calling the model once per sentence.
- Truncate or chunk long inputs because most encoders have a fixed maximum length such as 512 tokens.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides pretrained encoder-only models such as BERT RoBERTa DistilBERT DeBERTa and ModernBERT.
- Sentence Transformers wraps encoder-only models for sentence embeddings semantic search and cross-encoder reranking.
- ONNX Runtime and similar runtimes can serve small encoders on a CPU with low latency.

### 8.2 Frameworks

PyTorch is the main framework behind most encoder-only checkpoints on the Hugging Face Hub. The Trainer API in Transformers handles fine-tuning loops for sequence and token classification so you rarely write the loop by hand.

### 8.3 Tools

Useful tools include the pipeline function for quick experiments the datasets library for loading labelled data and vector databases such as FAISS or Chroma for storing embeddings produced by an encoder.

### 8.4 When to use each

Use an encoder-only model when the output is a label a tag per token or a similarity score. Use a decoder-only or encoder-decoder model when the output must be new text such as a summary a translation or a chat reply.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Builds deep bidirectional understanding of input since every position sees the full context.
- Needs only one forward pass per input which makes it fast and cheap compared with generating text.
- Small models in the 20 to 400 million parameter range give strong accuracy on classification and search.

### 9.2 Drawbacks

- Cannot generate new text on its own unlike decoder-only or encoder-decoder models.
- Needs a task head and labelled data for fine-tuning for most tasks.
- Has a fixed maximum input length so long documents must be chunked.

### 9.3 Trade-offs

Encoder-only models trade generation capability for efficiency and strong understanding performance a trade-off well suited to classification and search-style tasks.

### 9.4 Common mistakes

- Using an encoder-only model for a task that actually requires text generation.
- Using a base checkpoint with a freshly added head and trusting its predictions without fine-tuning.
- Comparing raw [CLS] vectors of a plain BERT model for semantic similarity. Use a model trained for sentence embeddings instead.

---

## 10. Best Practices

### 10.1 Industry standards

The standard practice is to start from a pretrained encoder-only model and fine-tune it on labelled examples for the target task. For search and retrieval teams use encoders that were trained specifically to produce sentence embeddings.

### 10.2 Optimization techniques

Choose the smallest model that meets your accuracy target. Distilled models such as DistilBERT keep most of BERT's accuracy with fewer layers. Dynamic quantisation and ONNX export further reduce CPU latency.

### 10.3 Performance recommendations

Keep inputs as short as the task allows because attention cost grows with sequence length. Sort inputs by length before batching to reduce wasted padding.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced BERT in 2018. In October 2019 Google announced that BERT was being used in Search to better understand queries.

### 11.2 Hugging Face

Hugging Face released DistilBERT in 2019. It is a smaller and faster encoder-only model trained by distillation from BERT and it remains a common choice for low latency classification.

### 11.3 Meta

Facebook AI released RoBERTa in 2019 and the multilingual XLM-R in 2019. Both are encoder-only models and XLM-R is widely used for classification across many languages including Hindi.

### 11.4 Answer.AI and LightOn

Answer.AI and LightOn released ModernBERT in December 2024. It updates the encoder-only design with a longer 8,192 token context and faster attention.

### 11.5 Sentence Transformers

The Sentence Transformers project publishes encoder-only embedding models such as all-MiniLM-L6-v2. These models are among the most downloaded models on the Hugging Face Hub and are used in many semantic search and RAG systems.

### 11.6 Microsoft

Microsoft researchers released DeBERTa in 2020. It is an encoder-only model that improved on BERT and RoBERTa on language understanding benchmarks such as SuperGLUE.

### 11.7 Production architecture

A typical production setup runs a fine-tuned encoder behind an API. Requests are batched and the model is often exported to ONNX or quantised for CPU serving. Embeddings for documents are computed once and stored in a vector index.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a support ticket router that reads a customer message and assigns it to one of four teams such as payments login delivery or other. Fine-tune a small encoder-only model and measure its accuracy.

### 12.2 Step-by-step implementation

1. Collect a few hundred labelled tickets and split them into train and test sets.
2. Load distilbert-base-uncased with AutoModelForSequenceClassification and num_labels=4.
3. Tokenize the text with truncation and fine-tune with the Trainer API for a few epochs.
4. Evaluate accuracy and a confusion matrix on the test set.
5. Compare the result with an embedding plus logistic regression baseline built from a sentence embedding model.

### 12.3 Production-ready approach

A production-ready version saves the fine-tuned model and tokenizer together serves them behind a FastAPI endpoint with batching and routes low confidence predictions to a human queue.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between the tokenizer and the model checkpoint. Always load both from the same name. Another is forgetting truncation so inputs longer than 512 tokens raise an error.

### 13.2 Debugging techniques

If accuracy is poor check that the head was actually trained and that labels map correctly through id2label. If a task needs written output reconsider an encoder-decoder or decoder-only model which are covered in the next two lessons.

### 13.3 Monitoring

Monitor prediction confidence and the distribution of predicted labels over time. A sudden shift often means the incoming text has changed and the model needs retraining.

### 13.4 Logging

Log the input length the predicted label the confidence score and the model version for every prediction so errors can be traced later.

### 13.5 Security

Text classifiers can be fooled by small adversarial changes such as misspellings or extra characters. Spam and abuse filters should be tested against such inputs. Stored embeddings can leak information about the original text so protect vector stores like any other user data.

### 13.6 Cost optimization

Running an encoder-only model for understanding-only tasks is far cheaper than calling a large generative model for the same job. Quantised small encoders on CPUs are often enough.

---

## 14. Summary

### 14.1 Key takeaways

- Encoder-only models use just the encoder half of the transformer and specialise in understanding.
- They output one contextual vector per token and a task head turns these into labels or scores.
- They excel at classification named entity recognition search ranking and sentence embeddings.

### 14.2 Important points to remember

- Encoder-only models cannot generate new text on their own.
- They need one forward pass per input which makes them fast and cheap.
- BERT is the best-known example and gets its own lesson later in this module.
- The next lesson covers decoder-only models specialised for generation.

### 14.3 Quick revision

Encoder-only models use just the encoder half of the transformer specializing in deep understanding for tasks like classification and search. The next lesson covers decoder-only models that specialize in generation instead the opposite focus from what encoder-only models provide.

