# Token Tasks

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/token-tasks

The previous lesson covered topic classification where one label is given to a whole document. This lesson covers token tasks. Here the model still classifies but it gives a label to every single token in the text instead of one label for the whole input.

![A sentence split into individual tokens fine-tuned to label each token giving every word its own predicted category](../images/token-tasks/1785872790497-257547773.png)

*This is exactly what token tasks do: they fine-tune a model to label every individual token in a sentence rather than assigning just one label to the whole text.*

---

## 1. Introduction

### 1.1 What is it?

Token tasks fine-tune a model to give a separate label to every token in a sentence. The output is not one answer but a list of answers. That list has one entry per position in the input. Named entity recognition and part-of-speech tagging are the two best known token tasks. Chunking and PII detection are two more.

For the sentence Priya works at Infosys in Bengaluru a sentence classifier might answer one thing such as business news. A token model answers six things. It says Priya is a person. It says works is nothing. It says Infosys is an organisation and Bengaluru is a location.

### 1.2 Why does it exist?

Many useful questions are about where something is inside the text. Which words are the customer name? Where does the PAN number start and end? Which word is the verb? A single label for the whole sentence cannot answer these. You need a decision at every word position. Token tasks give you exactly that.

### 1.3 Why should you learn it?

Most information extraction in production is built on token tasks. Resume parsers. Invoice readers. PII redaction before logs are stored. The next two lessons on named entity recognition and part-of-speech tagging reuse everything here. That includes the BIO labels and the label alignment trick and the evaluation method.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a teacher checking an answer sheet with a highlighter. She does not write one grade for the page. She marks each word. Names in green. Wrong spellings in red. Everything else is left alone. A token model does the same thing. It gives every word its own small mark.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending app in India receives thousands of scanned KYC forms and support emails every day. Staff copy the customer name and the loan account number and the city into the CRM by hand. A sentence classifier can only say this email is about a loan. A token model can point at the exact words that hold the name and the account number. Those words can then fill the CRM fields automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Token classification loss from an earlier module gives the training signal. It is cross entropy computed at every position. This lesson shows how real data must be shaped so that loss works correctly. Words become subword tokens. Labels move onto those tokens. Positions that should not count are masked with -100.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token-level label | A category given to a single token rather than the whole text |
| Sequence labeling | Another name for the general task of labeling every token in a sequence |
| BIO tagging | A labeling scheme where B marks the beginning of a span and I marks inside the span and O marks outside any span |
| Span | A run of one or more words that together form one entity such as Tata Motors |
| word_ids | A list from a fast Hugging Face tokenizer that maps every subword token back to the word it came from |
| -100 label | The default ignore index of PyTorch cross entropy. Tokens with this label add nothing to the loss |
| Token classification head | A linear layer on top of the encoder that outputs one score per label at every token position |

### 3.2 Fundamental principles

Whole-text classification uses one vector for the whole input. That is usually the [CLS] vector or a pooled vector. It produces one label. Token tasks use the hidden vector at every position. Each vector goes through the same small linear layer. For a sentence of n tokens and k labels the output is an n by k grid of scores.

![Whole-text classification assigning one label for the entire input compared with token tasks assigning a separate label for each individual token](../images/token-tasks/1785872792726-340525745.png)

*This comparison is exactly why token tasks require a different model output structure and loss function than the whole-text classification covered earlier in this module.*

Because every word has its own label the scheme for writing labels matters. Under BIO the sentence Rahul Sharma joined Tata Motors becomes B-PER I-PER O B-ORG I-ORG. The B and I split tells the model where one entity ends and the next begins. Plain PER PER would hide the boundary when two names sit side by side.

### 3.3 Important components

