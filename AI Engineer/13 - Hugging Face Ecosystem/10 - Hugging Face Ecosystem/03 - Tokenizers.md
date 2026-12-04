# Tokenizers

*AI Engineer › Hugging Face Ecosystem › Hugging Face Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/tokenizers

Earlier lessons covered special tokens truncation and batch tokenization through AutoTokenizer. This lesson looks at the Tokenizers library that does the real work underneath. It is written in Rust and every tokenizer you load with AutoTokenizer in Transformers 5 runs on it. You will also train a small tokenizer of your own.

![Raw text needing to become numbers a model can use Tokenizers library doing this conversion at very high speed fast consistent tokens ready for any Transformers model](../images/tokenizers/1785946537103-504832905.png)

*This is exactly what the Tokenizers library does: convert raw text into numeric tokens extremely quickly and consistently.*

---

## 1. Introduction

### 1.1 What is it?

Tokenizers is Hugging Face's open source library for turning text into token ids at high speed. Its core is written in Rust with Python bindings. A tokenizer in this library is a pipeline of five parts: a normalizer a pre-tokenizer a model (BPE WordPiece Unigram or WordLevel) a post-processor that adds special tokens and a decoder that turns ids back into text. The whole pipeline is saved as one tokenizer.json file.

### 1.2 Why does it exist?

Tokenizing a few sentences in pure Python is fine. Tokenizing millions of documents for training or thousands of requests per second in serving is not. The Rust core runs much faster and can use several CPU cores for batches. It also tracks offsets so every token knows which characters of the original text it came from.

### 1.3 Why should you learn it?

Knowing the pipeline helps you debug odd token splits explain why a model handles Hinglish or code poorly and train a tokenizer for a new domain or language. Offsets are also the basis for tasks like named entity recognition and question answering where you must map predictions back to the original text.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A post office sorting machine reads lakhs of letters a day. A clerk could read each pin code by hand but the machine does it far faster and also notes where on the envelope it read the code. The Tokenizers library is that sorting machine for text: fast and it remembers where each token came from.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A payments company in Bengaluru tokenized 40 million support messages before training a classifier. A general English tokenizer split words like autopay and UPI into many small pieces so sequences were long and training was slow. Training a domain tokenizer with the Tokenizers library cut the average token count and the same GPU budget covered more data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> AutoTokenizer hides the details. When splits look wrong or speed matters you need to know the normalizer pre-tokenizer model and post-processor inside it and how to build your own.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Normalizer | Cleans text before splitting such as lowercasing or Unicode normalisation |
| Pre-tokenizer | Splits text into rough word pieces such as on spaces and punctuation |
| Tokenization model | The algorithm that turns words into subword tokens: BPE WordPiece Unigram or WordLevel |
| Post-processor | Adds special tokens like [CLS] and [SEP] around the sequence |
| Decoder | Turns token ids back into readable text |
| tokenizer.json | One file holding the whole pipeline and vocabulary |
| Offset mapping | The start and end character positions of each token in the original text |
| is_fast | True when a Transformers tokenizer is backed by the Rust library |

### 3.2 Fundamental principles

Every tokenizer is the same five stage pipeline with different choices at each stage. BERT uses WordPiece with lowercasing. GPT-2 uses byte level BPE so it never needs an unknown token. Many multilingual models use Unigram from SentencePiece. A model must always be used with the exact tokenizer it was trained with because the ids only mean something for that vocabulary.

![A pure Python tokenizer as used conceptually in earlier tokenization lessons being simple but slower compared with the Tokenizers library written in Rust and built for very high speed](../images/tokenizers/1785946540009-477132653.png)

*This comparison shows exactly why real production systems rely on the Tokenizers library rather than a simple pure Python approach.*

### 3.3 Important components

