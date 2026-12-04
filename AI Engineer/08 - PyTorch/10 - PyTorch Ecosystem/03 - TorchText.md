# TorchText

*AI Engineer › PyTorch › PyTorch Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/torchtext

The previous lesson covered TorchAudio for audio data. This lesson covers TorchText and the job it used to do: tokenization vocabulary building and text datasets. There is one important fact to know first. TorchText is deprecated. Its last release was 0.18 in April 2024 and it does not support current PyTorch versions. So this lesson explains the ideas TorchText taught and shows how to build the same pipeline today with plain PyTorch and Hugging Face tokenizers.

![Raw text data needing tokenizing and numeric encoding TorchText providing tokenization vocabulary building and text datasets resulting in text project built dramatically faster than from scratch](../images/torchtext/1785937213554-405226958.png)

*This is exactly what TorchText provides: the tokenization vocabulary and dataset tools a text project needs all ready-made.*

---

## 1. Introduction

### 1.1 What is it?

TorchText was PyTorch's text library. It offered basic tokenizers a Vocab class that mapped tokens to integer ids ready made datasets such as IMDB and AG News and helpers for batching and padding. Every text model needs these steps because neural networks only work with numbers. The steps still matter even though the library itself is no longer maintained.

### 1.2 Why does it exist?

Text must be turned into numbers before a model can use it. That means splitting text into tokens mapping each token to an id handling words the vocabulary has never seen and padding sentences of different lengths into one batch. Doing this by hand in every project led to inconsistent and buggy code so TorchText bundled it. The NLP world then moved to subword tokenizers and pretrained transformers mostly served through Hugging Face libraries and the PyTorch team stopped developing TorchText.

### 1.3 Why should you learn it?

You will still see torchtext imports in older tutorials and code bases so you should recognise them. More importantly the concepts of tokens vocabulary unknown tokens and padding are the base of every language model including the Hugging Face models in the next lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator with a well organised dictionary works much faster than one who looks up every word from scratch. A vocabulary is that dictionary for a model. It maps each token to a number and it needs a plan for words that are not in the dictionary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early support ticket classifier lowercased text during training but not at inference. It also gave unseen words an id of 0 which was the same id used for padding. Accuracy in production dropped quietly. Moving tokenization into one shared function and adding separate pad and unk tokens fixed the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TorchVision and TorchAudio give ready tools for images and audio. For text the same ideas are now provided by small pure PyTorch code for word level models and by Hugging Face tokenizers and datasets for subword models. Learning the ideas behind TorchText lets you use either path correctly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tokenization | Splitting raw text into tokens such as words or subword pieces |
| Vocabulary | A mapping from each known token to an integer id |
| Numericalization | Turning a list of tokens into a list of ids |
| Unknown token | A special token such as  used for any word not in the vocabulary |
| Padding token | A special token such as  used to make sequences in a batch the same length |
| Subword tokenization | Splitting rare words into smaller known pieces as done by BPE and WordPiece |

### 3.2 Fundamental principles

Every text pipeline follows the same rules whichever library you use. Use one tokenizer everywhere. Reserve ids for padding and unknown tokens. Build the vocabulary only from training data. Pad each batch and tell the model which id is padding. TorchText packaged these rules and today you apply them with plain PyTorch or Hugging Face tools.

![TorchVision and TorchAudio covered earlier providing ready-made tools for images and audio compared with TorchText providing the same kind of ready-made tools specifically for text data](../images/torchtext/1785937215521-883067135.png)

*This comparison shows exactly how TorchText fits the same pattern as TorchVision and TorchAudio just applied to a different data type.*

### 3.3 Important components

- A tokenizer that turns text into tokens. Word level for simple models or subword level for transformers.
- A vocabulary with special tokens such as  and .
- A collate function that numericalizes and pads each batch for the DataLoader.
- An embedding layer with padding_idx so padding does not get trained.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenize the training texts with one shared function.
> - Build a vocabulary from the training set with  and  reserved.
> - Convert each text to ids and pad each batch in a collate_fn.
> - Feed the padded ids to an embedding layer then an RNN LSTM or transformer.
> - Use the same tokenizer and vocabulary at inference.