- Word level labels from annotators. These are usually in BIO format.
- A fast tokenizer that returns word_ids so labels can be moved onto subword tokens.
- A token classification head on the base model. In Hugging Face this is AutoModelForTokenClassification.
- Token classification loss. This is cross entropy averaged over all positions whose label is not -100.
- Span level evaluation. The seqeval library scores whole entities rather than single tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect sentences split into words with one BIO label per word.
> - Tokenize with is_split_into_words=True so the tokenizer keeps the word boundaries.
> - Align labels. The first subword of each word gets the word label. Other subwords and special tokens get -100.
> - Fine-tune a model with a token classification head using token classification loss.
> - At inference take the arg max label at each position and join B and I tokens back into spans.
> - Evaluate with span level precision and recall and F1.

### 4.2 Internal processing

Inside the model each token gets a hidden vector from the encoder. The head turns that vector into one score per label. Softmax turns the scores into probabilities. The loss compares those probabilities with the true label at that position. Positions marked -100 are skipped. So the [CLS] and [SEP] tokens and the extra subword pieces do not pull the model in confusing directions.

![Sentences labeled at the token level used to fine-tune with token classification loss model learning to predict a label for every token](../images/token-tasks/1785872794307-569761697.png)

*This flow is exactly how token task fine-tuning teaches a model to make an independent decision for every single word.*

### 4.3 Data flow

Data flows as words then tokens then labels then scores then spans. The words come from the annotator. The tokens come from the tokenizer. The aligned labels are built from word_ids. The scores come from the model. The spans come from a small decoding step that joins B and I tokens.

![Common token-level tasks including named entity recognition covered next and part-of-speech tagging covered soon](../images/token-tasks/1785872795941-706032687.png)

*This is exactly the pair of specific token tasks this general foundation supports in the following lessons.*

Named entity recognition in the next lesson and part-of-speech tagging in the lesson after it both follow this same flow. Only the label set changes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A pretrained encoder such as BERT or XLM-RoBERTa sits at the base. A token classification head sits on top. Training uses aligned BIO data. At serving time the same tokenizer and model turn raw text into spans. A business system then reads those spans.

![A base model plus token-labeled sentences fine-tuned with a token classification head deployed for fine-grained text annotation tasks](../images/token-tasks/1785872797396-996654016.png)

*This end-to-end view is exactly how token task fine-tuning fits into building a practical fine-grained text annotation system.*

### 5.2 Component interaction

- The tokenizer and the label aligner must agree. If you change the tokenizer you must rebuild the aligned labels.
- The head size must equal the number of labels. Pass id2label and label2id so saved models print readable labels.
- Token classification loss from an earlier module drives training. The -100 mask decides which positions count.
- The tokenization pipeline lesson from an earlier module explains why one word can become several tokens. That is the root of the alignment problem.

### 5.3 Scalability considerations

Cost grows with sequence length. Long documents must be cut into windows of 512 tokens or less for BERT style models. Use a stride so an entity at a window edge is not split. Batch by similar length to save padding. Smaller encoders such as DistilBERT often give most of the accuracy at a fraction of the latency.

### 5.4 Where it fits in production

Token models usually sit early in a pipeline. They run right after text extraction such as OCR and before business rules or a database write. A common pattern is a token model that finds PII spans. Those spans are masked before text is logged or sent to an outside LLM.

---

## 6. Examples

### 6.1 Beginner example

Label each word in a short sentence with BIO tags by hand. Then run the alignment code in section 7.1 to see how labels move onto subword tokens.

### 6.2 Intermediate example

Fine-tune bert-base-cased with AutoModelForTokenClassification on a few hundred labeled sentences with seven labels. The training script in section 7.1 does this. Evaluate with seqeval and look at the F1 for each entity type.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team fine-tunes XLM-RoBERTa on labeled customer emails in English and Hinglish. The model tags names and order IDs and phone numbers. A post processing step checks each order ID against a regex. Valid IDs are written to the ticket automatically. Low confidence spans go to a human reviewer.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block shows the most important step in any token task. It aligns word labels with subword tokens. It builds a tiny vocabulary in code so it runs offline. Infosys and Bengaluru are split into pieces just as a real BERT tokenizer would split rare words.