- The Tokenizer class that holds the pipeline and runs encode and encode_batch.
- Models such as BPE and WordPiece and trainers such as BpeTrainer and WordPieceTrainer for learning a vocabulary.
- Normalizers pre-tokenizers post-processors and decoders you can mix and match.
- PreTrainedTokenizerFast in Transformers which wraps a tokenizer.json so it works with models pipelines and Trainer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The normalizer cleans the text (for example lowercases it).
> - The pre-tokenizer splits it into words and punctuation and records offsets.
> - The model splits each word into subword tokens from the vocabulary.
> - The post-processor adds special tokens and padding or truncation is applied.
> - You get input_ids attention_mask and optional offsets ready for the model.

### 4.2 Internal processing

For WordPiece the model looks for the longest vocabulary entry at the start of a word then continues with pieces marked ## until the word is covered. For BPE training starts from single characters and repeatedly merges the most frequent pair until the vocabulary reaches the target size. At encode time the learned merges are applied in order. Offsets are tracked through every stage so even after lowercasing a token still points to the right characters in the original text.

![Raw text input Tokenizers library splitting text into subword units Rust-powered and fast special tokens and padding applied covered earlier numeric token IDs ready to feed into a Transformers model](../images/tokenizers/1785946541664-253321854.png)

*This flow is exactly the practical process happening underneath AutoTokenizer every time it processes text.*

### 4.3 Data flow

Raw text enters the Rust core and an Encoding object comes back with ids tokens offsets attention mask and word ids. Transformers converts these into Python lists or PyTorch tensors. For batches the Rust core can process many texts in parallel across CPU cores.

![Why the Tokenizers library matters for real NLP performance including extremely fast Rust-powered tokenization even at large scale consistent behavior shared across the whole Transformers ecosystem and supporting training a brand new tokenizer on custom text](../images/tokenizers/1785946543341-513768282.png)

*Recognizing these benefits together is exactly why Tokenizers became the standard high-performance foundation for text processing across the ecosystem.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Your code calls AutoTokenizer. AutoTokenizer loads tokenizer.json from the Hub and creates a Rust backed tokenizer. Text goes through normalizer pre-tokenizer model and post-processor and the resulting ids go to the model. When you train your own tokenizer you build the same pipeline save tokenizer.json and wrap it with PreTrainedTokenizerFast.

![An application processing large volumes of text quickly AutoTokenizer covered earlier backed by the fast Tokenizers library underneath Rust-powered tokenization running efficiently even on large batches of text numeric tokens delivered quickly ready for the Transformers model to process](../images/tokenizers/1785946545027-794347767.png)

*This end-to-end view is exactly how the Tokenizers library supports real large-scale text processing behind the scenes.*

### 5.2 Component interaction

- It builds on the special tokens truncation and batch tokenization lessons because those settings are carried out by this library.
- It sits under AutoTokenizer in Transformers and is used by Datasets map calls during preprocessing.
- The next lesson covers Diffusers the library for image generation models whose text encoders also use tokenizers.

### 5.3 Scalability considerations

Pass lists of texts instead of looping one by one so the Rust core can batch them. With Datasets use map with batched=True. Parallelism is controlled by the TOKENIZERS_PARALLELISM environment variable. Set it to false if you see warnings about forking in DataLoader worker processes.

### 5.4 Where it fits in production

In serving tokenization runs on CPU before the model on every request. A slow tokenizer or very long inputs can add real latency so production code truncates inputs and reuses one loaded tokenizer.

---

## 6. Examples

### 6.1 Beginner example

Load the BERT tokenizer and print each token with its character offsets. Special tokens get (0 0) because they do not come from the text. Notice that tokenizers is split into token ##izer and ##s and that offsets still point at the original capitalised Fast even though BERT lowercases.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
print("Rust backed:", tokenizer.is_fast)

text = "Fast tokenizers matter."
encoding = tokenizer(text, return_offsets_mapping=True)

for token, (start, end) in zip(encoding.tokens(), encoding["offset_mapping"]):
    print(f"{token:10} {start:2}-{end:2} {text[start:end]!r}")
