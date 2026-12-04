# Named Entity Recognition

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/named-entity-recognition

The previous lesson covered token tasks in general. Every token gets its own label and labels are aligned to subword tokens. This lesson covers named entity recognition or NER. It is the most widely used token task. It finds names and organisations and places and dates and amounts inside text.

![A sentence containing names places and dates fine-tuned to identify and label entities each extracted with its correct type](../images/named-entity-recognition/1785872883200-661942939.png)

*This is exactly what named entity recognition does: it identifies specific entities within text like names places and dates extracting each with its correct type.*

---

## 1. Introduction

### 1.1 What is it?

Named entity recognition fine-tunes a model to find spans of text that name real things. It also gives each span a type. In the sentence Ananya Iyer paid Rs 4500 to Reliance Jio in Mumbai there are four entities. Ananya Iyer is a person. Rs 4500 is money. Reliance Jio is an organisation. Mumbai is a location.

NER has two jobs at once. It must find the boundary of each entity which is where it starts and ends. It must also find the type. A model that finds Reliance but misses Jio has the type right and the boundary wrong.

### 1.2 Why does it exist?

Most business text is unstructured. Emails and chats and contracts and news are all free text. NER turns that text into fields that a database or search index can use. Who is the customer? Which company is mentioned? What amount and what date? Without NER someone has to read and copy these by hand.

### 1.3 Why should you learn it?

NER shows up in KYC processing and resume parsing and legal document review and news analytics and PII redaction. It is also a building block for RAG. Entities pulled from documents can be stored as metadata and used to filter search results.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A newspaper editor goes through a report with three highlighters. Yellow for people. Green for companies. Pink for cities. She is careful to highlight Tata Consultancy Services as one company and not three separate words. That is NER. Find each entity and mark its full extent and give it the right colour.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company in India gets claim emails like this one. My name is Ravi Kumar and my policy 4471-882 was renewed on 12 March. My car was damaged in Nagpur. An NER model fine-tuned on custom types such as PERSON and POLICY_NO and DATE and LOC can pull those four values out. They go straight into the claim form. An agent then checks them instead of typing them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson gave the general recipe. BIO labels. Subword alignment with -100. A token classification head. NER adds the parts specific to entities. These are choosing an entity schema and decoding BIO tags back into spans and scoring at span level.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Named entity | A span of text that names a real thing such as a person or company or place |
| Entity type | The category of an entity such as PER or ORG or LOC or a custom type like PAN_NO |
| Entity span | The start and end position of the tokens that form one entity |
| Entity schema | The fixed list of entity types a model is trained to find |
| CoNLL-2003 | A classic English NER benchmark with four types: PER and ORG and LOC and MISC |
| OntoNotes 5 | A larger benchmark with 18 types including DATE and MONEY and PERCENT. spaCy English models use these labels |
| Span level F1 | A score that counts an entity correct only if both its boundary and its type match exactly |

### 3.2 Fundamental principles

A general token task can label anything per token. NER restricts the labels to entity types in BIO form. With k entity types the head has 2k plus 1 outputs. That is one B and one I label for each type and one O label. CoNLL-2003 has four types so the head has nine labels.

![General token tasks assigning any kind of per-token label compared with named entity recognition specifically identifying names places and organizations](../images/named-entity-recognition/1785872885187-449219853.png)

*This comparison is exactly why named entity recognition is a specific well-defined instance of the broader token task category.*

The unit of success in NER is the whole entity and not the single token. That changes how you decode and how you evaluate. Both are covered in section 7.

### 3.3 Important components

- An entity schema written down with clear rules. For example is Rs part of a MONEY span or not?
- Annotated data in BIO format that follows that schema.
- A pretrained encoder with a token classification head as built in the previous lesson.
- A decoder that turns BIO predictions into spans and handles broken sequences such as an I tag with no B before it.
- Span level evaluation with precision and recall and F1 for each type.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write an annotation guide that defines each entity type with examples and edge cases.
> - Label a few hundred to a few thousand sentences with spans.
> - Convert spans to BIO labels and align them to subword tokens.
> - Fine-tune a token classification model.
> - Decode predictions into spans and score with span level F1 for each type.
> - Add rules for formats such as PAN or GSTIN or phone numbers that regex handles well.

### 4.2 Internal processing

At inference each token gets a probability for every BIO label. The arg max label is taken at each position. A decoder then walks left to right. A B tag opens a new span. An I tag of the same type extends it. Anything else closes it. The Hugging Face pipeline does this when you pass aggregation_strategy="simple". It also merges subword pieces back into whole words.