```python
from transformers import BertTokenizerFast

vocab = ["[PAD]", "[UNK]", "[CLS]", "[SEP]", "[MASK]",
         "Priya", "works", "at", "Info", "##sys", "in", "Ben", "##gal", "##uru"]
tokenizer = BertTokenizerFast(vocab={t: i for i, t in enumerate(vocab)}, do_lower_case=False)

label_names = ["O", "B-PER", "I-PER", "B-ORG", "I-ORG", "B-LOC", "I-LOC"]
label2id = {name: i for i, name in enumerate(label_names)}

def align_labels(words, word_labels):
    enc = tokenizer(words, is_split_into_words=True)
    labels = []
    previous = None
    for word_id in enc.word_ids():
        if word_id is None:
            labels.append(-100)
        elif word_id != previous:
            labels.append(label2id[word_labels[word_id]])
        else:
            labels.append(-100)
        previous = word_id
    enc["labels"] = labels
    return enc

words = ["Priya", "works", "at", "Infosys", "in", "Bengaluru"]
word_labels = ["B-PER", "O", "O", "B-ORG", "O", "B-LOC"]
enc = align_labels(words, word_labels)
for token, label in zip(enc.tokens(), enc["labels"]):
    print(f"{token:10} {label}")
```

Output:

```text
[CLS]      -100
Priya      1
works      0
at         0
Info       3
##sys      -100
in         0
Ben        5
##gal      -100
##uru      -100
[SEP]      -100
```

The second block is a full fine-tuning script with Hugging Face Transformers. It downloads bert-base-cased the first time it runs. Two sentences are only enough to show the shape. Real training needs hundreds or thousands of labeled sentences.

```python
from datasets import Dataset
from transformers import (AutoModelForTokenClassification, AutoTokenizer,
                          DataCollatorForTokenClassification, Trainer,
                          TrainingArguments)

MODEL = "bert-base-cased"
label_names = ["O", "B-PER", "I-PER", "B-ORG", "I-ORG", "B-LOC", "I-LOC"]
label2id = {name: i for i, name in enumerate(label_names)}
id2label = {i: name for name, i in label2id.items()}

rows = [
    {"words": ["Priya", "works", "at", "Infosys", "in", "Bengaluru"],
     "tags": ["B-PER", "O", "O", "B-ORG", "O", "B-LOC"]},
    {"words": ["Rahul", "Sharma", "joined", "Tata", "Motors", "in", "Pune"],
     "tags": ["B-PER", "I-PER", "O", "B-ORG", "I-ORG", "O", "B-LOC"]},
]
dataset = Dataset.from_list(rows)

tokenizer = AutoTokenizer.from_pretrained(MODEL)
model = AutoModelForTokenClassification.from_pretrained(
    MODEL, num_labels=len(label_names), id2label=id2label, label2id=label2id
)

def tokenize_and_align(example):
    enc = tokenizer(example["words"], is_split_into_words=True, truncation=True)
    labels, previous = [], None
    for word_id in enc.word_ids():
        if word_id is None or word_id == previous:
            labels.append(-100)
        else:
            labels.append(label2id[example["tags"][word_id]])
        previous = word_id
    enc["labels"] = labels
    return enc

tokenized = dataset.map(tokenize_and_align, remove_columns=["words", "tags"])

args = TrainingArguments(output_dir="token-model", num_train_epochs=3,
                         per_device_train_batch_size=8, learning_rate=3e-5,
                         report_to="none")
trainer = Trainer(model=model, args=args, train_dataset=tokenized,
                  data_collator=DataCollatorForTokenClassification(tokenizer),
                  processing_class=tokenizer)
trainer.train()
```

### 7.2 Code explanation