```

```text
Rust backed: True
[CLS]       0- 0 ''
fast        0- 4 'Fast'
token       5-10 'token'
##izer     10-14 'izer'
##s        14-15 's'
matter     16-22 'matter'
.          22-23 '.'
[SEP]       0- 0 ''
```

### 6.2 Intermediate example

Here you train a tiny BPE tokenizer from five sentences with the Tokenizers library alone. Words that appear in the corpus become single tokens. The unseen words repayment and refunded are built from learned pieces instead of becoming unknown.

```python
from tokenizers import Tokenizer, models, pre_tokenizers, trainers

corpus = [
    "upi payment failed but amount debited",
    "upi payment pending for two days",
    "refund not received for failed payment",
    "amount debited twice please refund",
    "payment successful but order not confirmed",
]

tokenizer = Tokenizer(models.BPE(unk_token="[UNK]"))
tokenizer.pre_tokenizer = pre_tokenizers.Whitespace()
trainer = trainers.BpeTrainer(vocab_size=120, special_tokens=["[UNK]", "[PAD]"], show_progress=False)
tokenizer.train_from_iterator(corpus, trainer=trainer)

print("vocab size:", tokenizer.get_vocab_size())
for sentence in ["payment debited", "repayment refunded"]:
    print(sentence, "->", tokenizer.encode(sentence).tokens)
```

```text
vocab size: 92
payment debited -> ['payment', 'debited']
repayment refunded -> ['re', 'payment', 'refund', 'ed']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a model for Indian payment support trains a WordPiece tokenizer on their own messages so terms like UPI autopay and KYC become single tokens. Shorter sequences mean more examples fit in each batch. They wrap the tokenizer with PreTrainedTokenizerFast and push it to the Hub next to the model so serving loads the same file.

---

## 7. Code Implementation

### 7.1 Complete implementation

This builds a full BERT style WordPiece tokenizer for payment support text: normalizer pre-tokenizer trainer and post-processor. It saves tokenizer.json wraps it for Transformers runs a padded batch and compares token counts with the general BERT tokenizer. Only the BERT tokenizer files are downloaded.

```python
from tokenizers import Tokenizer, models, normalizers, pre_tokenizers, processors, trainers
from transformers import AutoTokenizer, PreTrainedTokenizerFast

corpus = [
    "UPI payment failed but amount debited from my account",
    "UPI payment pending for two days please check",
    "Refund not received for the failed payment",
    "Amount debited twice for one order please refund",
    "Payment successful but order not confirmed",
    "KYC verification failed while adding bank account",
    "Unable to link my bank account for UPI autopay",
    "Autopay mandate cancelled but amount still debited",
] * 50

tokenizer = Tokenizer(models.WordPiece(unk_token="[UNK]"))
tokenizer.normalizer = normalizers.BertNormalizer(lowercase=True)
tokenizer.pre_tokenizer = pre_tokenizers.BertPreTokenizer()
trainer = trainers.WordPieceTrainer(
    vocab_size=300,
    special_tokens=["[PAD]", "[UNK]", "[CLS]", "[SEP]", "[MASK]"],
    show_progress=False,
)
tokenizer.train_from_iterator(corpus, trainer=trainer)

cls_id = tokenizer.token_to_id("[CLS]")
sep_id = tokenizer.token_to_id("[SEP]")
tokenizer.post_processor = processors.TemplateProcessing(
    single="[CLS] $A [SEP]",
    pair="[CLS] $A [SEP] $B:1 [SEP]:1",
    special_tokens=[("[CLS]", cls_id), ("[SEP]", sep_id)],
)
tokenizer.save("payments-tokenizer.json")

fast = PreTrainedTokenizerFast(
    tokenizer_file="payments-tokenizer.json",
    unk_token="[UNK]",
    pad_token="[PAD]",
    cls_token="[CLS]",
    sep_token="[SEP]",
    mask_token="[MASK]",
)

messages = ["UPI autopay debited twice", "KYC failed"]
batch = fast(messages, padding=True, return_tensors="pt")
print("our tokens:", fast.convert_ids_to_tokens(batch["input_ids"][0]))
print("shape:", tuple(batch["input_ids"].shape))
print("mask:", batch["attention_mask"].tolist())

general = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
for text in messages:
    print(f"{text!r}: ours {len(fast.tokenize(text))} tokens, bert {len(general.tokenize(text))} tokens")
```