### 4.2 Internal processing

The vocabulary is built by counting tokens in the training data and keeping the most frequent ones. Ids 0 and 1 are usually kept for  and . At inference any token missing from the vocabulary maps to the  id. In each batch shorter sequences are filled with the  id so all rows have the same length. nn.Embedding(padding_idx=0) keeps the padding vector at zero and never updates it.

![Starting a text-based project needing data and vocabulary using TorchText to tokenize raw text into individual words building a vocabulary mapping each word to a numeric index numeric sequences fed into an RNN or transformer for training](../images/torchtext/1785937217116-863432091.png)

*This flow is exactly the practical process behind using TorchText to prepare raw text for a real model.*

### 4.3 Data flow

Raw text becomes a list of tokens then a list of ids. A batch of id lists becomes one padded tensor of shape [batch, longest length]. The embedding layer turns it into [batch, length, embedding size] which an LSTM or transformer processes to produce one prediction per text.

![Why use TorchText instead of building text tools manually including handling tokenization consistently across an entire project managing vocabulary building and numeric encoding directly and including ready-made datasets for learning and benchmarking](../images/torchtext/1785937218957-487066658.png)

*Recognizing these benefits together is exactly what a developer needs to see why TorchText removes a real easy-to-hit source of bugs in text projects.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A text classification or language task needing a fast start has TorchText tokenize text and build a numeric vocabulary. Those numeric sequences feed into an RNN LSTM or transformer model producing a working text model far faster than building everything manually.

![A text classification or language task needing a fast start TorchText tokenizing text and building a numeric vocabulary numeric sequences feed into an RNN LSTM or transformer model working text model produced far faster than building everything manually](../images/torchtext/1785937220597-982920331.png)

*This end-to-end view is exactly how TorchText fits into a real text project from raw text to numeric sequences a model can use.*

### 5.2 Component interaction

- The next lesson covers Hugging Face integration which connects PyTorch to a huge library of pretrained models and their tokenizers.
- This follows TorchVision and TorchAudio earlier in this module and covers the same kind of preprocessing for text.
- It also connects to RNN LSTM and transformer basics from the Model Building module because tokenized text feeds those models.

### 5.3 Scalability considerations

Word level vocabularies grow with the corpus and still miss rare words names and spelling variants. Capping the vocabulary size with min_freq or max_size helps. Subword tokenizers such as BPE and WordPiece solve the problem better by splitting rare words into known pieces so a vocabulary of 30000 to 50000 tokens covers almost any text.

### 5.4 Where it fits in production

New production NLP systems mostly use Hugging Face tokenizers matched to a pretrained model. Small word level pipelines written in plain PyTorch are still used for lightweight classifiers where a large transformer is not needed.

---

## 6. Examples

### 6.1 Beginner example

The first example builds a word level tokenizer and vocabulary in plain Python. This is what torchtext's basic_english tokenizer and build_vocab_from_iterator used to do. Note the reserved ids for  and  and that the unseen word "quickly" maps to id 1.

```python
import re
from collections import Counter

PAD, UNK = "<pad>", "<unk>"


def tokenize(text):
    return re.findall(r"[a-z0-9']+", text.lower())


def build_vocab(texts, min_freq=1, max_size=None):
    counter = Counter()
    for text in texts:
        counter.update(tokenize(text))
    itos = [PAD, UNK]
    for word, freq in counter.most_common(max_size):
        if freq >= min_freq:
            itos.append(word)
    return {word: idx for idx, word in enumerate(itos)}


def numericalize(text, vocab):
    unk = vocab[UNK]
    return [vocab.get(token, unk) for token in tokenize(text)]


if __name__ == "__main__":
    texts = ["The model learns from data.", "The data trains the model!"]
    vocab = build_vocab(texts)
    print("Vocabulary:", vocab)
    print("Encoded:", numericalize("The model learns quickly", vocab))
```

```text
Vocabulary: {'<pad>': 0, '<unk>': 1, 'the': 2, 'model': 3, 'data': 4, 'learns': 5, 'from': 6, 'trains': 7}
Encoded: [2, 3, 5, 1]
```