![Sentences labeled with entity spans used to fine-tune with token classification loss model learning to recognize entity boundaries and types](../images/named-entity-recognition/1785872886954-96613021.png)

*This flow is exactly how named entity recognition fine-tuning teaches a model to reliably identify and label specific entities.*

### 4.3 Data flow

Common entity types in general models are person and organisation and location and date and money and product. Real projects usually add custom types. An Indian fintech might add PAN and IFSC and UPI_ID. A hospital might add DRUG and DOSAGE.

![Common entity types including person organization and location and date money and product](../images/named-entity-recognition/1785872888734-650463081.png)

*This is exactly the kind of entity type set most named entity recognition systems are trained to recognize.*

Custom types are the main reason to fine-tune rather than use an off the shelf model. A general model has never been taught that ABCDE1234F is a PAN number.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw text comes in and goes to a tokenizer and a fine-tuned token classification model. A span decoder follows. A validation layer runs regex and lookup checks. Structured records go out to a database or search index or ticketing system.

![A base model plus entity-labeled sentences fine-tuned with a token classification head extracting named entities deployed for automatic information extraction](../images/named-entity-recognition/1785872890217-541418815.png)

*This end-to-end view is exactly how named entity recognition fine-tuning fits into building a practical information extraction system.*

### 5.2 Component interaction

- Token tasks from the previous lesson supply the training recipe and the -100 alignment.
- The next lesson covers part-of-speech tagging. It uses the same recipe with grammatical labels instead of entity labels.
- In RAG systems from earlier in this course entities can be stored as chunk metadata. A question about Infosys can then filter to chunks that mention Infosys.
- Rule based checks complement the model. The model finds the span and the rule checks the format.

### 5.3 Scalability considerations

NER with a small encoder is one forward pass per window. It scales to millions of documents on modest GPUs or even CPUs. Long documents need sliding windows with overlap. Remove duplicate entities found in two overlapping windows by their character offsets.

### 5.4 Where it fits in production

NER usually sits after text extraction and before storage. It also sits in front of LLM calls as a PII filter. Names and account numbers are masked before text leaves your network.

---

## 6. Examples

### 6.1 Beginner example

Run a public pretrained model such as dslim/bert-base-NER through the Hugging Face pipeline on a few Indian news sentences. Note which names and places it misses.

### 6.2 Intermediate example

Fine-tune bert-base-cased or XLM-RoBERTa on about 1000 labeled sentences with custom types such as PERSON and POLICY_NO and DATE. Use the training script from the previous lesson. Score with the span scorer in section 7.1.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A claims team fine-tunes a multilingual encoder on labeled claim emails in English and Hinglish. The model finds PERSON and POLICY_NO and DATE and LOC spans. A regex then confirms the policy number format. Spans with a score below 0.80 go to a human. Everything else fills the claim form automatically.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block turns BIO labels into entities. It also scores predictions at span level. The decoder handles an I tag that does not continue a span of the same type by starting a new span. It runs as is with no downloads.

```python
def get_spans(labels):
    spans = []
    start, etype = None, None
    for i, label in enumerate(labels + ["O"]):
        tag, _, kind = label.partition("-")
        if tag == "I" and start is not None and kind == etype:
            continue
        if start is not None:
            spans.append((start, i, etype))
        if tag in ("B", "I"):
            start, etype = i, kind
        else:
            start, etype = None, None
    return spans

def extract_entities(tokens, labels):
    return [(" ".join(tokens[s:e]), kind) for s, e, kind in get_spans(labels)]

def span_scores(gold_labels, pred_labels):
    gold = set(get_spans(gold_labels))
    pred = set(get_spans(pred_labels))
    correct = len(gold & pred)
    precision = correct / len(pred) if pred else 0.0
    recall = correct / len(gold) if gold else 0.0
    f1 = 2 * precision * recall / (precision + recall) if correct else 0.0
    return precision, recall, f1

if __name__ == "__main__":
    tokens = ["Ananya", "Iyer", "paid", "Rs", "4500", "to", "Reliance", "Jio", "in", "Mumbai"]
    gold = ["B-PER", "I-PER", "O", "B-MONEY", "I-MONEY", "O", "B-ORG", "I-ORG", "O", "B-LOC"]
    pred = ["B-PER", "I-PER", "O", "B-MONEY", "I-MONEY", "O", "B-ORG", "O", "O", "B-LOC"]

    print(extract_entities(tokens, gold))
    print(extract_entities(tokens, pred))
    p, r, f = span_scores(gold, pred)
    print(f"precision={p:.2f} recall={r:.2f} f1={f:.2f}")
    token_acc = sum(g == q for g, q in zip(gold, pred)) / len(gold)
    print(f"token accuracy={token_acc:.2f}")
```

