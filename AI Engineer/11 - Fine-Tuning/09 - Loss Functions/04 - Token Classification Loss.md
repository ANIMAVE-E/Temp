# Token Classification Loss

*AI Engineer › Fine-Tuning › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/token-classification-loss

The previous lesson covered sequence to sequence loss, which trains a model to generate a new output sequence. This lesson covers token classification loss, which trains a model to assign a label to every token of the input itself, keeping the sequence length the same.

![A sentence split into individual tokens with each token getting its own label loss computed per token and averaged](../images/token-classification-loss/1785864417447-752725133.png)

*This is exactly what token classification loss does: it assigns a separate label to every token computing loss for each one before averaging across the sequence.*

---

## 1. Introduction

### 1.1 What is it?

Token classification loss is cross entropy computed separately at each token position against that token's label, then averaged over the positions that count. A classification head on top of an encoder such as BERT or RoBERTa outputs one score per label for every token, and positions marked -100 (special tokens and usually extra subword pieces) are skipped.

### 1.2 Why does it exist?

Tasks such as named entity recognition (NER), part of speech tagging and PII detection need a decision for every word, not one label for the whole text. A single sentence label cannot tell you where the name or the PAN number is; per token labels can.

### 1.3 Why should you learn it?

Extraction is one of the most common real uses of fine-tuning: pulling names, amounts, dates, account numbers or medical terms out of documents. Small fine-tuned encoders trained with this loss are often faster and cheaper than prompting a large LLM for the same job.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bank clerk going through a KYC form highlights the customer's name in one colour, the city in another and the date of birth in a third, word by word. Token classification trains a model to do exactly this kind of per word highlighting.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Mumbai must mask Aadhaar numbers, phone numbers and names in support chats before storing them. A small token classification model tags each token as PII or not, runs in milliseconds on a CPU and never sends the text to an external API.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Sequence-to-sequence loss covered in the previous lesson produces a whole new output sequence. Token classification loss instead keeps the same sequence length labeling each existing token.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token label | The category assigned to one token, such as B-PER or O |
| Named entity recognition (NER) | Labelling tokens that refer to people, places, organisations, dates and so on |
| Part of speech tagging | Labelling each token with its grammatical role such as noun or verb |
| BIO (IOB2) scheme | B- marks the first token of an entity, I- a continuation, O anything outside an entity |
| Subword alignment | Mapping word level labels onto the subword tokens the tokenizer produces |
| -100 | The ignore index used to skip special tokens and extra subword pieces in the loss |

### 3.2 Fundamental principles

Sequence classification assigns one label to the whole text using a single pooled vector. Token classification keeps the hidden state of every token and puts a linear layer on each one, giving logits of shape batch × sequence length × number of labels. The loss is cross entropy over the last dimension at every position.

![Sequence classification assigning one label to the whole sentence compared with token classification assigning a separate label to each token](../images/token-classification-loss/1785864419493-432386340.png)

*This comparison is exactly why token classification loss is needed for tasks requiring per-word decisions rather than one whole-sentence decision.*

### 3.3 Important components

- An encoder that produces one hidden vector per token, usually a BERT style model.
- A token classification head: a linear layer from hidden size to number of labels.
- Labels in a scheme such as BIO, aligned to subword tokens with -100 where a position should not count.
- Cross entropy averaged over the counted positions, optionally with class weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise the words; the tokenizer may split one word into several subword pieces and adds special tokens.
> - Align labels: give the first piece of each word that word's label and mark special tokens and other pieces -100.
> - The model outputs label logits for every token.
> - Compute cross entropy at each position with a real label and average over those positions.

### 4.2 Internal processing

Hugging Face fast tokenizers return word_ids() for each token, which is how labels are aligned. BertForTokenClassification and similar classes then compute F.cross_entropy on logits flattened to (tokens × labels) against labels flattened to (tokens), with ignore_index=-100.

![A tokenized sentence with the model predicting a label for each token compared to true labels cross-entropy loss averaged across all tokens](../images/token-classification-loss/1785864421139-536624927.png)

*This flow is exactly how token classification loss trains a model to make an independent decision for every token in a sequence.*

### 4.3 Data flow