```text
our tokens: ['[CLS]', 'upi', 'autopay', 'debited', 'twice', '[SEP]']
shape: (2, 6)
mask: [[1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 0, 0]]
'UPI autopay debited twice': ours 4 tokens, bert 9 tokens
'KYC failed': ours 2 tokens, bert 3 tokens
```

### 7.2 Code explanation

- BertNormalizer lowercases and cleans text and BertPreTokenizer splits on spaces and punctuation just like BERT.
- WordPieceTrainer learns a 300 entry vocabulary and reserves the special tokens first so [PAD] gets id 0.
- TemplateProcessing is the post-processor that wraps every sequence as [CLS] text [SEP] and handles sentence pairs too.
- PreTrainedTokenizerFast loads tokenizer.json so the tokenizer works with padding return_tensors models and Trainer.
- The comparison shows the domain tokenizer needs 4 tokens where general BERT needs 9 for the same message. The toy corpus repeats eight sentences so a real project needs far more varied text.

### 7.3 Best coding practices

- Always use the tokenizer that was trained with your model. Never swap it.
- Train a new tokenizer only when you also train a model from scratch or continue pretraining. A fine-tuned model must keep its original tokenizer.
- Pass batches of text rather than single strings in loops.
- Save tokenizer.json with the model and push both to the same Hub repo.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers wraps the Rust tokenizer in AutoTokenizer and PreTrainedTokenizerFast.
- Datasets runs tokenizers over large datasets with map(batched=True).
- tiktoken is OpenAI's separate fast BPE library used for OpenAI model token counts.
- SentencePiece is Google's library behind Unigram tokenizers in models like T5. Many of these are converted to tokenizer.json for Transformers.

### 8.2 Frameworks

Tokenization runs before any tensor framework. Transformers 5 returns PyTorch tensors with return_tensors="pt" and NumPy arrays with return_tensors="np". In Transformers 5 the old split between slow Python tokenizers and Fast classes is gone for most models: classes like BertTokenizer are already Rust backed and BertTokenizerFast is the same class so use_fast is no longer needed.

### 8.3 Tools

The Tokenizers library includes trainers for BPE WordPiece Unigram and WordLevel models. On the Hub each model repo shows its tokenizer.json and tokenizer_config.json so you can inspect the vocabulary and special tokens.

### 8.4 When to use each

Use a pretrained tokenizer with its model in almost every project. Train your own only when you pretrain a model on a new language or domain such as code legal text or a regional language with lots of unseen words.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Very fast Rust core with parallel batch encoding.
- Offsets and word ids for mapping tokens back to text.
- One tokenizer.json format shared across the whole ecosystem.
- Built in trainers for custom vocabularies.

### 9.2 Drawbacks

- A custom tokenizer is useless for an existing pretrained model because the ids no longer match its embeddings.
- Training a good tokenizer needs a large representative corpus.
- Debugging inside the Rust core is harder than reading pure Python code.

### 9.3 Trade-offs

A larger vocabulary gives shorter sequences but a bigger embedding table. A smaller vocabulary keeps the model small but splits words into more pieces. Domain tokenizers shorten your own text but may handle general text worse.

### 9.4 Common mistakes

- Using a tokenizer from one checkpoint with a model from another.
- Training a new tokenizer for a model you only want to fine-tune.
- Tokenizing one text at a time in a Python loop.
- Forgetting truncation so long inputs crash the model or slow down serving.

---

## 10. Best Practices

### 10.1 Industry standards

