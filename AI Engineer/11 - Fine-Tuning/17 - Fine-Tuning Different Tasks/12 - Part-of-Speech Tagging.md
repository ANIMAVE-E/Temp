# Part-of-Speech Tagging

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/part-of-speech-tagging

The previous lesson covered named entity recognition which finds names and places and organisations in text. This lesson covers part-of-speech tagging or POS tagging. It is another token task. Here every word gets its grammatical role such as noun or verb or adjective.

![A sentence with words in different grammatical roles fine-tuned to label each word's role every word tagged as noun verb adjective and more](../images/part-of-speech-tagging/1785872979440-955849990.png)

*This is exactly what part-of-speech tagging does: it identifies the grammatical role of every word in a sentence tagging each as a noun verb adjective and more.*

---

## 1. Introduction

### 1.1 What is it?

Part-of-speech tagging gives every word in a sentence one grammatical tag. In I want to book a ticket the word book is a VERB. In She read the book the same word is a NOUN. The tagger must use the words around it to decide.

Unlike NER every single word gets a meaningful tag. There is no O label for words that do not matter. There are also no spans. Each word is tagged on its own so BIO is not needed.

### 1.2 Why does it exist?

Many words in English and in Hindi can play more than one role. Machines need to know the role before they can parse a sentence or lemmatise a word correctly. Lemmatising means finding the dictionary form. The lemma of booking as a verb is book. As a noun it stays booking. POS tags give that missing grammar layer.

### 1.3 Why should you learn it?

POS tagging is the cleanest example of a token task. Every token has a label and accuracy is easy to read. It is a good first project for learning the token classification recipe. It is also still used in grammar tools and keyword extraction and search query parsing and in building resources for Indian languages.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In a Class 6 grammar period the teacher writes a sentence on the board. Students write n under each noun and v under each verb and adj under each adjective. When the word light appears in Switch on the light and in This bag is light they must look at the whole sentence before deciding. A POS tagger learns the same skill from thousands of tagged sentences.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An ed-tech company builds an English writing coach for students. To flag an error such as He go to school daily it must know that He is a pronoun and go is a verb. That verb does not agree with the subject. A POS tagger supplies those roles. Then a rule or a second model checks agreement.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> NER labels only the few words that are entities. POS tagging labels every word with grammar. The training recipe is the same. Fast tokenizer and word_ids alignment and a token classification head. What changes is the label set and the evaluation. POS uses plain accuracy because every word has a real label.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Part of speech | The grammatical category of a word such as noun or verb or adjective |
| POS tag | The label given to one word |
| Universal POS tags (UPOS) | A set of 17 coarse tags used across all Universal Dependencies treebanks such as NOUN and VERB and ADJ and DET and PRON |
| Penn Treebank tags | A finer English tag set such as NN and NNS and VB and VBD. spaCy shows these in token.tag_ |
| Treebank | A corpus of sentences annotated with POS tags and syntax trees |
| Grammatical ambiguity | One word that takes different tags in different contexts such as book or light |

### 3.2 Fundamental principles

NER asks which words name an entity. POS asks what grammatical job each word does. Both are token classification. The POS head outputs one score per tag at every position. That is 17 outputs for UPOS.

![NER identifying names places and organizations compared with POS tagging identifying grammatical role of every word](../images/part-of-speech-tagging/1785872981337-75431653.png)

*This comparison is exactly why named entity recognition and part-of-speech tagging though both token tasks capture entirely different kinds of information.*

The hard part is ambiguity and not rarity. Most words have only one possible tag. The common short words such as that and like and book and set often have several. Context from both the left and the right decides the tag. That is why bidirectional encoders such as BERT do well at this task.

### 3.3 Important components

- A tag set. Use UPOS for cross language work or Penn Treebank for detailed English.
- A treebank or labeled corpus. Universal Dependencies has treebanks for many languages including Hindi and Urdu and Marathi and Tamil and Telugu.
- A bidirectional model that sees context on both sides of each word.
- Word level evaluation with accuracy overall and accuracy on ambiguous words.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a tag set and get a treebank in that tag set.
> - Tokenize words with is_split_into_words=True and align tags to the first subword. Other pieces get -100.
> - Fine-tune a token classification model.
> - Predict one tag per word at inference.
> - Measure accuracy overall and on a list of known ambiguous words.

### 4.2 Internal processing

Each word gets a context vector from the encoder. For book in want to book the vector carries the signal that a verb usually follows to. For book in read the book the vector carries the signal that a noun usually follows the. The head maps each vector to tag scores. The arg max is the tag.

![Sentences labeled with POS tags used to fine-tune with token classification loss model learning grammatical patterns for each word](../images/part-of-speech-tagging/1785872982944-521747039.png)

*This flow is exactly how part-of-speech tagging fine-tuning teaches a model to reliably identify grammatical structure.*

### 4.3 Data flow

The 17 UPOS tags are ADJ and ADP and ADV and AUX and CCONJ and DET and INTJ and NOUN and NUM and PART and PRON and PROPN and PUNCT and SCONJ and SYM and VERB and X. ADP covers prepositions and postpositions. That matters for Hindi where words such as ka and mein come after the noun.

![Common part-of-speech categories including noun verb and adjective and adverb pronoun and preposition](../images/part-of-speech-tagging/1785872984491-557359349.png)

*This is exactly the kind of grammatical category set most part-of-speech tagging systems are trained to recognize.*

Every word in the sentence flows through the model and comes out with exactly one of these tags.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A pretrained encoder with a token classification head is trained on treebank sentences. At serving time it sits inside a pipeline. A tokenizer comes first. The POS tagger comes next. Then downstream steps such as a lemmatiser or a dependency parser or grammar rules.

![A base model plus POS-labeled sentences fine-tuned with a token classification head for grammar deployed for grammatical analysis and downstream NLP tasks](../images/part-of-speech-tagging/1785872986148-504645293.png)

*This end-to-end view is exactly how part-of-speech tagging fine-tuning fits into building grammatical analysis tools and supporting other NLP pipelines.*

### 5.2 Component interaction

- Named entity recognition from the previous lesson shares the same training recipe. Only the labels differ.
- In spaCy pipelines the tagger output is used by the lemmatiser and by rule based matchers.
- Token classification loss from an earlier module trains the head.
- The next lesson moves away from token labels to retrieval. There a model learns to find relevant passages for a query.

### 5.3 Scalability considerations

POS tagging is cheap. A small CPU model such as spaCy's en_core_web_sm tags large volumes of text quickly. Transformer taggers are more accurate but slower. Choose based on how much accuracy matters for your downstream step.

### 5.4 Where it fits in production

Today POS tags are rarely the final output. They feed other steps such as keyword extraction where you keep noun phrases. They also feed grammar checking and query understanding in search. Large language models learn grammar implicitly. Explicit POS tags are still useful when you need fast and explainable rules.

---

## 6. Examples

### 6.1 Beginner example

Run spaCy on a few sentences and print token.pos_ and token.tag_ for each word. Find a sentence where the same word gets two different tags.

### 6.2 Intermediate example

Fine-tune a multilingual encoder on the Hindi HDTB treebank from Universal Dependencies. Use the token task script from two lessons back. Compare its accuracy on ambiguous words with a simple baseline that always picks the most frequent tag for each word.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce search team tags user queries. In red cotton kurta under 500 the adjectives red and cotton become filters. Kurta is the product noun. Under 500 is a price constraint. POS tags plus a few rules turn free text queries into structured filters before the search index is called.

---

## 7. Code Implementation

### 7.1 Complete implementation

This block trains a tiny bidirectional GRU tagger from scratch on eight sentences with PyTorch. It runs in a few seconds on a laptop. It shows the core idea of POS tagging. The word book is tagged VERB or NOUN depending on the words around it.

```python
import torch
from torch import nn

torch.manual_seed(0)

train = [
    ("I want to book a ticket", "PRON VERB PART VERB DET NOUN"),
    ("please book a cab", "INTJ VERB DET NOUN"),
    ("we book a table", "PRON VERB DET NOUN"),
    ("she read the book", "PRON VERB DET NOUN"),
    ("I like this book", "PRON VERB DET NOUN"),
    ("the book is new", "DET NOUN AUX ADJ"),
    ("I want a cab", "PRON VERB DET NOUN"),
    ("the ticket is new", "DET NOUN AUX ADJ"),
]
words = sorted({w for s, _ in train for w in s.split()})
tags = sorted({t for _, ts in train for t in ts.split()})
w2i = {w: i + 1 for i, w in enumerate(words)}
t2i = {t: i for i, t in enumerate(tags)}

class Tagger(nn.Module):
    def __init__(self, vocab_size, num_tags):
        super().__init__()
        self.emb = nn.Embedding(vocab_size + 1, 16)
        self.rnn = nn.GRU(16, 16, batch_first=True, bidirectional=True)
        self.head = nn.Linear(32, num_tags)

    def forward(self, ids):
        hidden, _ = self.rnn(self.emb(ids))
        return self.head(hidden)

model = Tagger(len(words), len(tags))
opt = torch.optim.Adam(model.parameters(), lr=0.05)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(60):
    for sentence, tag_line in train:
        ids = torch.tensor([[w2i[w] for w in sentence.split()]])
        gold = torch.tensor([t2i[t] for t in tag_line.split()])
        loss = loss_fn(model(ids)[0], gold)
        opt.zero_grad()
        loss.backward()
        opt.step()

def tag(sentence):
    ids = torch.tensor([[w2i.get(w, 0) for w in sentence.split()]])
    pred = model(ids)[0].argmax(-1).tolist()
    return [(w, tags[p]) for w, p in zip(sentence.split(), pred)]

print(tag("please book a ticket"))
print(tag("I like the book"))
```

Output:

```text
[('please', 'INTJ'), ('book', 'VERB'), ('a', 'DET'), ('ticket', 'NOUN')]
[('I', 'PRON'), ('like', 'VERB'), ('the', 'DET'), ('book', 'NOUN')]
```

Neither test sentence was in the training data. The model still tags book differently in each one because the GRU reads context in both directions. A transformer encoder does the same thing with attention at a much larger scale.

In practice you would start from a pretrained pipeline. This spaCy snippet needs the en_core_web_sm package installed with python -m spacy download en_core_web_sm.

```python
import spacy

nlp = spacy.load("en_core_web_sm")
doc = nlp("Please book a ticket and bring the book.")
for token in doc:
    print(f"{token.text:8} {token.pos_:6} {token.tag_}")
```

### 7.2 Code explanation

- w2i maps each word to an id. Id 0 is kept for unknown words.
- nn.GRU with bidirectional=True reads the sentence left to right and right to left. Its output at each position has both directions joined so the size is 32.
- The linear head turns each 32 dimension vector into one score per tag. CrossEntropyLoss compares those scores with the gold tag at every position.
- tag() takes the arg max at each position. That gives exactly one tag per word.
- In spaCy token.pos_ is the UPOS tag and token.tag_ is the finer Penn Treebank tag.

### 7.3 Best coding practices

- Use the UPOS tag set unless you need English specific detail.
- Fix the random seed when comparing models so differences are not noise.
- Keep a list of ambiguous words and report accuracy on them separately.
- When fine-tuning a transformer reuse the word_ids alignment from the token tasks lesson.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- spaCy with pretrained taggers for many languages.
- Stanza from Stanford NLP with neural pipelines trained on Universal Dependencies for over 60 languages including Hindi.
- NLTK with classic taggers that are useful for learning.
- Hugging Face Transformers for fine-tuning a token classification model on any treebank.

### 8.2 Frameworks

Use the Hugging Face Trainer for transformer taggers. Use spaCy's training command for small fast CPU models. For research Stanza and Trankit provide full UD pipelines that include tokenisation and POS and lemmas and dependency parsing.

### 8.3 Tools

Universal Dependencies treebanks are free to download from universaldependencies.org in the CoNLL-U format. Column 4 of that format holds the UPOS tag. Annotation tools such as INCEpTION support POS and syntax labeling when you need new data.

### 8.4 When to use each

| Need | Choice |
|---|---|
| Fast English tagging on CPU | spaCy small pipeline |
| Many languages including Indian languages | Stanza or a UD trained transformer |
| Best accuracy on your own domain | Fine-tune a transformer on your labeled data |
| Learning how taggers work | NLTK or the small PyTorch tagger in section 7.1 |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adds grammar information that rules and downstream models can use.
- Mature datasets and tools exist for many languages.
- Models are small and fast and their output is easy to explain.

### 9.2 Drawbacks

- Ambiguous words remain the main source of errors.
- Accuracy drops on informal text such as chats and code mixed Hinglish.
- For many end tasks a fine-tuned LLM or encoder can learn grammar implicitly. Explicit tags may add little.

### 9.3 Trade-offs

A pretrained tagger is free to use but may not match your domain. Fine-tuning on your own text costs labeling effort but fixes domain errors. Skipping POS entirely and letting an end to end model learn grammar is simpler. You lose the ability to write clear rules on top of the tags.

### 9.4 Common mistakes

- Mixing UPOS and Penn Treebank tags in one dataset.
- Reporting only overall accuracy. Easy words such as the push it above 95 percent and hide errors on ambiguous words.
- Testing on clean news text when the product sees chat messages.

---

## 10. Best Practices

### 10.1 Industry standards

Universal Dependencies with the UPOS tag set is the standard for cross language work. Results are reported as tagging accuracy on the official test split of a treebank.

### 10.2 Optimization techniques

Add more training sentences that contain your known ambiguous words in both roles. For code mixed text add some labeled Hinglish sentences. Even a few hundred help a lot.

### 10.3 Performance recommendations

Report accuracy overall and on ambiguous words and on unknown words. Unknown words are words not seen in training. These three numbers show where the tagger is weak.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers co-created the Universal Dependencies project. Its 17 UPOS tags grew out of the earlier Universal POS tag set by Petrov and Das and McDonald at Google. Google Cloud Natural Language API also returns a part of speech for every token in its syntax analysis.

### 11.2 OpenAI

OpenAI's GPT models are not trained with POS labels. Research probing language models shows that grammatical categories can be read out from their hidden states. This is why explicit POS tagging matters less in end to end LLM systems.

### 11.3 Stanford Stanza

Stanza from the Stanford NLP Group provides neural POS taggers trained on Universal Dependencies treebanks for over 60 languages. That includes Hindi and Urdu and Marathi and Tamil and Telugu.

### 11.4 spaCy

spaCy pipelines include a tagger that fills token.tag_ and a mapping or morphologiser that fills token.pos_. Its lemmatiser and rule matchers use those tags.

### 11.5 Amazon

Amazon Comprehend has a syntax analysis API that returns a part of speech tag for every token. It uses UPOS style tags such as NOUN and VERB and ADJ.

### 11.6 Microsoft

Microsoft publishes grammar and writing tools such as Editor but does not document their internals in detail. The safe general statement is that grammar checkers need word roles. They get them either from explicit POS tags or from models that learn grammar implicitly.

### 11.7 Production architecture

A typical pipeline runs tokenisation and POS tagging and lemmatisation together in one library call. Rules or a downstream model then use the tags. Examples are a grammar checker or a search query parser or a keyword extractor that keeps noun phrases.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a keyword extractor for product reviews. Tag each review and keep adjective plus noun pairs such as good battery or poor camera. Count the most common pairs across 100 reviews.

### 12.2 Step-by-step implementation

1. Tag 100 reviews with spaCy and print a few to check the tags.
2. Extract every ADJ followed by a NOUN.
3. Count the pairs and show the top 20.
4. Find three reviews where a wrong tag produced a bad pair and note which word was ambiguous.
5. Optionally fine-tune a tagger on 200 labeled review sentences and compare the pairs.

### 12.3 Production-ready approach

Pin the tagger model version. Measure accuracy on a labeled sample of your own text. Handle unknown words and informal spelling. Keep any rules on top of the tags covered by unit tests so a model upgrade does not silently break them.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a tokenisation mismatch. The tagger splits don't into do and n't while your gold data keeps it as one word. Tags then shift by one position. Another is reading token.tag_ when the rules were written for token.pos_.

### 13.2 Debugging techniques

Print word and gold tag and predicted tag in three columns for wrong sentences. Sort errors by word. If one word causes most errors add training sentences with that word in both roles.

### 13.3 Monitoring

Watch the share of each tag over time. A jump in PROPN or X often means a new kind of text such as a new language or many product codes has started arriving.

### 13.4 Logging

Log the tagger name and version with each processed batch. This makes it possible to trace a change in downstream behaviour to a tagger upgrade.

### 13.5 Security

POS tagging itself is low risk. The text you tag may contain personal data so apply the same storage and access rules as the source text.

### 13.6 Cost optimization

A small CPU tagger costs almost nothing per sentence. Use it instead of an LLM call whenever you only need grammatical roles.

---

## 14. Summary

### 14.1 Key takeaways

- POS tagging gives every word one grammatical tag.
- Context decides the tag for ambiguous words such as book.
- UPOS with 17 tags is the cross language standard.
- It uses the same token classification recipe as NER without BIO.

### 14.2 Important points to remember

- Do not mix tag sets.
- Report accuracy on ambiguous and unknown words and not only overall.
- The next lesson covers retrieval fine-tuning where a model learns to find relevant passages for a query.

### 14.3 Quick revision

Part-of-speech tagging is a token task that labels the grammatical role of every word. Bidirectional context resolves ambiguous words. UPOS is the standard tag set and Universal Dependencies provides treebanks for many languages. The next lesson covers retrieval fine-tuning.