In a typical NER dataset most tokens are O. If 85% of positions are O, the average loss can look very low while the model still misses entities. That is why NER is evaluated with entity level precision, recall and F1 (for example with seqeval), and why class weights or focal loss are sometimes used.

![Common token classification tasks including named entity recognition and part-of-speech tagging](../images/token-classification-loss/1785864422708-696276586.png)

*This is exactly the kind of task token classification loss is designed to train a model for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Text goes through the tokenizer, word labels are aligned to subword tokens, the encoder and head produce per token logits, and the averaged loss over labelled positions updates both the head and the encoder.

![A tokenized input sequence with the model outputting a label distribution per token loss computed independently average loss updating weights](../images/token-classification-loss/1785864424465-537214124.png)

*This end-to-end view is exactly how token classification loss trains a model for tasks needing a per-token decision.*

### 5.2 Component interaction

- The next lesson covers contrastive loss, which trains a model to pull matching pairs together and push others apart.
- This connects to cross entropy loss from the start of this module, applied here at every labelled token.
- It also connects to the named entity recognition and part of speech tagging lessons in the Fine-Tuning Different Tasks module, which apply this loss to full tasks.

### 5.3 Scalability considerations

The loss itself is cheap, since the number of labels is small (often under 20), unlike a 100K token vocabulary. Cost comes from the encoder. For long documents, split text into overlapping windows of 512 tokens and merge predictions.

### 5.4 Where it fits in production

Production extraction systems for invoices, resumes, medical notes and PII redaction commonly fine-tune an encoder with token classification loss, then convert token predictions back into entity spans.

---

## 6. Examples

### 6.1 Beginner example

A hand worked NER example with BIO labels. Notice how the four easy O tokens pull the average down even though Chennai and Monday are predicted with much less confidence.

```python
import math

words = ["Priya", "flew", "to", "Chennai", "on", "Monday"]
labels = ["B-PER", "O", "O", "B-LOC", "O", "B-DATE"]
p_true_label = [0.80, 0.95, 0.97, 0.60, 0.96, 0.70]

losses = [-math.log(p) for p in p_true_label]
for word, label, p, loss in zip(words, labels, p_true_label, losses):
    print(f"{word:<8} {label:<7} p={p:.2f} loss={loss:.3f}")
print(f"sentence loss = {sum(losses) / len(losses):.3f}")

# Output:
# Priya    B-PER   p=0.80 loss=0.223
# flew     O       p=0.95 loss=0.051
# to       O       p=0.97 loss=0.030
# Chennai  B-LOC   p=0.60 loss=0.511
# on       O       p=0.96 loss=0.041
# Monday   B-DATE  p=0.70 loss=0.357
# sentence loss = 0.202
```

### 6.2 Intermediate example

Subword alignment is where most bugs happen. This example mimics what a fast tokenizer's word_ids() returns and labels only the first piece of each word, marking the rest and the special tokens -100.

```python
label2id = {"O": 0, "B-PER": 1, "I-PER": 2, "B-LOC": 3, "I-LOC": 4}

words = ["Ananya", "lives", "in", "Thiruvananthapuram"]
word_labels = ["B-PER", "O", "O", "B-LOC"]

tokens = ["[CLS]", "Ana", "##nya", "lives", "in", "Thiru", "##vanan", "##thapuram", "[SEP]"]
word_ids = [None, 0, 0, 1, 2, 3, 3, 3, None]

labels = []
previous = None
for wid in word_ids:
    if wid is None:
        labels.append(-100)
    elif wid != previous:
        labels.append(label2id[word_labels[wid]])
    else:
        labels.append(-100)
    previous = wid

for tok, lab in zip(tokens, labels):
    print(f"{tok:<11} {lab}")

# Output:
# [CLS]       -100
# Ana         1
# ##nya       -100
# lives       0
# in          0
# Thiru       3
# ##vanan     -100
# ##thapuram  -100
# [SEP]       -100
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a multilingual encoder such as XLM-RoBERTa to tag customer names, order numbers and dates in support emails written in English and Hinglish. Overall loss looks good from the first epoch, but entity level F1 for order numbers is only 0.6 because they are rare. Adding more examples with order numbers fixes it, a problem the loss alone never showed.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds a tiny randomly initialised BERT token classifier (no download), passes aligned labels, checks the model's loss against a manual cross entropy and shows a class weighted version.

```python
import torch
import torch.nn.functional as F
from transformers import BertConfig, BertForTokenClassification

