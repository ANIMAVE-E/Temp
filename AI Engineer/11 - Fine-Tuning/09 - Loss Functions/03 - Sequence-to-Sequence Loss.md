# Sequence-to-Sequence Loss

*AI Engineer › Fine-Tuning › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/sequence-to-sequence-loss

The previous lesson covered causal language modeling loss, which predicts the next token within one sequence. This lesson covers sequence to sequence loss, which trains a model to turn an input sequence into a separate output sequence, such as an English sentence into Hindi or a long ticket into a short summary.

![An input sequence with the model generating an output sequence loss comparing output to the target sequence](../images/sequence-to-sequence-loss/1785864334825-395996556.png)

*This is exactly what sequence-to-sequence loss does: it compares a model's generated output sequence against a target sequence like a translation or summary.*

---

## 1. Introduction

### 1.1 What is it?

Sequence to sequence (seq2seq) loss is the average cross entropy over the tokens of the target sequence only, where each target token is predicted from the whole source sequence plus the target tokens before it. In an encoder decoder model the encoder reads the source and the decoder predicts the target; in a decoder only model the source sits in the prompt and is masked out of the loss.

### 1.2 Why does it exist?

Many useful tasks are not "continue this text" but "produce a different text from this one": translation, summarisation, question answering, rewriting and code conversion. For those you only want to reward the model for producing the right output, not for predicting the input it was given.

### 1.3 Why should you learn it?

Models such as T5, Flan-T5, BART, mBART and NLLB are trained with this loss, and the same idea, loss on the output only, is what you use when fine-tuning a decoder only LLM on prompt and response pairs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator listens to a full sentence in one language before producing the equivalent sentence in another. Sequence-to-sequence loss trains a model to do exactly this kind of full transformation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building Hindi summaries of English news articles has 30,000 article and summary pairs. They need the model to be graded only on the summary it writes, given the article. Seq2seq loss does exactly that, while plain CLM loss on the joined text would also spend effort learning to write the article.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Causal language modeling loss covered in the previous lesson treats the whole text as one sequence. Seq2seq loss splits it into a source that is only read and a target that is predicted and graded.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source sequence | The input being transformed, such as a sentence to translate |
| Target sequence | The desired output the model is trained to produce |
| Encoder decoder | An architecture where an encoder reads the source and a decoder generates the target while attending to the encoder through cross attention |
| decoder_input_ids | The target shifted right by one with a start token in front, fed to the decoder during training |
| Teacher forcing | Feeding the true previous target tokens to the decoder during training instead of its own predictions |

### 3.2 Fundamental principles

Causal loss predicts every next token of one sequence. Seq2seq loss predicts only the target tokens, each conditioned on the full source and on the earlier target tokens. In both cases the operation underneath is the cross entropy from earlier in this module, averaged over the tokens that count.

![Causal loss predicting the next token within the same sequence compared with sequence-to-sequence loss predicting a whole separate output sequence](../images/sequence-to-sequence-loss/1785864336956-892316585.png)

*This comparison is exactly why sequence-to-sequence loss suits tasks like translation where input and output are genuinely different sequences.*

### 3.3 Important components

- The source sequence, read in full by the encoder (or placed in the prompt for decoder only models).
- The target sequence, used both as labels and, shifted right, as decoder input.
- Cross entropy averaged over target tokens, with padding marked -100 so it is skipped.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The encoder reads the full source sequence once.
> - The target is shifted right with a start token to make decoder_input_ids.
> - The decoder predicts every target token in parallel, seeing the source through cross attention and only earlier target tokens through its causal mask.
> - Cross entropy is computed between those predictions and the unshifted target, skipping -100 positions, and averaged.

### 4.2 Internal processing

Training does not generate text token by token. Thanks to teacher forcing the decoder gets the true previous target tokens, so all target positions are scored in one forward pass. Generation with greedy search or beam search only happens at evaluation and inference time.

![An input sequence encoded and output generated compared to the target sequence cross-entropy loss applied across output tokens](../images/sequence-to-sequence-loss/1785864339311-449165577.png)

*This flow is exactly how sequence-to-sequence loss trains a model to transform input into a meaningfully different target output.*

### 4.3 Data flow