- is_split_into_words=True tells the tokenizer the input is already a list of words. word_ids then maps every token back to its word.
- word_id None means a special token such as [CLS] or [SEP]. It gets -100 so the loss ignores it.
- Only the first subword of each word keeps the real label. Later pieces such as ##sys get -100. Some teams label every piece instead. Pick one rule and use it at training and at evaluation.
- AutoModelForTokenClassification adds a linear head with num_labels outputs at every position.
- DataCollatorForTokenClassification pads input_ids and also pads labels with -100 so padding never counts in the loss.
- processing_class is the current Trainer argument for the tokenizer. The old tokenizer argument was removed in Transformers 5.

### 7.3 Best coding practices

- Always use a fast tokenizer. Only fast tokenizers return word_ids.
- Save label2id and id2label with the model so predictions decode to names rather than numbers.
- Print a few aligned examples before training. Most token task bugs are visible in this printout.
- Use one labeling scheme such as BIO across the whole dataset.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with AutoModelForTokenClassification and the token-classification pipeline.
- seqeval for span level precision and recall and F1 in the CoNLL style.
- spaCy for fast production pipelines that include trainable NER and tagger components.
- Flair which provides strong sequence labeling models with a simple API.

### 8.2 Frameworks

The Hugging Face Trainer handles the training loop. PEFT can add LoRA adapters to a token classification model when the base model is large. spaCy has its own config driven training command for teams who want a lighter stack.

### 8.3 Tools

Annotation tools such as Label Studio and Doccano and Prodigy let annotators highlight spans in text. They export those spans as character offsets or BIO tags. Always check that the export uses the same word split your training code expects.

### 8.4 When to use each

| Need | Good choice |
|---|---|
| Quick experiments and research | Transformers with Trainer |
| Fast CPU pipeline with rules plus ML | spaCy |
| Large model with little GPU memory | Transformers plus PEFT LoRA |
| Flexible extraction with no labeled data yet | An LLM prompted to return JSON spans. Later distil into a small token model |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Precise extraction of exact spans from text.
- Small encoder models run fast and cheap compared with asking a large LLM to extract the same fields.
- The output is structured by design. Every token has exactly one label so there is no free text to parse.

### 9.2 Drawbacks

- Token level annotation is slower and costlier to collect than one label per sentence.
- Subword tokenization makes label alignment easy to get wrong.
- Standard BIO cannot represent overlapping or nested entities such as a city inside an organisation name.

### 9.3 Trade-offs

A fine-tuned token model is cheap and fast and predictable at inference. It needs labeled data and only knows the labels it was trained on. An LLM extractor needs no training data but costs more per call and may return spans that are not in the text. Many teams start with an LLM to label data. They then train a small token model for production.

### 9.4 Common mistakes

- Using a slow tokenizer and then finding word_ids is not available.
- Labeling every subword with B-X so one word looks like several entities.
- Reporting token accuracy. Most tokens are O so accuracy looks high even when entities are missed.
- Forgetting to pad labels with -100 so padding tokens add loss.

---

## 10. Best Practices

### 10.1 Industry standards

The CoNLL-2003 BIO format and span level F1 from seqeval are the common standard for reporting token task results. Use the same scheme across training and evaluation and the annotation guide.

### 10.2 Optimization techniques

Start from a model trained on the right language. For Indian languages and Hinglish start with a multilingual encoder such as XLM-RoBERTa or MuRIL. Use a learning rate around 2e-5 to 5e-5 and a few epochs. Watch span F1 on a validation set rather than training loss.

### 10.3 Performance recommendations

Track F1 for each label separately. A model can score 0.95 on PER and 0.40 on a rare label such as PAN number. The average hides that. Add more examples of rare labels when one class lags.

---

## 11. Real Company Usage

### 11.1 Google BERT

The original BERT paper from Google reported results on CoNLL-2003 named entity recognition. It used the same setup as this lesson. A token head on the encoder and the first subword of each word used for the label.

