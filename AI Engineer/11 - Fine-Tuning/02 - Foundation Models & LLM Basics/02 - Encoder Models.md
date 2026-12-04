# Encoder Models

*AI Engineer › Fine-Tuning › Foundation Models & LLM Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/encoder-models

The previous lesson closed the introduction module with when to fine-tune and when not to. This module covers the foundation models you will actually fine-tune. It starts with encoder models which read the whole input at once and are the workhorses behind classification and search and embeddings.

![Input text processed by only an encoder stack with bidirectional context producing strong contextual understanding](../images/encoder-models/1785846771217-263951959.png)

*This is exactly what an encoder model is: it looks at the entire input at once using bidirectional context to build a rich understanding.*

---

## 1. Introduction

### 1.1 What is it?

An encoder model is a transformer made only of encoder layers. Every token can attend to every other token on both sides so each output vector describes a token in the context of the full input. BERT and RoBERTa and DeBERTa and ModernBERT are well known examples. They output vectors rather than new text.

### 1.2 Why does it exist?

Encoders exist because many tasks are about understanding a fixed input rather than writing new text: is this review positive and which words in this invoice are the amount and date and which document best matches this query. Seeing both left and right context helps a lot on these tasks and a single forward pass is fast.

### 1.3 Why should you learn it?

For fine-tuning this matters directly. A small encoder fine-tuned on a few thousand labelled examples often matches or beats a large chat model on a narrow classification task at a tiny fraction of the cost. Embedding models and rerankers used in RAG are also mostly encoders that you may fine-tune later in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An examiner checking an answer sheet reads the whole answer before giving marks. They can look back at the first line after reading the last one. A student writing an answer in the exam hall can only build on what is already written. An encoder is the examiner. A decoder which is the next lesson is the student.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce company gets 3 lakh customer messages a day in English and Hinglish and must route each to one of 25 teams. Calling a large chat model for each message is slow and costly. A fine-tuned encoder classifier processes thousands of messages a second on a single GPU and reaches high accuracy because it reads each message in full context.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Deep Learning Fundamentals part of this course built the transformer and its encoder block. This lesson looks at encoder only models from a fine-tuning point of view: how they are pretrained and what heads you add and which tasks they suit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bidirectional attention | Each token attends to tokens on both its left and right |
| Masked language modelling | The pretraining task where some input tokens are hidden and the model predicts them. BERT masked 15 percent of tokens |
| [CLS] token | A special first token whose final vector is often used as a summary of the whole input |
| Classification head | A small layer added on top of the encoder that maps vectors to task labels |
| Token classification | Predicting a label for every token such as named entity tags |
| Embedding model | An encoder fine-tuned so that similar texts get nearby vectors for search |
| Max sequence length | The longest input the model accepts. Classic BERT takes 512 tokens and ModernBERT takes 8,192 |

### 3.2 Fundamental principles

An encoder sees the whole input at once while a decoder sees only earlier tokens at each position. Because of this an encoder is pretrained by filling in masked words using both sides rather than by predicting the next word. That makes it strong at understanding but it has no natural way to generate long text.

![An encoder model seeing the whole input at once compared with a decoder model seeing only what came before](../images/encoder-models/1785846776383-421459902.png)

*This comparison is exactly why encoder models suit understanding tasks so well: full context at every position.*

### 3.3 Important components

- Bidirectional self-attention layers that let every token see every other token.
- A pretraining objective such as masked language modelling or ELECTRA style replaced token detection.
- A task head added during fine-tuning: sequence classification or token classification or a pooling layer for embeddings.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The tokenizer splits the text into tokens and adds special tokens such as [CLS] and [SEP].
> - Each token is turned into a vector and position information is added.
> - Each encoder layer lets every token attend to all tokens in both directions and then applies a feed forward network.
> - The final layer gives one context aware vector per token.
> - A task head uses these vectors: the [CLS] vector or a mean of all vectors for classification and embeddings or every token vector for tagging.

### 4.2 Internal processing

The input goes through the encoder in one pass with no step by step loop. All token vectors are computed together which is why encoders are fast for classification and embedding at scale.

![A full sentence given at once every token attending to every other token producing a rich representation used for understanding](../images/encoder-models/1785846774797-948643304.png)

*This flow is exactly the standard encoder model pattern building deep understanding from the complete input.*

### 4.3 Data flow

Common fine-tuning targets for encoders are sentiment and intent and topic classification and named entity recognition and sentence embeddings for semantic search and cross-encoder rerankers that score a query and a document together.

![Encoder model strengths in classification search and retrieval and understanding tasks](../images/encoder-models/1785846773094-494813874.png)

