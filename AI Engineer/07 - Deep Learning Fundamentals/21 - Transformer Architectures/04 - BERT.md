# BERT

*AI Engineer › Deep Learning Fundamentals › Transformer Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/bert

The previous lesson completed the three main transformer families: encoder-only decoder-only and encoder-decoder. BERT is the encoder-only model that made this family famous. Google researchers released it in October 2018 and it set new records on eleven language understanding benchmarks.

![Text with some words masked out predicted by a bidirectional encoder strong at understanding tasks as in BERT](../images/bert/1785843901595-995033451.png)

*This is exactly what BERT does: it learns by predicting masked words using context from both directions at once.*

---

## 1. Introduction

### 1.1 What is it?

BERT stands for Bidirectional Encoder Representations from Transformers. It is a stack of transformer encoder layers from the encoder-only lesson. It was pretrained on unlabelled English text with two tasks. Masked language modelling hides some words and asks the model to guess them. Next sentence prediction asks whether sentence B really follows sentence A. After pretraining the same weights are fine-tuned with a small head for each task.

| Model | Layers | Hidden size | Attention heads | Parameters |
|---|---|---|---|---|
| BERT-base | 12 | 768 | 12 | About 110 million |
| BERT-large | 24 | 1024 | 16 | About 340 million |

### 1.2 Why does it exist?

Before BERT most NLP systems were trained separately for each task with limited labelled data. Earlier pretrained models such as ELMo and GPT-1 read text left to right or combined two one-directional models. BERT showed that a deeply bidirectional encoder pretrained on about 3.3 billion words from BooksCorpus and English Wikipedia could be fine-tuned in a few hours to beat task-specific systems.

### 1.3 Why should you learn it?

BERT made pretrain then fine-tune the standard way to build language models. Its ideas live on in RoBERTa DistilBERT DeBERTa ModernBERT and in most sentence embedding models used for search and RAG. The tokenisation special tokens and attention masks you meet in BERT appear again in almost every model you will use.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Fill in the blank in this sentence: Rahul went to the ____ to withdraw cash from his account. The words before the blank are not enough. The words after it tell you the answer is bank. BERT trains itself on exactly this kind of fill in the blank task across billions of words using context on both sides.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a model with strong general language understanding that can then be quickly adapted to their specific classification or search task. BERT provides exactly this a strong pretrained foundation ready for fine-tuning.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a pretrained model like BERT every team would train a new model from scratch for each task. They would need far more labelled data and would get weaker results. BERT showed that general language knowledge can be learned once from raw text and reused.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| BERT | Bidirectional Encoder Representations from Transformers an encoder-only model released by Google in 2018 |
| Masked language modelling (MLM) | Hiding about 15 percent of input tokens and training the model to predict them |
| Next sentence prediction (NSP) | A second pretraining task that predicts whether sentence B actually follows sentence A |
| WordPiece | The subword tokeniser BERT uses with a vocabulary of about 30,000 tokens |
| [CLS] and [SEP] | Special tokens added at the start of the input and at the end of each sentence |
| Segment embeddings | Embeddings that mark whether a token belongs to sentence A or sentence B |
| Fine-tuning | Training the whole pretrained model plus a small head on labelled data for one task |

### 3.2 Fundamental principles

Masked language modelling works like this. About 15 percent of the tokens are chosen. Of those 80 percent are replaced with [MASK] 10 percent with a random token and 10 percent are left unchanged. The model must predict the original token at every chosen position. The random and unchanged cases stop the model from relying on the [MASK] symbol which never appears during fine-tuning.

![Taking a sentence and hiding a random few of its words asking the model to predict the hidden words and this forcing deep bidirectional understanding of context](../images/bert/1785773031018-112109697.png)

*This masked language modeling task is exactly what makes BERT's encoder covered in an earlier lesson learn such rich bidirectional representations.*

### 3.3 Important components