### 11.2 OpenAI

OpenAI's fine-tuning API trains chat models that generate text. It does not attach a token classification head. Teams that use OpenAI models for extraction usually ask for JSON output instead. A fine-tuned encoder is often cheaper for high volume tagging.

### 11.3 Meta XLM-RoBERTa

XLM-RoBERTa from Facebook AI Research is pretrained on about 100 languages. It is one of the most common bases for multilingual token classification. That includes Hindi and other Indian languages.

### 11.4 Hugging Face

Hugging Face provides AutoModelForTokenClassification and the token-classification pipeline. It also has a step by step token classification chapter in its free course. Many fine-tuned NER models on the Hub follow that recipe.

### 11.5 Amazon

Amazon Comprehend offers built in entity recognition. It also lets customers train custom entity recognizers from their own labeled examples. That is a managed form of a token task.

### 11.6 Microsoft Presidio

Microsoft's open source Presidio library detects PII such as names and phone numbers in text. It combines NER models with pattern rules. Its output is a list of spans to mask.

### 11.7 Production architecture

A typical extraction service has four parts. Text extraction or OCR. A token model served behind an API. Span decoding with validation rules such as regex checks on IDs. A review queue for low confidence spans. Corrections from that queue become new training data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small extractor that finds person names and company names and cities in short job update sentences such as Priya joined Zomato in Gurugram. Label about 100 sentences in BIO format and fine-tune with the script in section 7.1.

### 12.2 Step-by-step implementation

1. Write 100 short sentences and label each word with BIO tags.
2. Run the alignment function and print five examples to check the -100 positions.
3. Fine-tune with the Trainer script and hold out 20 sentences for validation.
4. Score with seqeval and look at F1 for PER and ORG and LOC.
5. Use the token-classification pipeline with aggregation_strategy="simple" to turn predictions back into spans.

### 12.3 Production-ready approach

A production version saves the tokenizer and model and label maps together. It runs long text in overlapping windows. It validates spans with rules. It logs low confidence predictions for review and retrains on the corrected data each month.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is labels shifted by one position. This happens when special tokens are not given -100. Another is a training and evaluation mismatch. Training labels only the first subword while evaluation compares every subword.

### 13.2 Debugging techniques

Print tokens and aligned labels side by side as section 7.1 does. Check a word that splits into several pieces. Then run the trained model on a sentence you know and print the label for every token.

### 13.3 Monitoring

Monitor span F1 for each label on a fresh sample of labeled production text. Also watch the share of tokens predicted as O. A sudden jump often means the input format changed upstream.

### 13.4 Logging

Log the input text and the predicted spans with their scores. Never log raw PII in plain text. Mask the spans the model found before the log line is written.

### 13.5 Security

Training data for PII detection is itself full of PII. Store it with access control. Remember that a missed entity is a leak. Tune for high recall on sensitive labels even if precision drops a little.

### 13.6 Cost optimization

A small fine-tuned encoder on CPU can tag thousands of sentences per minute. Use an LLM only to bootstrap labels or for rare hard cases.

---

## 14. Summary

### 14.1 Key takeaways

- Token tasks give a separate label to every token rather than one label for the text.
- BIO tags mark where each span begins and continues.
- Labels must be aligned to subword tokens with word_ids. Special tokens and extra pieces get -100.
- Evaluate with span level F1 from seqeval rather than token accuracy.

### 14.2 Important points to remember

- Use a fast tokenizer with is_split_into_words=True.
- DataCollatorForTokenClassification pads labels with -100.
- The next lesson covers named entity recognition which is the most common token task.

### 14.3 Quick revision

Token tasks fine-tune a model to label every token. Words get BIO labels. Labels move onto subword tokens through word_ids. Positions that should not count get -100. A token classification head and cross entropy loss do the training. Results are scored at span level. The next lesson applies all of this to named entity recognition.

