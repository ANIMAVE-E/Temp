# BART

*AI Engineer › Deep Learning Fundamentals › Transformer Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/bart

The previous lesson covered T5 which frames every task as text to text. BART closes this module. It is also an encoder-decoder model but it is pretrained differently. It learns by repairing text that has been damaged on purpose.

![Corrupted or shuffled text reconstructed by an encoder decoder a denoising pretraining approach as in BART](../images/bart/1785843906506-382246186.png)

*This is exactly what BART does: it learns by reconstructing text that has been deliberately corrupted.*

---

## 1. Introduction

### 1.1 What is it?

BART stands for Bidirectional and Auto-Regressive Transformer. Facebook AI researchers introduced it in 2019. It is a standard encoder-decoder transformer. The encoder reads text in both directions like BERT and the decoder writes text left to right like GPT. It is pretrained as a denoising autoencoder. Clean text is corrupted and the model must output the original clean text.

| Model | Encoder and decoder layers | Hidden size | Parameters |
|---|---|---|---|
| bart-base | 6 and 6 | 768 | About 140 million |
| bart-large | 12 and 12 | 1024 | About 400 million |

### 1.2 Why does it exist?

BERT is strong at understanding but cannot generate text easily. GPT generates well but reads only left to right. BART puts a BERT-like encoder and a GPT-like decoder together. Its denoising pretraining teaches both halves at once. The encoder learns to understand damaged input and the decoder learns to write fluent full text. This makes it a natural fit for summarisation and other tasks where the output is a rewritten version of the input.

### 1.3 Why should you learn it?

BART checkpoints are still widely used. bart-large-cnn is a common summarisation baseline and bart-large-mnli powers the popular zero-shot classification pipeline in Hugging Face. The idea of learning by repairing corrupted text also appears in many later models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An editor practicing by reading intentionally scrambled or partially erased drafts then reconstructing the coherent original version develops skills useful for both understanding messy input and producing clean output. BART trains itself through this same kind of reconstruction practice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a summarization system needs a model that both deeply understands the source document and can generate a fluent coherent summary. BART is specifically designed to combine these two strengths together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a model like BART teams had to choose between an encoder like BERT that understands well but cannot write and a decoder like GPT that writes well but reads only one way. BART gives a single pretrained model that does both and can be fine-tuned for summarisation translation or question answering.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| BART | Bidirectional and Auto-Regressive Transformer an encoder-decoder model pretrained by denoising |
| Denoising autoencoder | A model trained to rebuild clean input from a corrupted version |
| Token masking | Replacing random tokens with a mask token as in BERT |
| Token deletion | Removing random tokens so the model must find where something is missing |
| Text infilling | Replacing a span of several tokens with a single mask token so the model must also guess how many tokens are missing |
| Sentence permutation | Shuffling the order of sentences in a document |
| Document rotation | Rotating the document to start at a random token so the model must find the real start |

### 3.2 Fundamental principles

BART is pretrained by taking clean text corrupting it and asking the model to rebuild the original. The paper tried five kinds of corruption. Text infilling together with sentence permutation gave the best results and was used for the final large model. Unlike BERT the loss is computed on the whole rebuilt text and not only on masked positions.

![Taking clean text and deliberately corrupting it like shuffling or deleting words asking the model to reconstruct the original clean text and this combining understanding corruption with generating fixes](../images/bart/1785773294663-465643673.png)

*This reconstruction task is exactly what trains BART's encoder to understand corrupted input and its decoder to generate clean coherent output.*

### 3.3 Important components

- A bidirectional encoder that reads the corrupted input.
- An autoregressive decoder that writes the clean text using cross-attention over the encoder output.
- The same byte-level BPE tokeniser family as GPT-2 and learned position embeddings with a limit of 1,024 tokens.
- A noising function used only during pretraining.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take clean training text and corrupt it with text infilling and sentence permutation.
> - Pass the corrupted text through the encoder.
> - Train the decoder to output the original clean text with a cross-entropy loss on every token.
> - After pretraining fine-tune the whole model on a task such as summarisation where the input is the article and the target is the summary.

### 4.2 Internal processing