Ship the tokenizer with the model in the same repository and version them together. Use offsets whenever predictions must point back to positions in the original text.

### 10.2 Optimization techniques

Batch inputs use Datasets map with batched=True and num_proc for very large corpora and set truncation and max_length so outlier texts do not dominate time.

### 10.3 Performance recommendations

Load the tokenizer once and reuse it. Measure token counts on your real text because sequence length drives both model latency and cost.

---

## 11. Real Company Usage

### 11.1 BERT and WordPiece

Google's BERT used WordPiece with a vocabulary of about 30,000 tokens. The bert-base-uncased tokenizer in the beginner example is that same vocabulary served through the Tokenizers library.

### 11.2 GPT-2 and byte level BPE

OpenAI's GPT-2 introduced byte level BPE with a vocabulary of 50,257 tokens. Because it works on bytes it can encode any text without an unknown token. Many later models use the same idea.

### 11.3 Code and multilingual models

Model families trained heavily on code or many languages train their own tokenizers on that data so that indentation symbols and non Latin scripts do not explode into long sequences. Their tokenizer.json files on the Hub show the vocabulary they chose.

### 11.4 Production architecture

A typical production setup loads one tokenizer with the model at start up truncates every input to a fixed maximum length tokenizes batches together and logs token counts so cost and latency can be tracked.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a tokenizer on your own domain text and measure how much shorter your sequences become compared with a general tokenizer.

### 12.2 Step-by-step implementation

1. Collect a few thousand lines of domain text such as support chats product titles or Hinglish reviews.
2. Train a WordPiece or BPE tokenizer with the complete implementation as a template.
3. Wrap it with PreTrainedTokenizerFast and save it with save_pretrained.
4. Compare average token counts with google-bert/bert-base-uncased on a held-out sample.
5. Use offset mapping to highlight one token in the original text.

### 12.3 Production-ready approach

A production-ready approach trains on a large clean corpus checks token counts and unknown token rate on held-out text versions the tokenizer with the model and never changes the tokenizer of a model that is already trained.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a model and tokenizer from different checkpoints missing padding tokens (GPT-2 style tokenizers have no pad token by default so set tokenizer.pad_token = tokenizer.eos_token) and fork warnings from tokenizers parallelism inside DataLoader workers.

### 13.2 Debugging techniques

Print encoding.tokens() and offsets for a failing input to see exactly how it was split. Check tokenizer.is_fast and the special tokens in tokenizer_config.json. Compare token ids against the model's vocabulary size if you see index errors.

### 13.3 Monitoring

Track average and maximum token counts of production inputs. A sudden rise usually means a new kind of input such as pasted logs or a new language.

### 13.4 Logging

Log the tokenizer repo id and revision with the model version and record token counts per request for cost tracking.

### 13.5 Security

tokenizer.json is plain data and safe to load but only load tokenizers and models from repositories you trust and avoid trust_remote_code unless you have reviewed the code. Also cap input length so very long texts cannot be used to slow down your service.

### 13.6 Cost optimization

Shorter sequences cost less compute. A domain tokenizer for models you pretrain and truncation for all models are the two main levers.

---

## 14. Summary

### 14.1 Key takeaways

- Tokenizers is the Rust library behind every AutoTokenizer in Transformers 5.
- A tokenizer is a pipeline of normalizer pre-tokenizer model post-processor and decoder saved as tokenizer.json.
- Offsets map tokens back to the original text.
- You can train BPE or WordPiece tokenizers for new domains but a fine-tuned model must keep its own tokenizer.

### 14.2 Important points to remember

- Always pair a model with the tokenizer it was trained with.
- Batch texts and truncate long inputs.
- The next lesson covers Diffusers the library for image generation models.

### 14.3 Quick revision

The Tokenizers library turns text into ids quickly through a five stage pipeline and tracks offsets. You can train your own vocabulary and wrap it for Transformers. The next lesson covers Diffusers the library for image generation models.