torch.manual_seed(0)
id2label = {0: "O", 1: "B-PER", 2: "I-PER", 3: "B-LOC", 4: "I-LOC"}
config = BertConfig(vocab_size=100, hidden_size=32, num_hidden_layers=2, num_attention_heads=2,
                    intermediate_size=64, num_labels=len(id2label), id2label=id2label,
                    label2id={v: k for k, v in id2label.items()})
model = BertForTokenClassification(config).eval()

input_ids = torch.tensor([[2, 41, 42, 17, 9, 55, 56, 57, 3]])
labels = torch.tensor([[-100, 1, -100, 0, 0, 3, -100, -100, -100]])

with torch.no_grad():
    out = model(input_ids=input_ids, labels=labels)

manual = F.cross_entropy(out.logits.view(-1, config.num_labels), labels.view(-1), ignore_index=-100)
print("logits shape:", tuple(out.logits.shape))
print("positions that count:", (labels != -100).sum().item())
print(f"loss from model(labels=...): {out.loss.item():.4f}")
print(f"manual cross entropy:        {manual.item():.4f}")

weights = torch.tensor([0.2, 1.0, 1.0, 1.0, 1.0])
weighted = F.cross_entropy(out.logits.view(-1, config.num_labels), labels.view(-1),
                           weight=weights, ignore_index=-100)
print(f"with a lower weight on O:    {weighted.item():.4f}")

