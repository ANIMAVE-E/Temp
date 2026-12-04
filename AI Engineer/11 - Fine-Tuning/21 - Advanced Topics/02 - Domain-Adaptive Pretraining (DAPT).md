# Domain-Adaptive Pretraining (DAPT)

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/domain-adaptive-pretraining-dapt

The previous lesson covered continued pretraining in general. This lesson covers domain-adaptive pretraining or DAPT. It is continued pretraining where the new text comes mainly from one target domain such as legal or medical or scientific writing.

![A general-purpose base model going through continued pretraining on one specific domain's text developing deep fluency in that domain](../images/domain-adaptive-pretraining-dapt/1785874912020-488012236.png)

*This is exactly what domain-adaptive pretraining does: it continues pretraining a base model exclusively on one specific domain's text developing deep fluency in that domain.*

---

## 1. Introduction

### 1.1 What is it?

Domain-adaptive pretraining continues pretraining a base model on a large corpus from one domain so the model becomes fluent in that domain's vocabulary and style. The name comes from the 2020 paper Don't Stop Pretraining by Gururangan and others at the Allen Institute for AI. They continued RoBERTa on biomedical papers and computer science papers and news and product reviews. Each domain model beat plain RoBERTa on tasks from its own domain.

### 1.2 Why does it exist?

DAPT exists because a general-purpose base model often lacks deep fluency in specialized domains like legal or medical text and focused continued pretraining can build that fluency effectively.

### 1.3 Why should you learn it?

DAPT is a proven technique for meaningfully improving a model's performance on domain-specific tasks especially in fields with specialized vocabulary.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A general practitioner who spends years immersed specifically in cardiology develops deep specialized fluency in that field beyond their general medical training. DAPT gives a model this same kind of focused deep specialization.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an assistant for Indian court judgments finds that a general model handles words like writ petition or Article 226 or anticipatory bail poorly. It splits them into odd tokens and guesses their meaning from context. Labelled data for every legal task is expensive. Unlabelled judgments are available in lakhs from court websites. DAPT turns that free raw text into domain fluency before any labelled fine-tuning.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Continued pretraining covered in the previous lesson can use any additional text. DAPT specifically focuses that additional text on one target domain for deeper specialization.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| DAPT | Domain-Adaptive Pretraining continued pretraining focused on one specific domain |
| Domain vocabulary | Specialized terms and language patterns specific to one field |
| Domain corpus | A large collection of text specifically drawn from the target domain |

### 3.2 Fundamental principles

General continued pretraining can mix many new sources. DAPT focuses the new text on one domain. For small encoder models like BERT the original recipe trained on domain text only. For modern LLMs most teams still keep a small share of general replay text in the mix so the model keeps its general skills.

![General continued pretraining using broad mixed text sources compared with DAPT focusing entirely on one specific domain](../images/domain-adaptive-pretraining-dapt/1785874916870-405956708.png)

*This comparison is exactly why DAPT achieves deeper domain fluency than a more general continued pretraining approach would.*

### 3.3 Important components

- The domain corpus covered in this lesson as the specific focused text source used for DAPT.
- Domain vocabulary covered here as the specialized language patterns this technique builds fluency in.
- The general base model covered here as the starting point DAPT specializes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a large corpus of domain-specific text.
> - Continue pretraining the base model exclusively on that corpus.
> - The model absorbs domain vocabulary and patterns deeply.
> - The model becomes fluent in the target domain.

### 4.2 Internal processing

Internally DAPT is the same causal or masked language modeling loss as pretraining. What makes it work is the data. Domain text uses words and phrases that are rare in general text. Seeing them millions of times lets the model learn good embeddings for them and the patterns they appear in. The bigger the gap between domain and general vocabulary the more DAPT tends to help.

![A large domain-specific corpus collected base model continuing pretraining exclusively on it absorbing domain vocabulary and patterns deeply](../images/domain-adaptive-pretraining-dapt/1785874918434-822646235.png)

*This flow is exactly how DAPT builds genuine deep fluency in a specific domain through focused continued pretraining.*

### 4.3 Data flow

Common domains for DAPT include legal and medical text and scientific research and financial documents. Code is also a domain and models such as Code Llama are DAPT on a very large scale.

![Common domains for DAPT including legal or medical text and scientific research or financial documents](../images/domain-adaptive-pretraining-dapt/1785874920102-523851895.png)

*This is exactly the kind of specialized field where DAPT tends to provide the most meaningful improvement.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A general base model plus a domain text corpus has domain-adaptive pretraining applied exclusively to that domain producing a model deeply fluent in domain vocabulary and concepts used as a strong starting point for domain-specific fine-tuning.

![A general base model plus a domain text corpus with DAPT applied model deeply fluent in domain vocabulary strong starting point for fine-tuning](../images/domain-adaptive-pretraining-dapt/1785874921673-289357319.png)

*This end-to-end view is exactly how DAPT fits as a specialized preparation step before domain-specific fine-tuning.*

### 5.2 Component interaction

- The next lesson covers task-adaptive pretraining continuing pretraining on a specific task's data.
- This connects directly to continued pretraining covered in the previous lesson as the general technique DAPT specializes.
- It also connects to domain-specific fine-tuning tasks covered throughout this course that DAPT typically precedes and strengthens.

### 5.3 Scalability considerations

DAPT's benefit scales with how different the domain is from general text and with the size of the domain corpus. The Don't Stop Pretraining paper measured this with vocabulary overlap. Domains with low overlap such as biomedical and computer science papers gained the most. Domains close to general web text such as news gained the least.

### 5.4 Where it fits in production

Production teams in specialized fields like legal or medical technology commonly use DAPT to build genuinely domain-fluent models.

---

## 6. Examples

### 6.1 Beginner example

Continue a small BERT style model on a few hundred megabytes of Indian legal judgments with masked language modeling. Then fine-tune it on a small labelled task such as classifying the type of case and compare with the original model.

### 6.2 Intermediate example

Continue a 1B to 8B decoder model on billions of tokens of medical text such as PubMed abstracts with 10 to 20 percent general replay. Then instruction tune it and evaluate on a medical question answering benchmark and on a general benchmark to check what was gained and what was lost.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> InLegalBERT from IIT Kharagpur was built by continuing a legal BERT model on several million Indian court documents. It performed better than general and foreign legal models on Indian legal tasks such as statute identification and judgment prediction. This is DAPT applied to an Indian domain.

---

## 7. Code Implementation

### 7.1 Complete implementation

The hardest part of DAPT is building a clean domain corpus. A keyword list misses documents and lets in noise. A better and still cheap approach is a small classifier trained on seed examples of domain and general text. It scores every document in a large pool and only high scoring documents enter the corpus. The code below does this with TF-IDF and logistic regression and then measures how different the selected vocabulary is from general text.

```python
from collections import Counter
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression

legal_seed = [
    "the petitioner filed a writ petition under article 226 before the high court",
    "the respondent argued that the appeal was barred by limitation",
    "the bench set aside the order of the trial court and remanded the matter",
    "bail was granted subject to a personal bond and two sureties",
]
general_seed = [
    "the new phone has a bigger battery and a brighter screen",
    "we booked train tickets to jaipur for the diwali holidays",
    "the recipe needs two cups of rice and a pinch of salt",
    "india won the match after a brilliant last over",
]
pool = [
    "the high court dismissed the petition and imposed costs on the petitioner",
    "add the chopped onions and cook until they turn golden",
    "the appellant challenged the conviction under section 302",
    "the court of appeal reserved its judgment after hearing both sides",
    "the stadium was full for the final match of the season",
    "the trial court framed charges against the accused",
]

vectorizer = TfidfVectorizer(stop_words="english")
X = vectorizer.fit_transform(legal_seed + general_seed)
y = [1] * len(legal_seed) + [0] * len(general_seed)
classifier = LogisticRegression(C=10.0).fit(X, y)

scores = classifier.predict_proba(vectorizer.transform(pool))[:, 1]
selected = []
for text, score in sorted(zip(pool, scores), key=lambda pair: -pair[1]):
    keep = score >= 0.5
    print(f"{score:.2f} {'KEEP' if keep else 'drop'}  {text}")
    if keep:
        selected.append(text)

def vocab(texts, top=50):
    counts = Counter(word for t in texts for word in t.split())
    return {word for word, _ in counts.most_common(top)}

legal_vocab = vocab(legal_seed + selected)
general_vocab = vocab(general_seed)
overlap = len(legal_vocab & general_vocab) / len(legal_vocab | general_vocab)
print(f"\nselected {len(selected)} of {len(pool)} documents for the DAPT corpus")
print(f"vocabulary overlap with general text: {overlap:.0%}")

```

```text
0.78 KEEP  the high court dismissed the petition and imposed costs on the petitioner
0.76 KEEP  the court of appeal reserved its judgment after hearing both sides
0.73 KEEP  the trial court framed charges against the accused
0.49 drop  add the chopped onions and cook until they turn golden
0.49 drop  the appellant challenged the conviction under section 302
0.30 drop  the stadium was full for the final match of the season

selected 3 of 6 documents for the DAPT corpus
vocabulary overlap with general text: 9%
```

### 7.2 Code explanation

- TfidfVectorizer turns each sentence into a vector of word weights. English stop words are removed so common words like the and and do not decide the class.
- LogisticRegression learns from four legal and four general seed sentences and gives every pool document a probability of being legal.
- Documents scoring 0.5 or more are kept. The three court sentences pass and the cooking and cricket sentences are dropped.
- The appellant sentence is legal but is dropped because none of its words appear in the tiny seed set. Real pipelines train the classifier on thousands of seed documents and check a sample of dropped documents by hand for this reason.
- The vocabulary overlap of 9 percent shows that legal text uses very different words from general text. Low overlap is a sign that DAPT is likely to help.

### 7.3 Best coding practices

- Deduplicate the domain corpus and remove boilerplate such as headers and page numbers before training.
- Keep a held out set of domain documents and a held out general set and track perplexity on both.
- If the domain has many words the tokenizer splits badly consider adding domain tokens and resizing the embeddings.
- Combine DAPT with task-adaptive pretraining covered in the next lesson when you also have unlabelled text from the exact task.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers and Datasets with DataCollatorForLanguageModeling (mlm=True for BERT style models and mlm=False for decoder models).
- Public domain corpora such as PubMed abstracts for medicine and the Pile of Law for law and arXiv for science.
- scikit-learn or fastText for small quality and domain classifiers that filter a large pool into a domain corpus.

### 8.2 Frameworks

The same frameworks used for continued pretraining such as DeepSpeed and FSDP and LLaMA-Factory and Axolotl run DAPT. Only the dataset changes.

### 8.3 Tools

Domain benchmarks such as PubMedQA and MedQA for medicine or LegalBench for law confirm that DAPT improved the target field. A general benchmark run alongside shows how much general skill was lost.

### 8.4 When to use each

Use DAPT when the domain has its own vocabulary and you have a lot of raw domain text. If the domain is close to general web text or you have little raw text then retrieval or plain fine-tuning is usually cheaper.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- DAPT builds genuine deep fluency in a specific domain's vocabulary and concepts.
- It provides a strong foundation for subsequent domain-specific fine-tuning.

### 9.2 Drawbacks

- It requires a large high-quality domain-specific corpus that may be hard to assemble.
- Excessive focus on one domain risks reduced general capability outside that domain.

### 9.3 Trade-offs

DAPT trades some general-purpose capability for meaningfully deeper fluency in one specific target domain.

### 9.4 Common mistakes

- Using too small or low-quality a domain corpus limiting the meaningful benefit DAPT can provide.
- Not validating general capability retention after applying DAPT.

---

## 10. Best Practices

### 10.1 Industry standards

A common practice is to filter a large pool with a domain classifier and deduplicate it before training. When a huge domain corpus exists training from scratch is also an option. Microsoft's PubMedBERT paper found that pretraining from scratch on PubMed beat continuing from general BERT for biomedicine.

### 10.2 Optimization techniques

Combine DAPT with task-adaptive pretraining covered in the next lesson for maximum specialization on a specific application.

### 10.3 Performance recommendations

Evaluate the resulting model on domain-specific benchmarks to confirm DAPT genuinely improved relevant performance.

---

## 11. Real Company Usage

### 11.1 Allen Institute for AI

The Don't Stop Pretraining paper from AI2 named and tested DAPT on four domains and showed gains on tasks in every domain.

### 11.2 Korea University

BioBERT from Korea University started from BERT and continued pretraining on PubMed abstracts and PMC full text articles to improve biomedical named entity recognition and question answering.

### 11.3 Meta

Code Llama started from Llama 2 and continued on a code heavy dataset. This is DAPT where the domain is source code.

### 11.4 IIT Kharagpur

InLegalBERT continued a legal BERT model on Indian court judgments and improved results on Indian legal NLP tasks.

### 11.5 Amazon

Amazon Bedrock continued pre-training jobs accept unlabelled domain text from S3 which is how teams run DAPT on hosted models.

### 11.6 Microsoft

Microsoft's PubMedBERT study compared DAPT with domain pretraining from scratch. Its AdaptLLM work continued LLMs on biomedicine and finance and law text.

### 11.7 Production architecture

A typical production pipeline in a specialized field applies DAPT as a preparation stage before domain-specific fine-tuning.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a domain corpus builder that turns a mixed document dump into a clean DAPT corpus.

### 12.2 Step-by-step implementation

1. Collect a few hundred seed documents for your domain and for general text.
2. Train the TF-IDF classifier from section 7 and score a larger pool of documents.
3. Deduplicate kept documents with exact hashes and remove very short ones.
4. Report the kept share and the vocabulary overlap with general text and hand check 50 dropped documents.

### 12.3 Production-ready approach

A production-ready approach assembles a large high-quality domain corpus applies continued pretraining carefully and validates on domain-specific benchmarks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a domain corpus that is too narrow or biased causing the model to overfit to a limited slice of the actual domain.

### 13.2 Debugging techniques

When DAPT results seem narrow or biased review whether the domain corpus genuinely represents the full breadth of the target field.

### 13.3 Monitoring

Monitor both domain-specific and general evaluation performance to confirm DAPT improved specialization without excessive trade-offs.

### 13.4 Logging

Log the domain corpus source and composition used for every DAPT run.

### 13.5 Security

Review domain-specific text especially legal or medical documents for sensitive or private information before use.

### 13.6 Cost optimization

Focusing DAPT specifically on the target domain avoids wasted compute on broader less relevant continued pretraining.

---

## 14. Summary

### 14.1 Key takeaways

- DAPT continues pretraining a base model exclusively on text from one specific domain.
- It builds deep fluency in that domain's vocabulary and concepts.
- It provides a strong foundation for subsequent domain-specific fine-tuning.

### 14.2 Important points to remember

- Use a large genuinely representative domain corpus.
- Validate both domain-specific and general capability after applying DAPT.
- The next lesson covers task-adaptive pretraining continuing pretraining on a specific task's data.

### 14.3 Quick revision

DAPT continues pretraining a base model exclusively on text from one specific domain building deep fluency that strengthens subsequent domain-specific fine-tuning. The next lesson covers task-adaptive pretraining continuing pretraining on a specific task's data.