- WordPiece tokenisation plus [CLS] and [SEP] special tokens.
- Three embeddings added together for each token: token embedding learned position embedding and segment embedding.
- A stack of 12 or 24 bidirectional encoder layers.
- Pretraining heads for MLM and NSP which are replaced by a task head during fine-tuning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise text with WordPiece and add [CLS] at the start and [SEP] after each sentence.
> - Pretrain on unlabelled text with MLM and NSP.
> - For a new task add a small head such as a linear layer on the [CLS] vector for classification or on every token vector for tagging.
> - Fine-tune all weights on a labelled dataset for a few epochs with a small learning rate.
> - Use the fine-tuned model for predictions.

### 4.2 Internal processing

Every token's input vector is the sum of its token embedding its position embedding and its segment embedding. These vectors pass through the encoder layers where self-attention has no causal mask. The final vector for [CLS] is trained by NSP to summarise the pair. The final vectors for masked positions feed the MLM head which predicts a token from the 30,522 word vocabulary of the uncased model. The maximum input length is 512 tokens.

### 4.3 Data flow

During pretraining a pair of text segments with some tokens masked flows through the encoder. The MLM head predicts the masked tokens and the NSP head reads [CLS]. During fine-tuning task input flows through the same encoder into a new task head and the pretraining heads are dropped.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Pretraining lets the model learn general language understanding from huge text while fine-tuning adapts that understanding to a specific task. This two-stage process is BERT's key innovation.

![Pretraining learning general language understanding from huge text fine-tuning adapting that understanding to a specific task and this two-stage process being BERT's key innovation](../images/bert/1785773032453-490480608.png)

*This pretrain-then-fine-tune pattern popularized by BERT remains central to how nearly every modern language model is actually used today.*

### 5.2 Component interaction

- BERT is a concrete famous implementation of the encoder-only architecture covered in an earlier lesson.
- It popularized the pretrain-then-fine-tune approach used throughout modern language modeling.
- GPT covered in the next lesson is the equally famous decoder-only counterpart to BERT.

### 5.3 Scalability considerations

BERT comes in base and large sizes and smaller variants exist. DistilBERT has 6 layers and TinyBERT and MobileBERT target phones. The 512 token limit means long documents must be split into chunks. Larger later models such as RoBERTa and DeBERTa improved accuracy by training longer on more data.

### 5.4 Where it fits in production

BERT and its descendants are used for classification named entity recognition extractive question answering reranking and sentence embeddings. Fine-tuned base models are small enough to serve on a CPU.

---

## 6. Examples

### 6.1 Beginner example

Start by looking at how BERT sees text. The tokenizer adds special tokens marks the two segments and splits rare words into WordPiece subwords. This code needs only the tokenizer files.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")

enc = tokenizer("The batsman hit a boundary.", "The crowd cheered loudly.")
print(tokenizer.convert_ids_to_tokens(enc["input_ids"]))
print("token_type_ids:", enc["token_type_ids"])
print("Vocabulary size:", tokenizer.vocab_size)
print(tokenizer.tokenize("unbelievably tokenization"))
```

```text
['[CLS]', 'the', 'batsman', 'hit', 'a', 'boundary', '.', '[SEP]', 'the', 'crowd', 'cheered', 'loudly', '.', '[SEP]']
token_type_ids: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1]
Vocabulary size: 30522
['un', '##bel', '##ie', '##va', '##bly', 'token', '##ization']
```

The ## prefix marks a piece that continues the previous word. token_type_ids are the segment ids that choose the segment embedding. Sentence A gets 0 and sentence B gets 1.

### 6.2 Intermediate example

Now see how MLM training data is built. DataCollatorForLanguageModeling applies the 15 percent selection and the 80 10 10 rule. Labels are -100 everywhere except the chosen positions so the loss only counts those positions.

```python
import torch
from transformers import AutoTokenizer, DataCollatorForLanguageModeling

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
collator = DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=True, mlm_probability=0.15)

torch.manual_seed(42)
text = "Mumbai is the financial capital of India and home to the Bombay Stock Exchange which is one of the oldest stock exchanges in Asia"
batch = collator([tokenizer(text)])