*This is exactly where encoder models shine: tasks that need deep understanding rather than open-ended generation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Text enters the tokenizer then a stack of bidirectional encoder layers then a task head. During fine-tuning the head is new and the encoder layers start from pretrained weights and are updated with a small learning rate.

![Input text passing through an encoder stack with bidirectional self attention producing a contextual output representation](../images/encoder-models/1785846777905-777239486.png)

*This end-to-end view is exactly how encoder models fit within the broader foundation models landscape covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers decoder models which generate text one token at a time and are the base of chat LLMs.
- This builds on transformer-architecture and encoder-only-models and bert from the Deep Learning Fundamentals part of this course.
- The attention-mechanism lesson later in this module looks closely at the operation that makes both encoders and decoders work.

### 5.3 Scalability considerations

Encoders are small compared with chat LLMs. BERT base has about 110 million parameters and fits easily on one GPU so it can be fine-tuned in minutes and served cheaply at high volume. The main limit is input length since classic BERT style models cut input at 512 tokens.

### 5.4 Where it fits in production

In production encoders power intent routing and moderation and spam detection and the embedding and reranking steps of RAG pipelines.

---

## 6. Examples

### 6.1 Beginner example

Fine-tune DistilBERT on 5,000 labelled product reviews to predict positive or negative. With the Transformers library this is AutoModelForSequenceClassification plus Trainer and runs in minutes on one GPU.

### 6.2 Intermediate example

Fine-tune an embedding model with sentence-transformers on pairs of customer questions and the help articles that answered them. Search results in your RAG system improve because the vectors now reflect your domain.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An Indian bank fine-tunes a multilingual encoder on 40,000 labelled complaints in English and Hindi to route them to the right department. The model runs on CPU servers within the bank's own data centre which keeps customer data in house and costs far less than calling a hosted chat model for each complaint.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable example below builds a tiny BERT classifier from a config with no download. It shows the output shapes and proves that the encoder is bidirectional: changing the last word changes the vector of the first word.

```python
import torch
from transformers import BertConfig, BertForSequenceClassification

torch.manual_seed(0)
config = BertConfig(
    vocab_size=1000, hidden_size=64, num_hidden_layers=2,
    num_attention_heads=4, intermediate_size=128, num_labels=2,
)
model = BertForSequenceClassification(config).eval()

sentence_a = torch.tensor([[101, 11, 12, 13, 14, 102]])
sentence_b = torch.tensor([[101, 11, 12, 13, 99, 102]])

with torch.no_grad():
    out_a = model(sentence_a, output_hidden_states=True)
    out_b = model(sentence_b, output_hidden_states=True)

first_word_a = out_a.hidden_states[-1][0, 1]
first_word_b = out_b.hidden_states[-1][0, 1]

print("Hidden state shape:", tuple(out_a.hidden_states[-1].shape))
print("Logits shape:", tuple(out_a.logits.shape))
print("Changing the LAST word changed the FIRST word's vector:",
      not torch.allclose(first_word_a, first_word_b))
```

```text
Hidden state shape: (1, 6, 64)
Logits shape: (1, 2)
Changing the LAST word changed the FIRST word's vector: True
```

### 7.2 Code explanation

- BertConfig builds a 2 layer encoder with 64 dimensional vectors so it runs instantly. A real model would be loaded with from_pretrained such as bert-base-uncased.
- BertForSequenceClassification adds a classification head with num_labels=2 so the logits have shape 1 by 2.
- Token ids 101 and 102 are the [CLS] and [SEP] ids in the BERT vocabulary. The two sentences differ only in their last real word.
- hidden_states[-1] holds one 64 dimensional vector per token. Position 1 is the first real word after [CLS].
- The first word's vector changes when only the last word changes. That is bidirectional attention at work. The next lesson runs the same test on a decoder.

### 7.3 Best coding practices

- Use the tokenizer that matches the model checkpoint and set truncation and a max length that fits your data.
- Fine-tune with a small learning rate around 2e-5 to 5e-5 for 2 to 4 epochs as a starting point.
- For embeddings use a model trained for embeddings such as a sentence-transformers model rather than raw BERT [CLS] vectors.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for BERT and RoBERTa and DeBERTa and ModernBERT with ready classification and token classification heads.
- sentence-transformers for training and using embedding models and cross-encoder rerankers.

### 8.2 Frameworks

The Transformers Trainer and the sentence-transformers trainer handle batching and evaluation and saving so a fine-tuning script stays short.

### 8.3 Tools

ONNX Runtime and quantisation tools make encoder inference fast on CPU which is common for high volume classification.

### 8.4 When to use each