### 6.2 Intermediate example

The second example turns a small labelled ticket dataset into padded batches with a collate_fn and trains an LSTM classifier. Label 0 means a payment issue and label 1 means a login issue. The new word still in the test sentence maps to  and the model still predicts the payment class. For long sequences torch.nn.utils.rnn.pack_padded_sequence can stop the LSTM from reading padding.

```python
import re
from collections import Counter

import torch
import torch.nn as nn
from torch.nn.utils.rnn import pad_sequence
from torch.utils.data import DataLoader


def tokenize(text):
    return re.findall(r"[a-z0-9']+", text.lower())


def build_vocab(texts):
    counter = Counter(token for text in texts for token in tokenize(text))
    itos = ["<pad>", "<unk>"] + [word for word, _ in counter.most_common()]
    return {word: idx for idx, word in enumerate(itos)}


def numericalize(text, vocab):
    return [vocab.get(token, vocab["<unk>"]) for token in tokenize(text)]


train = [
    ("refund not received yet", 0),
    ("money deducted but refund pending", 0),
    ("app crashes on login", 1),
    ("login page shows an error", 1),
]
vocab = build_vocab(text for text, _ in train)
pad_idx = vocab["<pad>"]


def collate(batch):
    ids = [torch.tensor(numericalize(text, vocab)) for text, _ in batch]
    labels = torch.tensor([label for _, label in batch])
    return pad_sequence(ids, batch_first=True, padding_value=pad_idx), labels


class TicketClassifier(nn.Module):
    def __init__(self, vocab_size, num_classes):
        super().__init__()
        self.embed = nn.Embedding(vocab_size, 32, padding_idx=pad_idx)
        self.lstm = nn.LSTM(32, 32, batch_first=True)
        self.head = nn.Linear(32, num_classes)

    def forward(self, ids):
        _, (hidden, _) = self.lstm(self.embed(ids))
        return self.head(hidden[-1])


torch.manual_seed(0)
loader = DataLoader(train, batch_size=4, shuffle=True, collate_fn=collate)
model = TicketClassifier(len(vocab), 2)
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
for epoch in range(60):
    for ids, labels in loader:
        optimizer.zero_grad()
        loss = nn.functional.cross_entropy(model(ids), labels)
        loss.backward()
        optimizer.step()

ids, labels = next(iter(loader))
print("Padded batch shape:", tuple(ids.shape))
test = torch.tensor([numericalize("refund still pending", vocab)])
print("Prediction for 'refund still pending':", model(test).argmax(dim=1).item())
```

```text
Padded batch shape: (4, 5)
Prediction for 'refund still pending': 0
```

For transformer style models you train or load a subword tokenizer instead. This example trains a tiny WordPiece tokenizer with the Hugging Face tokenizers library. A word it never saw is split into known pieces instead of becoming [UNK].

```python
from tokenizers import Tokenizer, models, pre_tokenizers, trainers

corpus = [
    "refund not received yet",
    "refund pending for my order",
    "payment received but order pending",
    "login error on the app",
    "the app shows a login error",
] * 20

tokenizer = Tokenizer(models.WordPiece(unk_token="[UNK]"))
tokenizer.pre_tokenizer = pre_tokenizers.Whitespace()
trainer = trainers.WordPieceTrainer(vocab_size=60, special_tokens=["[PAD]", "[UNK]"], show_progress=False)
tokenizer.train_from_iterator(corpus, trainer)

encoding = tokenizer.encode("refunded order")
print("Vocabulary size:", tokenizer.get_vocab_size())
print("refunded was split into pieces:", len(encoding.tokens) > 2)
print("[UNK] used:", "[UNK]" in encoding.tokens)
print("Pieces join back to the words:", tokenizer.decode(encoding.ids).replace(" ##", "") == "refunded order")
```