input_tokens = tokenizer.convert_ids_to_tokens(batch["input_ids"][0])
for pos, label in enumerate(batch["labels"][0].tolist()):
    if label != -100:
        original = tokenizer.convert_ids_to_tokens(label)
        print(f"position {pos}: model sees {input_tokens[pos]!r} and must predict {original!r}")
print("Positions with label -100 are ignored by the loss")
```

```text
position 9: model sees 'haggard' and must predict 'home'
position 24: model sees '[MASK]' and must predict 'asia'
Positions with label -100 are ignored by the loss
```

Here one chosen token was replaced by [MASK] and another by a random word. The model still has to recover home from context. This is why BERT learns a useful vector for every token and not only for [MASK]. With a different seed or a longer text more positions are chosen.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In October 2019 Google announced that BERT models were being used in Search to better understand queries. Its example was 2019 brazil traveler to usa need a visa where the small word to changes the meaning. A bidirectional model reads that word in context instead of ignoring it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that asks pretrained BERT to fill a masked word and prints its top three guesses with probabilities. For this sentence bert-base-uncased puts paris at the top.

```python
from transformers import AutoTokenizer, AutoModelForMaskedLM
import torch

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
model = AutoModelForMaskedLM.from_pretrained("google-bert/bert-base-uncased")
model.eval()

text = "The capital of France is [MASK]."
inputs = tokenizer(text, return_tensors="pt")

with torch.no_grad():
    logits = model(**inputs).logits

mask_index = (inputs["input_ids"][0] == tokenizer.mask_token_id).nonzero(as_tuple=True)[0]
probs = torch.softmax(logits[0, mask_index], dim=-1)[0]
top = torch.topk(probs, 3)
for p, idx in zip(top.values, top.indices):
    print(tokenizer.decode(idx), round(p.item(), 3))