Typical seq2seq tasks are translation (English to Hindi), summarisation (long report to three lines), question answering with a written answer, grammar correction and converting natural language to SQL. In each case the input and output can have very different lengths.

![Common sequence-to-sequence tasks including translation from source to target language and summarization from long text to short summary](../images/sequence-to-sequence-loss/1785864340994-827708515.png)

*This is exactly the kind of task sequence-to-sequence loss is designed to train a model for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Paired examples are tokenised into input_ids for the source and labels for the target. The model builds decoder_input_ids from the labels, computes logits for every target position and returns the average cross entropy. In decoder only models the source and target are joined into one sequence and the source positions get -100 labels.

![An encoder-decoder or decoder-only model processing input and generating output loss computed over output tokens only](../images/sequence-to-sequence-loss/1785864342630-920821940.png)

*This end-to-end view is exactly how sequence-to-sequence loss fits into training a model for tasks like translation or summarization.*

### 5.2 Component interaction

- The next lesson covers token classification loss, which assigns a label to each input token instead of generating new ones.
- This connects to causal language modeling loss covered in the previous lesson; both are cross entropy, but here only the target is graded.
- It also connects to the encoder, decoder and encoder decoder model lessons from the foundation models module, which describe the architectures used here.
- BLEU and ROUGE, covered in the evaluation module, measure output quality that loss alone cannot.

### 5.3 Scalability considerations

Cost grows with both source and target length. The encoder runs once over the source; the decoder runs over the target and attends to every source position. Long documents therefore make summarisation models expensive even when the summary is short.

### 5.4 Where it fits in production

Encoder decoder models remain common for translation and summarisation, for example Meta's NLLB for translation, while decoder only LLMs are now often used for the same tasks with the prompt masked out of the loss.

---

## 6. Examples

### 6.1 Beginner example

A hand worked translation example: the decoder sees the start token and the true earlier target words, and must predict each next target word. The loss is the mean over the five target tokens, including the end of sequence token.

```python
import math

source = "my name is Ravi"
target = ["mera", "naam", "Ravi", "hai", "</s>"]
decoder_inputs = ["<start>"] + target[:-1]
p_correct = [0.50, 0.70, 0.90, 0.60, 0.95]

losses = []
for seen, label, p in zip(decoder_inputs, target, p_correct):
    loss = -math.log(p)
    losses.append(loss)
    print(f"decoder sees '{seen}' -> must predict '{label}'  p={p:.2f}  loss={loss:.3f}")

print(f"seq2seq loss for '{source}' = {sum(losses) / len(losses):.3f}")

# Output:
# decoder sees '<start>' -> must predict 'mera'  p=0.50  loss=0.693
# decoder sees 'mera' -> must predict 'naam'  p=0.70  loss=0.357
# decoder sees 'naam' -> must predict 'Ravi'  p=0.90  loss=0.105
# decoder sees 'Ravi' -> must predict 'hai'  p=0.60  loss=0.511
# decoder sees 'hai' -> must predict '</s>'  p=0.95  loss=0.051
# seq2seq loss for 'my name is Ravi' = 0.343
```

### 6.2 Intermediate example

When a decoder only LLM is fine-tuned for summarisation, the article and the summary go into one sequence and only the summary positions keep their labels. Hugging Face keeps labels aligned with input_ids and shifts them inside the model.

```python
prompt = ["Summarise:", "server", "down", "since", "9am", "users", "angry", "Summary:"]
summary = ["outage", "since", "9am", "<eos>"]

tokens = prompt + summary
labels = ["-100"] * len(prompt) + summary

for tok, lab in zip(tokens, labels):
    print(f"{tok:<11} label={lab}")

counted = sum(1 for lab in labels if lab != "-100")
print(f"{counted} of {len(tokens)} positions count towards the loss")

# Output:
# Summarise:  label=-100
# server      label=-100
# down        label=-100
# since       label=-100
# 9am         label=-100
# users       label=-100
# angry       label=-100
# Summary:    label=-100
# outage      label=outage
# since       label=since
# 9am         label=9am
# <eos>       label=<eos>
# 4 of 12 positions count towards the loss
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team fine-tunes Flan-T5 to turn long tickets into two line summaries. Validation loss keeps falling, but ROUGE stops improving after epoch three and human reviewers notice the summaries becoming generic. They keep the epoch three checkpoint, because loss alone was not tracking what they cared about.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds a tiny randomly initialised T5 (no download), lets it compute seq2seq loss from labels, shows the decoder input it builds by shifting the labels right, and checks the loss by hand.

```python
import torch
import torch.nn.functional as F
from transformers import T5Config, T5ForConditionalGeneration