```text
Vocabulary size: 60
refunded was split into pieces: True
[UNK] used: False
Pieces join back to the words: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a support ticket classifier in 2026 would not install TorchText. For a small fast model they would use a shared tokenizer function a vocabulary saved as JSON and an LSTM or embedding bag model. For higher accuracy they would fine tune a pretrained transformer and use its matching Hugging Face tokenizer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the core of a word level text pipeline written without TorchText. It reserves ids for padding and unknown tokens and maps unseen words to .

```python
import re
from collections import Counter

PAD, UNK = "<pad>", "<unk>"


def tokenize(text):
    return re.findall(r"[a-z0-9']+", text.lower())


def build_vocab(texts, min_freq=1, max_size=None):
    counter = Counter()
    for text in texts:
        counter.update(tokenize(text))
    itos = [PAD, UNK]
    for word, freq in counter.most_common(max_size):
        if freq >= min_freq:
            itos.append(word)
    return {word: idx for idx, word in enumerate(itos)}


def numericalize(text, vocab):
    unk = vocab[UNK]
    return [vocab.get(token, unk) for token in tokenize(text)]


if __name__ == "__main__":
    texts = ["The model learns from data.", "The data trains the model!"]
    vocab = build_vocab(texts)
    print("Vocabulary:", vocab)
    print("Encoded:", numericalize("The model learns quickly", vocab))