The encoder never sees the clean text and must infer what was removed or moved. The decoder is trained with teacher forcing on the full clean sequence. Because text infilling replaces a whole span with one mask token the decoder must decide how many words to generate for each gap. This is closer to real generation than predicting one token per mask as in BERT.

### 4.3 Data flow

Corrupted text flows into the encoder. Its output flows into every decoder layer through cross-attention. The decoder produces the full clean text token by token. During fine-tuning the input is a task source such as an article and the decoder produces the task target such as a summary.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

BERT provides the idea of a bidirectional encoder and GPT provides the idea of an autoregressive decoder. BART joins them into one encoder-decoder model and trains both halves together with denoising.

![BERT providing a bidirectional encoder for understanding GPT providing an autoregressive decoder for generation and BART combining both into one encoder-decoder model](../images/bart/1785773296153-293757118.png)

*This direct combination of BERT's and GPT's core strengths is exactly what makes BART such a versatile well-rounded architecture for tasks needing both understanding and generation.*

### 5.2 Component interaction

- BART's encoder works like BERT and its decoder works like GPT.
- Like T5 it is an encoder-decoder model but it uses a different corruption scheme and no task prefixes.
- This is the last lesson on specific architectures. The next module covers transfer learning starting with pretraining.

### 5.3 Scalability considerations

BART comes in base and large sizes. Its input is limited to 1,024 tokens so long documents must be chunked or handled by long input variants. mBART in 2020 applied the same denoising recipe to text in 25 languages and was then fine-tuned for translation.

### 5.4 Where it fits in production

BART is used for abstractive summarisation zero-shot classification through the MNLI checkpoint and text rewriting tasks where a small fine-tuned model is enough.

---

## 6. Examples

### 6.1 Beginner example

Here are the corruption types from the BART paper applied to a short text. Read each line and imagine being asked to rebuild the original from it.

```python
import random

random.seed(7)
text = "Priya opened a savings account. She deposits money every month. Her balance grows slowly."
words = text.split()

def token_masking(words, p=0.3):
    return " ".join("<mask>" if random.random() < p else w for w in words)

def token_deletion(words, p=0.3):
    return " ".join(w for w in words if random.random() >= p)

def text_infilling(words, start, length):
    return " ".join(words[:start] + ["<mask>"] + words[start + length:])

def sentence_permutation(text):
    sentences = [s.strip() + "." for s in text.split(".") if s.strip()]
    random.shuffle(sentences)
    return " ".join(sentences)

print("Original        :", text)
print("Token masking   :", token_masking(words))
print("Token deletion  :", token_deletion(words))
print("Text infilling  :", text_infilling(words, start=6, length=3))
print("Sentence shuffle:", sentence_permutation(text))
```

```text
Original        : Priya opened a savings account. She deposits money every month. Her balance grows slowly.
Token masking   : Priya <mask> a <mask> account. She <mask> money <mask> month. <mask> <mask> grows slowly.
Token deletion  : a savings account. She deposits every grows slowly.
Text infilling  : Priya opened a savings account. She <mask> month. Her balance grows slowly.
Sentence shuffle: She deposits money every month. Her balance grows slowly. Priya opened a savings account.
```

In text infilling the three words deposits money every became a single . The model is not told how many words are missing. In token deletion there is no marker at all so the model must also find where words were removed.

### 6.2 Intermediate example

Now see the training step itself. The tiny BART below is built from a config with random weights so it runs without a download. The encoder reads 5 corrupted tokens and the decoder is trained to output all 7 clean tokens. Passing labels makes the model shift them right for the decoder input and compute the loss.

```python
import torch
from transformers import BartConfig, BartForConditionalGeneration

torch.manual_seed(0)
config = BartConfig(vocab_size=200, d_model=64, encoder_layers=2, decoder_layers=2,
                    encoder_attention_heads=4, decoder_attention_heads=4,
                    encoder_ffn_dim=128, decoder_ffn_dim=128, max_position_embeddings=64)
model = BartForConditionalGeneration(config)

clean = torch.tensor([[0, 45, 67, 12, 89, 23, 2]])
corrupted = torch.tensor([[0, 45, 3, 23, 2]])

out = model(input_ids=corrupted, labels=clean)
print("Encoder reads:", corrupted.shape[1], "tokens")
print("Decoder predicts:", tuple(out.logits.shape))
print("Reconstruction loss:", round(out.loss.item(), 3))
out.loss.backward()
print("Gradients reach the encoder:", model.model.encoder.layers[0].self_attn.q_proj.weight.grad is not None)
```