Output:

```text
[('Ananya Iyer', 'PER'), ('Rs 4500', 'MONEY'), ('Reliance Jio', 'ORG'), ('Mumbai', 'LOC')]
[('Ananya Iyer', 'PER'), ('Rs 4500', 'MONEY'), ('Reliance', 'ORG'), ('Mumbai', 'LOC')]
precision=0.75 recall=0.75 f1=0.75
token accuracy=0.90
```

The prediction missed one word. Token accuracy still says 0.90. Span F1 says 0.75 because Reliance alone is a wrong entity and Reliance Jio is a missed one. This is why NER is always reported at span level.

The second block runs a public NER model from the Hugging Face Hub. It downloads the model the first time. The pipeline merges subword pieces and BIO tags into whole entities for you.

```python
from transformers import pipeline

ner = pipeline("token-classification", model="dslim/bert-base-NER",
               aggregation_strategy="simple")

text = "Sundar Pichai visited the Google office in Hyderabad."
for entity in ner(text):
    print(entity["entity_group"], entity["word"], round(float(entity["score"]), 3))
```

### 7.2 Code explanation

- get_spans walks the labels once and returns (start, end, type) for each entity. A sentinel O at the end closes the last span.
- An I tag only extends a span of the same type. I-ORG after B-PER starts a new ORG span instead of being glued to the person.
- span_scores compares sets of spans. An entity counts only when start and end and type all match. This matches how seqeval scores in the default CoNLL style.
- In the pipeline aggregation_strategy="simple" groups tokens into entities. Each result has entity_group and word and score and start and end character offsets.

### 7.3 Best coding practices

- Use seqeval in real projects for span metrics. Use the small function above to understand what it does.
- Keep character offsets of every entity. They let you highlight or mask the original text exactly.
- Validate structured types such as PAN and phone numbers with regex after the model finds them.
- Hold out a test set that covers every entity type including the rare ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for fine-tuning and for the token-classification pipeline.
- spaCy with ready pretrained English pipelines that use OntoNotes labels and a trainable NER component.
- seqeval for CoNLL style span metrics.
- GLiNER which is an open model that finds entity types given as plain text labels at inference time. It is useful before you have training data.

### 8.2 Frameworks

The Hugging Face Trainer is the usual choice for transformer NER. spaCy has its own training command driven by a config file. Both export models that can be served behind a simple FastAPI endpoint.

### 8.3 Tools

Label Studio and Doccano are open source span annotation tools. Prodigy from the spaCy team is a paid tool built for fast active learning. Whatever you use make sure two annotators agree on a shared sample before labeling at scale.

### 8.4 When to use each

| Situation | Approach |
|---|---|
| Standard types in English news style text | A pretrained model such as a spaCy pipeline or dslim/bert-base-NER |
| Custom types and enough labeled data | Fine-tune a transformer encoder |
| Custom types and no labeled data yet | GLiNER or an LLM prompted for JSON. Use the output to bootstrap labels |
| Fixed formats such as IFSC or PAN | Regex first and NER only for context |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns free text into structured fields automatically.
- Small fine-tuned models are fast and cheap and stable.
- Mature tools and benchmarks make it easy to measure progress.

### 9.2 Drawbacks

- Boundaries can be ambiguous. Is it State Bank of India or State Bank?
- The model only knows the types in its schema. Adding a type means relabeling and retraining.
- Plain BIO cannot represent nested entities such as Mumbai inside Mumbai Indians.
- Models trained on news text often drop in accuracy on chat text with Hinglish and spelling variants.

### 9.3 Trade-offs

A fine-tuned encoder is fast and predictable but needs labeled data for each type. An LLM or GLiNER needs no labels and handles new types instantly. They cost more per call and are harder to tune for recall. Many teams use the flexible option first and switch to a fine-tuned model once volume grows.

### 9.4 Common mistakes

- Reporting token accuracy instead of span F1.
- Starting annotation without a written guide so labelers disagree on boundaries.
- Expecting a general model to find custom types it was never trained on.
- Testing only on clean text when production text is noisy.

---

## 10. Best Practices