| Task | Encoder | Decoder LLM |
|---|---|---|
| Classify lakhs of messages a day | Best fit: fast and cheap | Works but slow and costly |
| Search embeddings and reranking | Best fit | Possible with special embedding models |
| Named entity tagging | Best fit | Possible with prompting |
| Write replies or summaries | Not suitable | Best fit |
| New task with no labelled data | Needs labels first | Best fit with prompting |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Bidirectional context gives strong understanding of the full input.
- Small size makes fine-tuning quick and serving cheap.
- One forward pass per input so latency is low and predictable.

### 9.2 Drawbacks

- They cannot generate free text in a natural way.
- Classic models accept only 512 tokens so long documents must be split.
- They need labelled data for each new task while a chat LLM can try a task from a prompt alone.

### 9.3 Trade-offs

Encoders trade the ability to generate text for fast and accurate understanding of a fixed input.

### 9.4 Common mistakes

- Feeding long documents without noticing that everything after 512 tokens was cut off.
- Using a large chat model for a high volume classification task that a fine-tuned encoder handles better and cheaper.
- Using raw [CLS] vectors from plain BERT as search embeddings without embedding training.

---

## 10. Best Practices

### 10.1 Industry standards

A common practice is to fine-tune an encoder for any stable high volume classification or tagging task and to use a decoder LLM for generation or for tasks with no labelled data.

### 10.2 Optimization techniques

Start with a small model such as DistilBERT or a small ModernBERT and only move to a larger model if accuracy falls short.

### 10.3 Performance recommendations

For Indian language text pick a multilingual or Indic model such as XLM-RoBERTa or MuRIL or IndicBERT rather than an English only model.

---

## 11. Real Company Usage

### 11.1 Google

Google released BERT in 2018 and announced in 2019 that BERT was being used to better understand search queries in Google Search.

### 11.2 OpenAI

OpenAI's CLIP released in 2021 uses a text encoder and an image encoder trained together so that matching images and captions get nearby vectors. It is a well known example of encoders used for embeddings.

### 11.3 Meta

Meta AI released RoBERTa in 2019 which improved on BERT by training longer on more data and dropping next sentence prediction. It also released XLM-RoBERTa which covers about 100 languages including Hindi and Bengali and Tamil.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras released IndicBERT which is pretrained on Indian languages. It is a common starting point for fine-tuning classifiers on Indian language text.

### 11.5 Amazon

Amazon Bedrock offers embedding models such as Amazon Titan Text Embeddings and Cohere Embed which turn text into vectors for semantic search. This is the job encoder style models usually do inside RAG systems.

### 11.6 Microsoft

Microsoft Research released DeBERTa in 2020 which uses disentangled attention and was among the top models on the SuperGLUE language understanding benchmark at the time.

### 11.7 Production architecture

A typical production system uses one fine-tuned encoder for routing or moderation and an encoder based embedding model and reranker for RAG and a decoder LLM only for writing the final answer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small encoder to classify support messages into intents and compare it with a prompted chat model on cost and speed.

### 12.2 Step-by-step implementation

1. Collect or write 500 labelled messages across 5 intents and split them into train and test.
2. Fine-tune distilbert-base-uncased with AutoModelForSequenceClassification and Trainer.
3. Measure accuracy and messages per second on the test set.
4. Run the same test set through a prompted chat model and compare accuracy and latency and cost.

### 12.3 Production-ready approach

A production ready approach exports the fine-tuned encoder to an optimised runtime and keeps the tokenizer and label map versioned with the model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is silent truncation. Inputs longer than the max length are cut and the label depends on text the model never saw. Check how many inputs exceed the limit.

### 13.2 Debugging techniques

When a fine-tuned classifier underperforms look at the confusion matrix to find which labels are mixed up and check those examples for label noise.

### 13.3 Monitoring

Track accuracy on a weekly labelled sample and the share of low confidence predictions since real messages drift over time.

### 13.4 Logging

Log the predicted label and confidence and model version for each input so mistakes can be reviewed and turned into new training data.

### 13.5 Security

Classifiers can be fooled by adversarial spelling such as spaced out abusive words. Add such examples to training data and keep a fallback rule for high risk categories.

### 13.6 Cost optimization

Encoders are often 10 to 100 times smaller than chat LLMs so moving a high volume classification task from a prompted LLM to a fine-tuned encoder can cut serving cost sharply.

---

## 14. Summary

### 14.1 Key takeaways

- Encoder models read the whole input with bidirectional attention and output vectors rather than text.
- They are pretrained with masked language modelling and fine-tuned with a small task head.
- They suit classification and tagging and embeddings and reranking at high volume.

### 14.2 Important points to remember

- Use an encoder for stable high volume understanding tasks and a decoder for generation.
- Watch the max sequence length.
- The next lesson covers decoder models.

### 14.3 Quick revision

Encoder models read the full input with bidirectional attention and are fine-tuned with small heads for classification and tagging and embeddings. They are small and fast and cannot naturally generate text. The next lesson covers decoder models.