```text
Encoder reads: 5 tokens
Decoder predicts: (1, 7, 200)
Reconstruction loss: 5.26
Gradients reach the encoder: True
```

The loss is about 5.3 which is close to log of 200. That is what an untrained model scores when it guesses evenly over 200 tokens. Pretraining pushes this loss down over billions of sentences. Gradients flow into the encoder too so both halves learn together.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Hugging Face's zero-shot classification pipeline commonly uses facebook/bart-large-mnli. It is BART fine-tuned on the MNLI dataset. The pipeline turns each candidate label into a hypothesis such as This example is about payments and asks the model whether the text supports it. Teams use this to sort support tickets into categories without any labelled training data.

```python
from transformers import pipeline

classifier = pipeline("zero-shot-classification", model="facebook/bart-large-mnli")

result = classifier(
    "My UPI payment failed but the money was debited from my account",
    candidate_labels=["payments", "delivery", "login problem", "refund request"],
)
print(result["labels"][0], round(result["scores"][0], 3))
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete summarisation example with bart-large-cnn which is BART-large fine-tuned on the CNN and DailyMail news dataset. The summary depends on the checkpoint and settings so run it to see the result.

```python
from transformers import AutoTokenizer, AutoModelForSeq2SeqLM

tokenizer = AutoTokenizer.from_pretrained("facebook/bart-large-cnn")
model = AutoModelForSeq2SeqLM.from_pretrained("facebook/bart-large-cnn")

article = (
    "Indian Railways announced on Monday that it will add 50 new Vande Bharat trains over the next year. "
    "The trains will connect smaller cities to major hubs and cut travel time by up to 30 percent on some routes. "
    "Officials said the coaches will be built at the Integral Coach Factory in Chennai. "
    "Ticket prices will be similar to existing Vande Bharat services and bookings will open a month before each launch."
)
inputs = tokenizer(article, return_tensors="pt", max_length=1024, truncation=True)
summary_ids = model.generate(**inputs, num_beams=4, min_length=15, max_new_tokens=60, no_repeat_ngram_size=3)