# Output:
# logits shape: (1, 9, 5)
# positions that count: 4
# loss from model(labels=...): 1.6419
# manual cross entropy:        1.6419
# with a lower weight on O:    1.6109
```

### 7.2 Code explanation

- BertConfig creates a very small encoder with a five label BIO head so the script runs on a CPU.
- The labels follow the alignment from section 6.2: only the first piece of each word has a real label.
- The logits have one row of five label scores per token, shape (1, 9, 5).
- Only 4 of the 9 positions count; the model's loss equals the manual F.cross_entropy with ignore_index=-100.
- Passing a weight tensor lowers the influence of the common O label, one way to handle class imbalance.

### 7.3 Best coding practices

- Use a fast tokenizer and word_ids() to align labels; never assume one word equals one token.
- Label only the first subword piece and mark the rest -100, or label all pieces consistently (B- then I-) and say which you chose.
- Use DataCollatorForTokenClassification so padded label positions become -100.
- Evaluate with entity level F1 using seqeval rather than token accuracy.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: AutoModelForTokenClassification and DataCollatorForTokenClassification.
- spaCy: production NER pipelines that can also wrap transformer models.
- seqeval: entity level precision, recall and F1 for BIO tagged output.
- GLiNER: an open model that does zero shot NER for arbitrary entity types.

### 8.2 Frameworks

Flair and spaCy provide complete NER training pipelines; the Transformers Trainer handles training and evaluation for any token classification model.

### 8.3 Tools

Annotation tools such as Label Studio, Doccano and Prodigy are used to create token or span level labels.

### 8.4 When to use each

Use Transformers when you need a custom fine-tuned encoder, spaCy when you want a fast end to end pipeline in production and GLiNER or an LLM when you have few or no labelled examples.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Precise per token decisions that map directly to spans in the original text.
- Small encoders trained this way are fast and cheap to run, even on a CPU.
- The loss is simple cross entropy with a small label set.

### 9.2 Drawbacks

- Token level labels are more expensive to annotate than sentence labels.
- Subword tokenization makes label alignment error prone.
- Each token is classified independently, so the model can output invalid sequences such as I-PER after O; a CRF layer or post processing fixes this.
- Heavy class imbalance means low loss can hide poor entity recall.

### 9.3 Trade-offs

Token classification trades costlier annotation for precise, fast span extraction.

### 9.4 Common mistakes

- Misaligning labels after subword tokenization so labels shift onto the wrong pieces.
- Giving special tokens like [CLS] and [SEP] a real label instead of -100.
- Reporting token accuracy, which looks high just because most tokens are O.
- Forgetting to set id2label and label2id in the config, so saved models output LABEL_0 instead of names.

---

## 10. Best Practices

### 10.1 Industry standards

Teams use BIO labels, align with word_ids(), train with the Trainer or spaCy and report entity level F1 per label with seqeval.

### 10.2 Optimization techniques

When rare labels matter, add more examples of them first. Class weights or focal loss help, but more data usually helps more.

### 10.3 Performance recommendations

Track precision, recall and F1 per entity type, not just overall loss, since rare labels can be hidden by strong performance on O.

---

## 11. Real Company Usage

### 11.1 Google

Google's BERT paper (2018) reported state of the art results on the CoNLL-2003 NER benchmark by fine-tuning BERT with a token classification head and this loss.

### 11.2 OpenAI (a contrast)

OpenAI's GPT models can extract entities through prompting, which is a different approach: generation rather than a per token classifier. Many teams compare both and keep the token classifier where speed and cost matter.

### 11.3 Meta

Meta's RoBERTa and XLM-RoBERTa are widely fine-tuned for NER in many languages, including Hindi, Tamil and Bengali, using a token classification head.

### 11.4 Microsoft

Microsoft's open source Presidio detects and anonymises PII in text and can use spaCy or transformer NER models, which are trained with token classification loss, as its recognisers.

### 11.5 Explosion (spaCy)

spaCy, built by Explosion, ships trained NER pipelines for many languages and is one of the most used NER libraries in production.

### 11.6 AI4Bharat

AI4Bharat released IndicNER and the Naamapadam dataset for named entity recognition in Indian languages, trained as token classification models.

### 11.7 Production architecture

A typical extraction pipeline tokenises documents, runs a token classification model, merges subword predictions back into word level spans and passes those spans to downstream systems.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small NER model with Transformers on a public dataset such as CoNLL-2003 or a small set of your own labelled sentences.

### 12.2 Step-by-step implementation

1. Load a dataset and convert labels to BIO ids with id2label and label2id.
2. Tokenise with a fast tokenizer and align labels using word_ids() as in section 6.2.
3. Fine-tune AutoModelForTokenClassification with the Trainer and DataCollatorForTokenClassification.
4. Evaluate with seqeval and compare entity level F1 with token accuracy.

### 12.3 Production-ready approach

In production, align labels with word_ids(), store id2label in the config, evaluate per entity type with seqeval and convert token predictions back to character spans for downstream use.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is labels shifted by one because special tokens were not accounted for, so every entity label lands on the token before it. Training still runs, but predictions are useless.

### 13.2 Debugging techniques

Print tokens and their aligned labels side by side for a few examples before training. Most token classification bugs are visible in that table.

### 13.3 Monitoring

Track entity level precision, recall and F1 per label at every evaluation step.

### 13.4 Logging

Log sample predictions next to gold labels, decoded back to words, to check quality during training.

### 13.5 Security

NER data often contains real names, phone numbers and IDs. Anonymise or protect training data, and test PII models on edge cases before relying on them for compliance.

### 13.6 Cost optimization

A small fine-tuned encoder for extraction can run on a CPU in milliseconds, which is usually far cheaper per document than calling a large LLM API.

---

## 14. Summary

### 14.1 Key takeaways

- Token classification loss is cross entropy at every labelled token position, averaged.
- Labels follow a scheme such as BIO and must be aligned to subword tokens.
- Special tokens and extra subword pieces get -100.
- Evaluate with entity level F1, not loss or token accuracy alone.

### 14.2 Important points to remember

- Align labels with word_ids() from a fast tokenizer.
- Watch class imbalance; O dominates most datasets.
- Set id2label and label2id in the model config.
- The next lesson covers contrastive loss, which trains a model to pull matching pairs together and push others apart.

### 14.3 Quick revision

Token classification loss applies cross entropy at every labelled token, with labels in a scheme like BIO aligned to subword tokens and -100 on positions that should not count. It powers NER, POS tagging and PII detection and should be judged with entity level F1. The next lesson covers contrastive loss, which trains a model to pull matching pairs together and push others apart.