torch.manual_seed(0)
config = T5Config(vocab_size=100, d_model=32, d_kv=8, d_ff=64, num_layers=2,
                  num_heads=4, decoder_start_token_id=0, pad_token_id=0, eos_token_id=1)
model = T5ForConditionalGeneration(config).eval()

source = torch.tensor([[12, 45, 67, 23, 89, 1]])
target = torch.tensor([[34, 56, 78, 1, 0, 0]])
labels = target.masked_fill(target == config.pad_token_id, -100)

with torch.no_grad():
    out = model(input_ids=source, labels=labels)

decoder_input_ids = model._shift_right(labels)
manual = F.cross_entropy(out.logits.reshape(-1, config.vocab_size), labels.reshape(-1), ignore_index=-100)

print("labels:           ", labels.tolist()[0])
print("decoder_input_ids:", decoder_input_ids.tolist()[0])
print("target tokens that count:", (labels != -100).sum().item())
print(f"loss from model(labels=...): {out.loss.item():.4f}")
print(f"manual cross entropy:        {manual.item():.4f}")

# Output:
# labels:            [34, 56, 78, 1, -100, -100]
# decoder_input_ids: [0, 34, 56, 78, 1, 0]
# target tokens that count: 4
# loss from model(labels=...): 5.2423
# manual cross entropy:        5.2423
```

### 7.2 Code explanation

- T5Config creates a very small encoder decoder model with a 100 token vocabulary so the script runs on a CPU.
- Padding in the target is replaced with -100 so it does not count; 4 of the 6 target positions count.
- model._shift_right is the internal helper T5 uses to build decoder_input_ids from labels: a start token in front and the last token dropped (any -100 is turned back into the pad id).
- Unlike causal LM loss there is no extra shift between logits and labels; logits at position i are compared directly with labels at position i.
- The manual F.cross_entropy call with ignore_index=-100 matches the model's own loss.

### 7.3 Best coding practices

- Pass labels and let the model build decoder_input_ids; do not pass both unless you know why.
- Replace target padding with -100. DataCollatorForSeq2Seq does this for you with label_pad_token_id=-100.
- For decoder only models mask every source token in labels so only the output is graded.
- Evaluate with generation (predict_with_generate in Seq2SeqTrainer) and a task metric, not only with loss.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: AutoModelForSeq2SeqLM, Seq2SeqTrainer, Seq2SeqTrainingArguments and DataCollatorForSeq2Seq.
- Fairseq: Meta's older toolkit used for many translation research models.
- Hugging Face evaluate: ready made BLEU, chrF and ROUGE metrics.

### 8.2 Frameworks

For decoder only models, TRL's SFTTrainer handles prompt and completion data and can compute loss on the completion only, which is the decoder only version of seq2seq loss.

### 8.3 Tools

BLEU, chrF and ROUGE, covered later in the evaluation module, complement the loss by scoring generated outputs against references.

### 8.4 When to use each

Use an encoder decoder model with seq2seq loss for translation or summarisation with a smaller model and plenty of paired data. Use a decoder only LLM with completion only loss when you want one general model that also does other tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Only the output is graded, which matches tasks that transform an input into a different output.
- Teacher forcing makes training fully parallel over target positions.
- The encoder sees the whole source in both directions, which helps understanding tasks.

### 9.2 Drawbacks

- Token level cross entropy does not directly measure fluency, faithfulness or factual accuracy of the whole output.
- It needs paired source and target data, which is costlier to collect than plain text.
- Teacher forcing means the model never trains on its own mistakes, which can hurt long generations.

### 9.3 Trade-offs

Seq2seq loss gives a focused signal on the output at the cost of needing paired data and separate generation based evaluation.

### 9.4 Common mistakes

- In decoder only setups, forgetting to mask the source so the model is also trained to predict the input.
- Leaving target padding as the pad id instead of -100, which teaches the model to predict padding.
- Building decoder_input_ids by hand with the wrong shift.
- Judging quality from loss without generating outputs and scoring them with BLEU, ROUGE or human review.

---

## 10. Best Practices

### 10.1 Industry standards

Teams pair seq2seq loss with generation based metrics such as BLEU or chrF for translation and ROUGE for summarisation, plus human review of a sample.

### 10.2 Optimization techniques

Clean, well aligned source and target pairs matter more than model size. Misaligned pairs teach the model to invent content, which shows up as hallucinated summaries.

### 10.3 Performance recommendations

Run generation on a fixed validation set at each checkpoint and track the task metric together with validation loss.

---

## 11. Real Company Usage

### 11.1 Google

Google's T5 paper (2019) framed every NLP task as text to text and trained an encoder decoder model with this loss. Google's 2016 neural machine translation system for Google Translate was also an encoder decoder model.

### 11.2 Google Research (origin)

Google's 2014 paper Sequence to Sequence Learning with Neural Networks (Sutskever, Vinyals and Le) introduced the encoder decoder setup this loss is named after.

### 11.3 Meta

Meta's BART is an encoder decoder model pretrained by reconstructing corrupted text, and Meta's NLLB-200 translation model, trained with seq2seq loss, covers 200 languages including many Indian ones.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras released IndicTrans2, an open encoder decoder translation model for all 22 scheduled Indian languages, trained with seq2seq loss on paired sentences.

### 11.5 Hugging Face

Hugging Face Transformers provides AutoModelForSeq2SeqLM, Seq2SeqTrainer and DataCollatorForSeq2Seq, which handle label padding, shifting and generation based evaluation.

### 11.6 Microsoft

Marian NMT, a translation framework developed largely by the Microsoft Translator team and used in its production systems, also powers many open translation models including the Helsinki-NLP opus-mt models on Hugging Face. It trains encoder decoder transformers with this loss.

### 11.7 Production architecture

A typical pipeline tokenises source and target, pads targets with -100, trains with Seq2SeqTrainer, generates on a validation set at each checkpoint and keeps the checkpoint with the best task metric.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that fine-tunes a tiny T5 to reverse or sort short number sequences and compares loss with exact match accuracy of generated outputs.

### 12.2 Step-by-step implementation

1. Create random source sequences and their targets (for example the sorted sequence).
2. Train the tiny T5 from section 7 with labels and -100 padding.
3. Every few hundred steps generate outputs with model.generate and compute exact match.
4. Plot loss and exact match together and note where they disagree.

### 12.3 Production-ready approach

In production, use DataCollatorForSeq2Seq or completion only loss, evaluate with generation and a task metric every checkpoint, and review a sample of outputs by hand.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug in decoder only setups is forgetting to mask the source, so the loss includes the input prompt. In encoder decoder setups the common bug is target padding left as the pad id.

### 13.2 Debugging techniques

When outputs are poor despite low loss, decode one batch of labels to check exactly which tokens count, then generate on a few training examples to see whether the model can at least reproduce what it trained on.

### 13.3 Monitoring

Track validation loss together with BLEU, chrF or ROUGE throughout training.

### 13.4 Logging

Log a handful of source, reference and generated outputs at every checkpoint next to the loss.

### 13.5 Security

Review paired data for personal or confidential content, since seq2seq models can copy rare phrases from targets into new outputs.

### 13.6 Cost optimization

Masking the source and padding means every unit of compute trains the model on the output you actually want.

---

## 14. Summary

### 14.1 Key takeaways

- Seq2seq loss is cross entropy over target tokens only, each predicted from the full source and earlier target tokens.
- Training uses teacher forcing with decoder_input_ids built by shifting the target right.
- Target padding and, in decoder only models, the source are masked with -100.
- It is used for translation, summarisation and other input to output tasks.

### 14.2 Important points to remember

- Let the model build decoder_input_ids from labels.
- Evaluate with generation and task metrics, not loss alone.
- In decoder only models, completion only loss is the same idea.
- The next lesson covers token classification loss, which assigns a label to each input token.

### 14.3 Quick revision

Sequence to sequence loss averages cross entropy over the target tokens only, with teacher forcing feeding the decoder the target shifted right and padding masked with -100. It powers translation and summarisation models and needs generation based metrics alongside it. The next lesson covers token classification loss, which assigns a label to each input token.