### 10.1 Industry standards

Report precision and recall and F1 for each entity type in CoNLL style with exact span match. Version the entity schema and the annotation guide together with the model.

### 10.2 Optimization techniques

Combine the model with rules. Use regex for fixed formats and gazetteers for known lists such as city names. Use active learning to label the sentences the model is least sure about first.

### 10.3 Performance recommendations

Expect large gaps between entity types. PER and LOC are often easy. Rare custom types are hard. Add targeted examples for the weakest type and recheck its F1 alone.

---

## 11. Real Company Usage

### 11.1 Google Cloud

Google Cloud Natural Language API offers entity analysis. It returns entities with types and salience scores. Many teams use it as a baseline before training their own model.

### 11.2 OpenAI

OpenAI models are often prompted to return entities as JSON with structured outputs. This is generation and not a token classification head. It works without labeled data but you must check that each returned entity really appears in the text.

### 11.3 Meta XLM-RoBERTa

XLM-RoBERTa from Facebook AI Research covers about 100 languages. It is a common base for NER in Indian languages and in mixed language text.

### 11.4 spaCy

spaCy from Explosion ships pretrained English pipelines with an NER component that uses OntoNotes labels such as PERSON and ORG and GPE and DATE and MONEY. It is one of the most used NER tools in production Python code.

### 11.5 Amazon

Amazon Comprehend detects standard entities and also trains custom entity recognizers from customer examples. Amazon Comprehend Medical extracts medical entities such as medications and conditions.

### 11.6 Microsoft

Azure AI Language offers named entity recognition and PII detection as managed APIs. Microsoft's open source Presidio uses NER models plus rules to find and anonymise PII.

### 11.7 Production architecture

A typical pipeline runs OCR or text extraction first. NER comes next. Then validation rules and confidence thresholds. Then a human review queue. Reviewed corrections are added back to the training set so the next model version learns from its own mistakes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small extractor for UPI payment messages such as Paid Rs 250 to Sharma General Store on 5 Nov. Extract PAYEE and AMOUNT and DATE. Start from the span code in section 7.1 and the training script from the previous lesson.

### 12.2 Step-by-step implementation

1. Write a one page guide that defines PAYEE and AMOUNT and DATE with three examples each.
2. Label 200 messages and convert them to BIO.
3. Fine-tune a small encoder and hold out 40 messages.
4. Score with span_scores for each type and print every wrong span.
5. Add a regex check for AMOUNT and compare F1 before and after.

### 12.3 Production-ready approach

Ship the model with its label map and schema version. Add rule checks and a confidence threshold. Keep a review queue for low confidence cases. Track F1 for each type on a monthly labeled sample.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include entities cut in half because I tags were mislabeled as B. Another is wrong character offsets after text cleaning such as removing extra spaces. A third is a label map that changed order between training and serving so ORG predictions print as LOC.

### 13.2 Debugging techniques

Print gold and predicted spans side by side for every wrong sentence. Group errors into wrong boundary and wrong type and missed and extra. Each group points to a different fix.

### 13.3 Monitoring

Track entities per document for each type over time. A sudden drop in DATE entities may mean a new date format arrived. Sample production text each month and label it to measure real F1.

### 13.4 Logging

Log the model version and schema version with each prediction. Mask PII spans in logs using the model's own output.

### 13.5 Security

Extracted entities are often personal data. Store them under the same access rules as the source documents. Follow the Digital Personal Data Protection Act 2023 for data about people in India.

### 13.6 Cost optimization

A fine-tuned DistilBERT sized model can replace an LLM call for each document. At high volume that often cuts extraction cost by a large factor. Keep the LLM only for the hard cases routed by low confidence.

---

## 14. Summary

### 14.1 Key takeaways

- NER finds entity spans and gives each one a type.
- Success is measured per entity with exact span match and not per token.
- Custom types such as PAN or POLICY_NO are the main reason to fine-tune.
- Rules and review queues make NER reliable in production.

### 14.2 Important points to remember

- Write an annotation guide before labeling.
- Decode BIO carefully and keep character offsets.
- Evaluate F1 for each entity type.
- The next lesson covers part-of-speech tagging which gives each word its grammatical role.

### 14.3 Quick revision

Named entity recognition is a token task that finds spans naming people and organisations and places and amounts and custom types. Train with BIO labels on a token classification head. Decode tags into spans. Score with span level F1 for each type. The next lesson covers part-of-speech tagging which labels the grammatical role of every word.