```

### 7.2 Code explanation

- AutoModelForMaskedLM loads BERT with its MLM head which outputs a score for every vocabulary token at every position.
- mask_index finds where the [MASK] token is in the input ids.
- Softmax over the scores at that position gives a probability for every word and topk picks the three most likely.
- This is the same task BERT solved during pretraining so no fine-tuning is needed for it.

### 7.3 Best coding practices

- Load the tokenizer and model from the same checkpoint name.
- Fine-tune with a small learning rate such as 2e-5 to 5e-5 for 2 to 4 epochs as recommended in the BERT paper.
- Pick a cased or uncased checkpoint to match your task. Named entity recognition usually benefits from cased text.
- Truncate inputs to 512 tokens or fewer and use the attention mask when batching.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides BERT checkpoints and task classes such as AutoModelForSequenceClassification AutoModelForTokenClassification and AutoModelForQuestionAnswering.
- Sentence Transformers builds sentence embedding models on BERT-style encoders.
- Multilingual BERT and MuRIL cover many languages including Hindi and other Indian languages.

### 8.2 Frameworks

The original BERT was written in TensorFlow. Today most people use the PyTorch versions on the Hugging Face Hub under the google-bert organisation.

### 8.3 Tools

The Trainer API handles fine-tuning loops and the datasets library loads labelled data. The fill-mask pipeline gives a one line way to try masked prediction.

### 8.4 When to use each

Use BERT or a newer encoder such as DeBERTa or ModernBERT for classification tagging and extractive question answering. Use a sentence embedding model rather than raw BERT vectors for semantic search.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Strong bidirectional understanding learned from unlabelled text.
- One pretrained model can be fine-tuned for many tasks with modest labelled data.
- Base model is small enough to fine-tune on a single GPU and serve on a CPU.

### 9.2 Drawbacks

- Cannot generate fluent text because it is encoder-only.
- Input is limited to 512 tokens.
- Raw BERT [CLS] vectors are poor sentence embeddings without further training.
- Later work such as RoBERTa found that NSP adds little and that BERT was undertrained.

### 9.3 Trade-offs

BERT trades generation for strong efficient understanding. For classification and search that trade is usually worth it.

### 9.4 Common mistakes

- Using BERT for a task that needs generated text such as summarisation or translation.
- Using a base checkpoint with a new head and no fine-tuning then trusting its predictions.
- Mixing an uncased tokenizer with a cased model or the other way round.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to fine-tune a pretrained BERT-family model rather than pretraining from scratch. Many teams now start from improved descendants such as DeBERTa-v3 or ModernBERT.

### 10.2 Optimization techniques

Use DistilBERT or a quantised model when latency matters. Sort inputs by length when batching to reduce padding.

### 10.3 Performance recommendations

Fine-tune on a clean representative labelled dataset and keep a held-out test set. Try a few learning rates because BERT fine-tuning can be sensitive to it.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers published BERT in 2018. In October 2019 Google said BERT was helping Search understand about one in ten English queries in the United States.

### 11.2 Hugging Face

Hugging Face released DistilBERT in 2019. Its paper reports a model 40 percent smaller and 60 percent faster than BERT-base that keeps about 97 percent of its language understanding performance.

### 11.3 Meta

Facebook AI released RoBERTa in 2019. It kept BERT's architecture but removed NSP trained on much more data with larger batches and used dynamic masking. It beat BERT on major benchmarks.

### 11.4 Google Research India

Google Research India released MuRIL in 2020. It is a BERT-style model trained on 17 Indian languages including transliterated text such as Hindi written in Latin script.

### 11.5 Sentence Transformers

Sentence-BERT from 2019 fine-tuned BERT with a siamese setup so sentence vectors can be compared with cosine similarity. The Sentence Transformers library grew from that work.

### 11.6 Microsoft

Microsoft announced in 2019 that Bing was using BERT-style transformer models to improve search results. Microsoft researchers later released DeBERTa which improved on BERT and RoBERTa.

### 11.7 Production architecture

A typical production setup fine-tunes a BERT-family model exports it to ONNX or quantises it and serves it behind an API with batching.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune bert-base-uncased to classify Indian news headlines into sports politics business and entertainment.

### 12.2 Step-by-step implementation

1. Collect or download a labelled headline dataset and split it into train and test sets.
2. Load the model with AutoModelForSequenceClassification and num_labels=4.
3. Tokenise with truncation and a max length of 64 since headlines are short.
4. Fine-tune for 3 epochs with learning rate 2e-5 using the Trainer API.
5. Report accuracy and a confusion matrix and compare with DistilBERT for speed.

### 12.3 Production-ready approach

A production-ready version saves the tokenizer and model together tracks the model version and sends low confidence predictions for human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a tokenizer that does not match the checkpoint missing truncation for long inputs and a wrong num_labels or label mapping.

### 13.2 Debugging techniques

If fine-tuning does not improve results check the label mapping lower the learning rate and confirm the training loss actually goes down. Check that the warning about newly initialised head weights only appears for the head.

### 13.3 Monitoring

Monitor accuracy on fresh labelled samples and watch the confidence distribution for drift.

### 13.4 Logging

Log input length predicted label confidence and model version for every prediction.

### 13.5 Security

Fine-tuned classifiers can be fooled by small spelling changes and may carry biases from their pretraining text. Test against adversarial inputs and check results across groups of users.

### 13.6 Cost optimization

DistilBERT or a quantised BERT on CPUs is often enough and costs far less than calling a large generative model for each classification.

---

## 14. Summary

### 14.1 Key takeaways

- BERT is an encoder-only model pretrained with masked language modelling and next sentence prediction.
- It made pretrain then fine-tune the standard approach.
- It excels at classification tagging extractive question answering and reranking.

### 14.2 Important points to remember

- MLM selects 15 percent of tokens and uses the 80 10 10 replacement rule.
- BERT-base has 12 layers and about 110 million parameters with a 512 token limit.
- The next lesson covers GPT the landmark decoder-only model.

### 14.3 Quick revision

BERT is an encoder-only model pretrained on unlabelled text with masked language modelling and next sentence prediction. It made pretrain then fine-tune the standard approach for language understanding. The next lesson covers GPT the decoder-only family built for generation.