```

```text
Vocabulary: {'<pad>': 0, '<unk>': 1, 'the': 2, 'model': 3, 'data': 4, 'learns': 5, 'from': 6, 'trains': 7}
Encoded: [2, 3, 5, 1]
```

### 7.2 Code explanation

- tokenize lowercases the text and keeps letters digits and apostrophes so punctuation does not create separate tokens such as data. and data!.
- build_vocab reserves id 0 for  and id 1 for  and then adds words from most to least frequent.
- min_freq and max_size let you drop rare words and cap the vocabulary size.
- numericalize uses vocab.get with the  id so unseen words such as quickly never raise an error.
- The old code gave the most common real word id 0 which clashed with padding and silently dropped unknown words. Reserved ids fix both problems.

### 7.3 Best coding practices

- Keep tokenization in one function used by training and serving.
- Build the vocabulary from training data only and save it with the model.
- Always reserve  and  and pass padding_idx to nn.Embedding.
- Do not add torchtext to new projects because it is deprecated and does not install with current PyTorch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plain PyTorch with nn.Embedding pad_sequence and a collate_fn for small word level models.
- Hugging Face tokenizers for fast BPE WordPiece and Unigram tokenizers.
- Hugging Face datasets for ready made text datasets such as IMDB and AG News which TorchText used to provide.
- torchtext only for maintaining old code that pins an old PyTorch version.

### 8.2 Frameworks

Hugging Face Transformers pairs every pretrained model with its matching tokenizer through AutoTokenizer. spaCy is a separate NLP library with strong word level tokenizers for many languages and is useful when you need linguistic features.

### 8.3 Tools

Check vocabulary size and the share of  tokens on validation data. A high unknown rate means the vocabulary is too small or the tokenizer does not fit the text.

### 8.4 When to use each

Use a plain PyTorch word level pipeline for small classifiers trained from scratch. Use a Hugging Face tokenizer whenever you fine tune or run a pretrained transformer because the tokenizer must match the model exactly. Keep TorchText only in legacy code.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The TorchText ideas of tokens vocabulary  and  apply to every text model.
- A plain PyTorch word level pipeline is small and easy to understand.
- Hugging Face tokenizers handle unseen words with subword pieces.

### 9.2 Drawbacks

- TorchText is deprecated so old code using it gets no fixes and does not run on current PyTorch.
- Word level vocabularies struggle with rare words spelling variants and mixed Hindi English text.
- Subword tokenizers add a dependency and must stay matched to their model.

### 9.3 Trade-offs

A hand written word level pipeline is light and fully under your control but handles rare words poorly. Subword tokenizers are more robust and are required for pretrained transformers but add another library and need care to keep the tokenizer and model in sync.

### 9.4 Common mistakes

- Using a different tokenizer or lowercasing rule at inference than in training.
- Giving a real word the same id as padding.
- Building the vocabulary on validation or test data which leaks information.
- Starting a new project on torchtext after copying an old tutorial.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep the tokenizer and vocabulary versioned with the model and reserve special tokens for padding unknown words and where needed sentence start and end.

### 10.2 Optimization techniques

Limit vocabulary size with min_freq or max_size for word level models or switch to subword tokenization when the unknown rate stays high.

### 10.3 Performance recommendations

Tokenize the dataset once and cache the ids. Hugging Face tokenizers also tokenize whole batches in fast Rust code.

---

## 11. Real Company Usage

### 11.1 The PyTorch team

The PyTorch team announced that TorchText development stopped with the 0.18 release in April 2024. This is why current tutorials no longer use it.

### 11.2 Hugging Face

Hugging Face tokenizers and datasets now cover the work TorchText used to do and every model on the Hugging Face Hub ships with its tokenizer files.

### 11.3 Google BERT

Google's BERT models use WordPiece tokenization with special tokens such as [CLS] [SEP] [PAD] and [UNK] which are the same ideas shown in this lesson.

### 11.4 OpenAI tiktoken

OpenAI's open source tiktoken library implements the byte pair encoding tokenizers used by GPT models showing that subword tokenization is the standard for large language models.

### 11.5 spaCy

spaCy from Explosion is an open source NLP library used for production pipelines such as entity extraction and provides fast word level tokenizers for many languages.

### 11.6 Indian language models

AI4Bharat's open source IndicBERT and IndicTrans2 projects train their own subword tokenizers for Indian languages because English word level vocabularies cover them poorly.

### 11.7 Production architecture

A typical production setup stores the tokenizer files next to the model weights loads both at startup and runs the same tokenizer on every request before the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a support ticket classifier with your own text pipeline and compare it with a subword tokenizer.

### 12.2 Step-by-step implementation

1. Write a tokenizer and build a vocabulary with  and  from the training split only.
2. Create a DataLoader with a collate_fn that pads each batch.
3. Train an embedding plus LSTM classifier and measure validation accuracy.
4. Measure the share of  tokens on the validation set.
5. Train a WordPiece tokenizer on the same data and compare the unknown rate.

### 12.3 Production-ready approach

A production ready approach saves the tokenizer and vocabulary with the model reuses one tokenization function everywhere tracks the unknown token rate and avoids deprecated libraries.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between the tokenizer used in training and in serving such as different lowercasing or punctuation rules. Another is padding id collisions where a real word shares id 0 with padding.

### 13.2 Debugging techniques

Print the tokens and ids for a few real inputs in both training and serving code and compare them. Decode ids back to tokens to confirm the vocabulary is the one you expect.

### 13.3 Monitoring

Monitor the share of  tokens in production. A rising rate means new words such as product names or slang are appearing and the vocabulary or tokenizer needs updating.

### 13.4 Logging

Log the tokenizer type vocabulary size and vocabulary file hash for each model version.

### 13.5 Security

Support tickets and chats often contain names phone numbers and account details. Mask personal data before it is stored in training sets or logs.

### 13.6 Cost optimization

Tokenize once and cache the ids instead of tokenizing every epoch. A small word level model can also be far cheaper to serve than a large transformer when its accuracy is enough.

---

## 14. Summary

### 14.1 Key takeaways

- TorchText is deprecated and its last release 0.18 does not support current PyTorch.
- Its core ideas tokenization vocabulary   and numericalization still apply everywhere.
- Today use plain PyTorch for small word level pipelines and Hugging Face tokenizers for subword models.

### 14.2 Important points to remember

- Reserve ids for  and  and use padding_idx in nn.Embedding.
- Use the same tokenizer and vocabulary in training and serving.
- The next lesson covers Hugging Face integration which connects PyTorch to a huge library of pretrained models and their tokenizers.

### 14.3 Quick revision

TorchText once bundled tokenization vocabularies and text datasets for PyTorch but it is now deprecated. Apply the same ideas with plain PyTorch or Hugging Face tokenizers and keep the tokenizer consistent everywhere. The next lesson covers Hugging Face integration which connects PyTorch to a huge library of pretrained models and their tokenizers.