print(tokenizer.decode(summary_ids[0], skip_special_tokens=True))
```

### 7.2 Code explanation

- bart-large-cnn is BART-large fine-tuned for news summarisation.
- truncation=True with max_length=1024 keeps the article within BART's position limit.
- num_beams=4 keeps four candidate summaries at each step and no_repeat_ngram_size=3 blocks repeated three word phrases.
- This checkpoint's saved generation settings ask for a minimum length of 56 tokens. Setting min_length=15 here keeps it below max_new_tokens so the two limits do not conflict on a short article.
- The output is abstractive. It can use new wording rather than only copying sentences.

### 7.3 Best coding practices

- Start from a checkpoint already fine-tuned for your task such as bart-large-cnn for news or bart-large-xsum for one sentence summaries.
- Check the generation settings saved with a checkpoint and override min and max length for your inputs.
- Chunk documents longer than 1,024 tokens and summarise each chunk.
- Evaluate on your own domain because news-trained models may not suit legal or medical text.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides BART mBART and fine-tuned checkpoints such as bart-large-cnn bart-large-xsum and bart-large-mnli.
- Fairseq is the original library used to develop and train BART.

### 8.2 Frameworks

PyTorch is the main framework for BART. The Seq2SeqTrainer handles fine-tuning and pipeline offers summarization and zero-shot-classification tasks for quick use.

### 8.3 Tools

ROUGE is the standard automatic metric for summaries. Human review is still needed to catch summaries that are fluent but not faithful to the source.

### 8.4 When to use each

Use BART for summarisation rewriting and zero-shot classification with a small model. Use T5 or Flan-T5 when you want one model for many prefixed tasks. Use a large decoder-only model for open-ended chat.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Bidirectional encoder plus fluent autoregressive decoder in one model.
- Denoising pretraining suits tasks where the output rewrites the input.
- Mature fine-tuned checkpoints exist for summarisation and zero-shot classification.

### 9.2 Drawbacks

- Input limit of 1,024 tokens.
- Abstractive summaries can include facts that are not in the source.
- Newer large decoder-only models often write better summaries though at much higher cost.

### 9.3 Trade-offs

BART trades a more complex pretraining setup for a model that is good at both reading and rewriting. For summarisation on a budget that trade is still useful.

### 9.4 Common mistakes

- Using the base pretrained BART for summarisation without fine-tuning.
- Ignoring the saved generation settings of a checkpoint and getting summaries that are too long or cut off.
- Feeding long documents without chunking so the end is silently truncated.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to start from a task-fine-tuned BART checkpoint and fine-tune further on in-domain pairs when needed.

### 10.2 Optimization techniques

Use distilled variants such as distilbart-cnn when latency matters. Tune beam size and length limits since they drive both quality and speed.

### 10.3 Performance recommendations

Fine-tune on domain-specific document and summary pairs when the general checkpoint does not suit your content.

---

## 11. Real Company Usage

### 11.1 Meta

Facebook AI released BART in 2019 and mBART in 2020 through the Fairseq library.

### 11.2 Hugging Face

Hugging Face uses facebook/bart-large-mnli as a common model for its zero-shot classification pipeline and its team released distilled DistilBART summarisation checkpoints.

### 11.3 Summarisation research

bart-large-cnn and bart-large-xsum became standard baselines in summarisation papers after BART reported strong ROUGE scores on CNN DailyMail and XSum.

### 11.4 Multilingual translation

mBART-50 extended the recipe to 50 languages including Hindi Bengali Tamil and other Indian languages and is used as a starting point for translation fine-tuning.

### 11.5 Startups and small teams

Small teams often use BART checkpoints to add summaries or ticket tagging without paying for a large hosted model because the model runs on a single GPU or even a CPU.

### 11.6 Google

Google's PEGASUS from 2020 is another encoder-decoder summarisation model. It removes whole sentences during pretraining and is often compared with BART on the same summarisation benchmarks.

### 11.7 Production architecture

A typical production setup runs a fine-tuned BART summariser behind an API with batching and chunking and stores summaries next to the source documents.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a support ticket summariser and tagger using two BART checkpoints.

### 12.2 Step-by-step implementation

1. Collect 50 real or synthetic support tickets.
2. Summarise each ticket with bart-large-cnn and compare against a short human summary using ROUGE.
3. Tag each ticket with bart-large-mnli zero-shot classification using four labels.
4. Check accuracy of the tags by hand and fine-tune if needed.

### 12.3 Production-ready approach

A production-ready version limits summary length checks summaries against the source for missing or invented facts and routes low confidence tags to a person.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using the base pretrained BART checkpoint for summarisation. It was only trained to rebuild corrupted text so its output often just copies the input.

### 13.2 Debugging techniques

If summaries are poor check the checkpoint name the generation settings and whether the input was truncated. Print the token count of each input.

### 13.3 Monitoring

Monitor ROUGE on a fixed test set and review a sample of summaries by hand each week.

### 13.4 Logging

Log input length truncation flag generation settings and the summary for every request.

### 13.5 Security

Summaries can state facts that are not in the source. For financial legal or medical content show the source next to the summary and keep human review.

### 13.6 Cost optimization

bart-large is far cheaper to run than a large hosted model. Distilled checkpoints and shorter beams cut cost further.

---

## 14. Summary

### 14.1 Key takeaways

- BART is an encoder-decoder model with a BERT-like encoder and a GPT-like decoder.
- It is pretrained as a denoising autoencoder with text infilling and sentence permutation.
- It excels at summarisation and powers a popular zero-shot classification checkpoint.

### 14.2 Important points to remember

- Use task-fine-tuned checkpoints such as bart-large-cnn rather than the base model.
- Inputs are limited to 1,024 tokens.
- This closes the specific transformer architectures in this module.

### 14.3 Quick revision

BART joins a bidirectional encoder and an autoregressive decoder and is pretrained by rebuilding corrupted text. It is strong at summarisation and rewriting. This closes the transformer architectures module which covered encoder-only decoder-only and encoder-decoder models along with BERT GPT T5 and BART. The next module covers transfer learning starting with pretraining.

